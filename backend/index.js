require('dotenv').config();
const express = require('express');
const stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);
const admin = require('firebase-admin');
const cors = require('cors');

const serviceAccount = require('./config/schoollife-track-firebase-adminsdk-fbsvc-ef503c83d8.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const app = express();
app.use(cors({ origin: true }));
app.use((req, res, next) => {
  if (req.originalUrl === '/webhook') {
    next();
  } else {
    express.json()(req, res, next);
  }
});

// Webhook handler
app.post('/webhook', express.raw({ type: 'application/json' }), async (req, res) => {
  const sig = req.headers['stripe-signature'];
  console.log('Webhook received, signature:', sig);
  console.log('Raw body:', req.body.toString('utf8'));

  let event;
  let subscriptionId;
  try {
    event = stripe.webhooks.constructEvent(req.body, sig, process.env.STRIPE_WEBHOOK_SECRET);
    console.log('Webhook event verified:', event.type, JSON.stringify(event.data, null, 2));
  } catch (err) {
    console.error('Webhook signature verification failed:', err.message);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  switch (event.type) {
    case 'checkout.session.completed':
      const session = event.data.object;
      subscriptionId = session.subscription;
      const offreId = session.metadata.offreId;
      const userId = session.metadata.userId;
      const plan = session.metadata.plan;
      const currentDate = new Date().toISOString();

      if (!userId || userId === 'unknown' || !offreId || !plan) {
        console.error('Missing required metadata in session:', session.metadata);
        return res.send();
      }

      if (!subscriptionId) {
        console.error('No subscriptionId in session, likely not a subscription session');
        return res.send();
      }

      try {
        // Récupérer les détails de l'abonnement
        const subscription = await stripe.subscriptions.retrieve(subscriptionId);
        const price = subscription.items.data[0].price;
        const montant = price.unit_amount / 100;
        const typeAbonnementId = plan === 'mensuel' ? 'mensuel' : 'annuel';
        const dateDebut = subscription.current_period_start
          ? new Date(subscription.current_period_start * 1000).toISOString()
          : new Date().toISOString();

        // Calculer dateFin si null
        const debut = new Date(dateDebut);
        const dateFin = typeAbonnementId === 'mensuel'
            ? new Date(debut.setMonth(debut.getMonth() + 1)).toISOString()
            : new Date(debut.setFullYear(debut.getFullYear() + 1)).toISOString();

        const trialSnapshot = await admin.firestore()
          .collection('abonnements')
          .where('userId', '==', userId)
          .where('isTrial', '==', true)
          .orderBy('createdAt', 'desc')
          .limit(1)
          .get();

        let NewtrialStart, NewtrialEnd;

        if (!trialSnapshot.empty) {
          const trialData = trialSnapshot.docs[0].data();
          NewtrialStart = trialData.trialStart || trialStart;
          NewtrialEnd = trialData.trialEnd || trialEnd;
          // Supprimer l'essai pour éviter les doublons
          await admin.firestore().collection('abonnements').doc(trialSnapshot.docs[0].id).delete();
          console.log(`Deleted trial abonnement ${trialSnapshot.docs[0].id} for user ${userId}`);
        }

        // Mettre à jour UserEntity
        const userRef = admin.firestore().collection('users').doc(userId);
        const userDoc = await userRef.get();
        if (!userDoc.exists) {
          console.error(`User ${userId} does not exist`);
          return res.send();
        }
        await userRef.set(
          {
            stripeCustomerId: session.customer,
          },
          { merge: true }
        );
        console.log(`User ${userId} updated with stripeCustomerId ${session.customer}`);

        // Créer AbonnementEntity
        const abonnementRef = admin.firestore().collection('abonnements').doc(subscriptionId);
        await abonnementRef.set({
          id: subscriptionId,
          userId,
          typeAbonnementId,
          offreId,
          dateDebut,
          dateFin,
          montant,
          status: subscription.status,
          subscriptionId,
          createdAt: currentDate,
          isTrial: subscription.trial_end !== null,
          trialStart: NewtrialStart,
          trialEnd: NewtrialEnd,
        });
        console.log(`Abonnement ${subscriptionId} created for user ${userId} with status ${subscription.status}`);

        // Créer FactureEntity
        const invoiceId = session.invoice;
        if (invoiceId) {
          const invoice = await stripe.invoices.retrieve(invoiceId);
          const factureRef = admin.firestore().collection('factures').doc(invoiceId);
          await factureRef.set({
            id: invoiceId,
            abonnementId: subscriptionId,
            subscriptionId,
            userId,
            offreId,
            montant: invoice.total / 100,
            typeAbonnement: plan,
            status: invoice.status,
            date: new Date(invoice.created * 1000).toISOString(),
          });
          console.log(`Facture ${invoiceId} created for user ${userId}`);
        }
      } catch (error) {
        console.error('Error updating Firestore in checkout.session.completed:', error);
        return res.send(); // Ne pas bloquer le webhook
      }
      break;

    case 'invoice.paid':
      const invoice = event.data.object;
      subscriptionId = invoice.subscription;
      break;

    
    case 'customer.subscription.updated':
      const updatedSubscription = event.data.object;
      userId = await findUserIdBySubscriptionId(updatedSubscription.id);
      await updateSubscriptionData(updatedSubscription, userId);
      break;

    case 'customer.subscription.deleted':
      const deletedSubscription = event.data.object;
      try {
        const userId = await findUserIdBySubscriptionId(deletedSubscription.id);
        if (!userId) {
          const customer = await stripe.customers.retrieve(deletedSubscription.customer);
          const userSnapshot = await admin.firestore()
            .collection('users')
            .where('stripeCustomerId', '==', deletedSubscription.customer)
            .limit(1)
            .get();
          if (userSnapshot.empty) {
            console.error(`No user found for subscription ${deletedSubscription.id} or customer ${deletedSubscription.customer}`);
            return res.send();
          }
          const userId = userSnapshot.docs[0].id;

          const abonnementRef = admin.firestore().collection('abonnements').doc(deletedSubscription.id);
          const abonnementDoc = await abonnementRef.get();
          if (!abonnementDoc.exists) {
            await abonnementRef.set({
              id: deletedSubscription.id,
              userId,
              status: 'canceled',
              dateFin: new Date(deletedSubscription.ended_at * 1000).toISOString(),
              isTrial: true,
              trialStart: (await getLastTrial(userId)).trialStart,
              trialEnd: (await getLastTrial(userId)).trialEnd,
              createdAt: new Date().toISOString(),
            });
            console.log(`Created canceled abonnement ${deletedSubscription.id} for user ${userId}`);
          }
        }

        const abonnementRef = admin.firestore().collection('abonnements').doc(deletedSubscription.id);
        await abonnementRef.set(
          {
            status: 'canceled',
            dateFin: new Date(deletedSubscription.ended_at * 1000).toISOString(),
            isTrial: true,
            trialStart: (await getLastTrial(userId)).trialStart,
            trialEnd: (await getLastTrial(userId)).trialEnd,
          },
          { merge: true }
        );
        console.log(`Abonnement ${deletedSubscription.id} canceled for user ${userId}, reverted to trial`);
      } catch (error) {
        console.error('Error handling subscription.deleted:', error);
        return res.send();
      }
      break;

    case 'setup_intent.succeeded':
      const setupIntent = event.data.object;
      console.log(`Payment method updated for customer ${setupIntent.customer}`);
      break;

    case 'payment_intent.succeeded':
      console.log(`Ignoring event type ${event.type}`);
      break;

    default:
      console.log(`Unhandled event type ${event.type}`);
  }

  res.send();
});

// Fonction utilitaire pour récupérer le dernier essai d'un utilisateur
async function getLastTrial(userId) {
  const trialSnapshot = await admin.firestore()
    .collection('abonnements')
    .where('userId', '==', userId)
    .where('isTrial', '==', true)
    .orderBy('createdAt', 'desc')
    .limit(1)
    .get();

  if (!trialSnapshot.empty) {
    const trialData = trialSnapshot.docs[0].data();
    return {
      trialStart: trialData.trialStart || null,
      trialEnd: trialData.trialEnd || null,
    };
  }
  return { trialStart: null, trialEnd: null };
}

// Fonction utilitaire pour trouver userId à partir de subscriptionId
async function findUserIdBySubscriptionId(subscriptionId) {
  const abonnementSnapshot = await admin.firestore().collection('abonnements').doc(subscriptionId).get();
  if (abonnementSnapshot.exists) {
    return abonnementSnapshot.data().userId;
  }
  return null;
}

// Fonction utilitaire pour trouver offreId à partir de subscriptionId
async function findOffreIdBySubscriptionId(subscriptionId) {
  const abonnementSnapshot = await admin.firestore().collection('abonnements').doc(subscriptionId).get();
  if (abonnementSnapshot.exists) {
    return abonnementSnapshot.data().offreId;
  }
  return 'unknown';
}

// Endpoint pour créer une période d'essai
app.post('/start-trial', async (req, res) => {
  const { userId } = req.body;

  if (!userId) {
    return res.status(400).json({ error: 'User ID manquant' });
  }

  try {
    const userRef = admin.firestore().collection('users').doc(userId);
    const userDoc = await userRef.get();
    if (!userDoc.exists) {
      return res.status(400).json({ error: 'Utilisateur non trouvé' });
    }

    // Vérifier si un abonnement ou essai existe déjà
    const abonnementSnapshot = await admin.firestore().collection('abonnements')
      .where('userId', '==', userId)
      .where('status', 'in', ['active', 'en_attente'])
      .limit(1)
      .get();

    if (!abonnementSnapshot.empty) {
      return res.status(400).json({ error: 'Un abonnement ou essai existe déjà' });
    }

    const now = new Date();
    const trialEnd = new Date(now.getTime() + 10 * 60 * 1000); // 10 minutes
    const abonnementId = admin.firestore().collection('abonnements').doc().id;

    await admin.firestore().collection('abonnements').doc(abonnementId).set({
      id: abonnementId,
      userId,
      typeAbonnementId: 'essai',
      offreId: 'essai',
      dateDebut: now.toISOString(),
      dateFin: trialEnd.toISOString(),
      montant: 0.0,
      status: 'en_attente',
      subscriptionId: '',
      createdAt: now.toISOString(),
      isTrial: true,
      trialStart: now.toISOString(),
      trialEnd: trialEnd.toISOString(),
    });

    res.json({ message: `Période d'essai démarrée pour l'utilisateur ${userId}`, trialEnd: trialEnd.toISOString() });
  } catch (error) {
    console.error('Error starting trial:', error);
    res.status(500).json({ error: error.message });
  }
});

// Endpoint pour créer une session de mise à jour de la carte bancaire
app.post('/create-payment-method-session', async (req, res) => {
  const { userId } = req.body;

  if (!userId) {
    return res.status(400).json({ error: 'User ID manquant' });
  }

  try {
    const userRef = admin.firestore().collection('users').doc(userId);
    const userDoc = await userRef.get();
    if (!userDoc.exists) {
      return res.status(400).json({ error: 'Utilisateur non trouvé' });
    }

    let customerId = userDoc.data().stripeCustomerId;
    if (!customerId) {
      // Créer un client Stripe si aucun stripeCustomerId n'existe
      const customer = await stripe.customers.create({
        metadata: { userId },
      });
      customerId = customer.id;
      await userRef.set({ stripeCustomerId: customerId }, { merge: true });
    }

    const session = await stripe.checkout.sessions.create({
      mode: 'setup',
      customer: customerId,
      payment_method_types: ['card'],
      success_url: 'schoollifetrack://success-payment-method?session_id={CHECKOUT_SESSION_ID}',
      cancel_url: 'schoollifetrack://cancel',
      metadata: { userId },
    });

    res.json({ url: session.url });
  } catch (error) {
    console.error('Error creating payment method session:', error);
    res.status(500).json({ error: error.message });
  }
});

// Endpoint pour modifier l'abonnement
app.post('/update-subscription', async (req, res) => {
  const { userId, plan, offreId } = req.body;

  if (!userId || !plan || !offreId) {
    return res.status(400).json({ error: 'userId, plan, and offreId are required' });
  }

  let newPriceId;
  switch (plan.toLowerCase()) {
    case 'mensuel':
      newPriceId = 'price_1RU8SBBLsbxcIdHdr1cSE6VI';
      break;
    case 'annuel':
      newPriceId = 'price_1RU8ShBLsbxcIdHdtM1JKjma';
      break;
    default:
      return res.status(400).json({ error: 'Invalid subscription plan' });
  }

  try {
    const userRef = admin.firestore().collection('users').doc(userId);
    const userDoc = await userRef.get();
    if (!userDoc.exists) {
      return res.status(400).json({ error: 'Utilisateur non trouvé' });
    }

    const abonnementSnapshot = await admin.firestore().collection('abonnements')
      .where('userId', '==', userId)
      .where('status', '==', 'active')
      .limit(1)
      .get();

    if (abonnementSnapshot.empty) {
      return res.status(400).json({ error: 'Aucun abonnement actif trouvé' });
    }

    const abonnement = abonnementSnapshot.docs[0].data();
    const subscriptionId = abonnement.subscriptionId;

    // Récupérer les détails de l'abonnement pour obtenir l'ID de l'item
    const subscription = await stripe.subscriptions.retrieve(subscriptionId);
    if (!subscription.items || subscription.items.data.length === 0) {
      return res.status(400).json({ error: 'Aucun item d\'abonnement trouvé' });
    }

    const itemId = subscription.items.data[0].id;
    updatedSubscription = await stripe.subscriptions.update(subscriptionId, { items: [{
        id: itemId,
        price: newPriceId,
      }],
      metadata: { offreId, plan },
      proration_behavior: 'create_prorations',});
    await updateSubscriptionData(updatedSubscription, userId, plan, offreId);

    res.json({
      message: `Abonnement {subscriptionId} mis à jour pour passer à ${plan} avec prorata`,
      newPeriodStart: dateFin,
    });
  } catch (error) {
    console.error('Error updating subscription:', error);
    res.status(500).json({ error: error.message });
  } 
});



async function updateSubscriptionData(subscription, userId, plan = null, offreId = null) {
  const currentPeriodStart = subscription.items.data[0].current_period_start;
  const currentPeriodEnd = subscription.items.data[0].current_period_end;
  const dateDebut = new Date(currentPeriodStart * 1000).toISOString();
  const dateFin = new Date(currentPeriodEnd * 1000).toISOString();
  const typeAbonnementId = subscription.items.data[0].price.recurring.interval === 'month' ? 'mensuel' : 'annuel';
  const montant = subscription.items.data[0].price.unit_amount / 100;
  const status = subscription.status;

  const abonnementRef = admin.firestore().collection('abonnements').doc(subscription.id);
  await abonnementRef.set({
    dateDebut,
    dateFin,
    typeAbonnementId: plan ? (plan.toLowerCase() === 'mensuel' ? 'mensuel' : 'annuel') : typeAbonnementId,
    montant,
    offreId: offreId || subscription.metadata.offreId || 'unknown',
    status,
  }, { merge: true });

  const latestInvoice = await stripe.invoices.retrieve(subscription.latest_invoice);
  if (latestInvoice) {
    const factureRef = admin.firestore().collection('factures').doc(latestInvoice.id);
    await factureRef.set({
      id: latestInvoice.id,
      abonnementId: subscription.id,
      subscriptionId: subscription.id,
      userId,
      offreId: offreId || subscription.metadata.offreId || 'unknown',
      montant: latestInvoice.total / 100,
      typeAbonnement: typeAbonnementId,
      status: latestInvoice.status,
      date: new Date(latestInvoice.created * 1000).toISOString(),
    }, { merge: true });
  }
}

// Endpoint pour annuler un abonnement
app.post('/cancel-subscription', async (req, res) => {
  const { userId } = req.body;

  if (!userId) {
    return res.status(400).json({ error: 'User ID manquant' });
  }

  try {
    const abonnementSnapshot = await admin.firestore().collection('abonnements')
      .where('userId', '==', userId)
      .where('status', 'in', ['active', 'en_attente'])
      .limit(1)
      .get();

    if (abonnementSnapshot.empty) {
      return res.status(400).json({ error: 'Aucun abonnement actif ou en attente trouvé' });
    }

    const abonnement = abonnementSnapshot.docs[0].data();
    const abonnementRef = admin.firestore().collection('abonnements').doc(abonnement.id);

    if (abonnement.isTrial) {
      // Annuler un essai
      await abonnementRef.set(
        {
          status: 'canceled',
          dateFin: new Date().toISOString(),
        },
        { merge: true }
      );
      res.json({ message: `Période d'essai ${abonnement.id} annulée pour l'utilisateur ${userId}` });
    } else {
      // Annuler un abonnement Stripe
      const subscriptionId = abonnement.subscriptionId;
      const canceledSubscription = await stripe.subscriptions.cancel(subscriptionId);
      res.json({ message: `Abonnement ${subscriptionId} annulé avec succès` });
    }
  } catch (error) {
    console.error('Error canceling subscription:', error);
    res.status(500).json({ error: error.message });
  }
});

// Endpoint pour créer une session de paiement
app.post('/create-checkout-session', async (req, res) => {
  const { plan, offreId, userId } = req.body;

  if (!plan || !offreId || !userId) {
    return res.status(400).json({ error: 'plan, offreId, and userId are required' });
  }

  let priceId;
  switch (plan.toLowerCase()) {
    case 'mensuel':
      priceId = 'price_1RU8SBBLsbxcIdHdr1cSE6VI';
      break;
    case 'annuel':
      priceId = 'price_1RU8ShBLsbxcIdHdtM1JKjma';
      break;
    default:
      return res.status(400).json({ error: 'Invalid subscription plan' });
  }

  try {
    const userRef = admin.firestore().collection('users').doc(userId);
    const userDoc = await userRef.get();
    if (!userDoc.exists) {
      return res.status(400).json({ error: 'Utilisateur non trouvé' });
    }

    let customerId = userDoc.data().stripeCustomerId;
    if (!customerId) {
      const customer = await stripe.customers.create({
        metadata: { userId },
      });
      customerId = customer.id;
      await userRef.set({ stripeCustomerId: customerId }, { merge: true });
    }

    // Vérifier et annuler un abonnement existant ou essai
    const abonnementSnapshot = await admin.firestore().collection('abonnements')
      .where('userId', '==', userId)
      .where('status', 'in', ['active', 'en_attente'])
      .limit(1)
      .get();

    if (!abonnementSnapshot.empty) {
      const abonnement = abonnementSnapshot.docs[0].data();
      if (abonnement.isTrial) {
        await admin.firestore().collection('abonnements').doc(abonnement.id).set(
          {
            status: 'canceled',
            dateFin: new Date().toISOString(),
          },
          { merge: true }
        );
        console.log(`Période d'essai ${abonnement.id} annulée pour l'utilisateur ${userId}`);
      } else {
        const existingSubscriptionId = abonnement.subscriptionId;
        await stripe.subscriptions.cancel(existingSubscriptionId);
        console.log(`Abonnement existant ${existingSubscriptionId} annulé pour l'utilisateur ${userId}`);
      }
    }

    const session = await stripe.checkout.sessions.create({
      mode: 'subscription',
      line_items: [{ price: priceId, quantity: 1 }],
      customer: customerId,
      success_url: 'schoollifetrack://success?session_id={CHECKOUT_SESSION_ID}',
      cancel_url: 'schoollifetrack://cancel',
      metadata: { plan, offreId, userId },
    });

    res.json({ url: session.url });
  } catch (error) {
    console.error('Error creating checkout session:', error);
    res.status(500).json({ error: error.message });
  }
});

// Endpoint pour vérifier l'état de l'abonnement
app.get('/check-subscription', async (req, res) => {
  const { userId } = req.query;
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Non autorisé', hasActiveSubscription: false });
  }

  try {
    const token = authHeader.split('Bearer ')[1];
    await admin.auth().verifyIdToken(token);

    const abonnementSnapshot = await admin.firestore().collection('abonnements')
      .where('userId', '==', userId)
      .where('status', 'in', ['active', 'en_attente'])
      .limit(1)
      .get();

    if (!abonnementSnapshot.empty) {
      const abonnement = abonnementSnapshot.docs[0].data();
      return res.json({
        hasActiveSubscription: !abonnement.isTrial,
        isTrial: abonnement.isTrial,
        subscriptionId: abonnement.subscriptionId,
        plan: abonnement.typeAbonnementId,
        trialEnd: abonnement.isTrial ? abonnement.trialEnd : null,
      });
    }

    return res.json({ hasActiveSubscription: false, isTrial: false });
  } catch (error) {
    console.error('Error checking subscription:', error);
    return res.status(500).json({ error: 'Erreur interne', hasActiveSubscription: false });
  }
});

// Endpoint pour récupérer une sessionn
app.post('/retrieve-session', async (req, res) => {
  const { sessionId } = req.body;

  if (!sessionId) {
    return res.status(400).json({ error: 'Session ID manquant' });
  }

  try {
    const session = await stripe.checkout.sessions.retrieve(sessionId, {
      expand: ['subscription', 'customer'],
    });

    res.json({
      sessionId: session.id,
      customerId: session.customer,
      subscriptionId: session.subscription,
      email: session.customer_email,
      amountTotal: session.amount_total,
      metadata: session.metadata,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération de la session:', error.message);
    res.status(500).json({ error: error.message });
  }
});

app.listen(3000, () => console.log('Serveur démarré sur le port 3000'));