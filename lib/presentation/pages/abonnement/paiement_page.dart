import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:webview_flutter/webview_flutter.dart';

const PRICE_IDS = {
  'mensuel': 'price_1RU8SBBLsbxcIdHdr1cSE6VI',
  'annuel': 'price_1RU8ShBLsbxcIdHdtM1JKjma',
};

class PaiementPage extends StatefulWidget {
  final String uid;
  final String offreId;
  const PaiementPage({super.key, required this.uid, required this.offreId});

  @override
  State<PaiementPage> createState() => _PaiementPageState();
}

class _PaiementPageState extends State<PaiementPage> {
 StreamSubscription? _sub;
  String? _status;
  final String apiUrl = dotenv.env['API_URL'] ?? '';

  @override
  void initState() {
    super.initState();
    _initDeepLinkListener();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _initDeepLinkListener() async {
    final appLinks = AppLinks();

    // Handle initial deep link (if app is opened via a link)
    final initialUri = await appLinks.getInitialLink();
    if (initialUri != null) {
      _handleDeepLink(initialUri);
    }

    // Listen for incoming deep links
    _sub = appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    }, onError: (err) {
      setState(() {
        _status = 'Error handling deep link: $err';
      });
    });
  }

  void _handleDeepLink(Uri uri) {
    setState(() {
      if (uri.path == '/success') {
        _status = 'Subscription successful! Session ID: ${uri.queryParameters['session_id']}';
        // Optionally, verify session with backend
      } else if (uri.path == '/cancel') {
        _status = 'Subscription cancelled';
      }
    });
  }

  Future<void> _createCheckoutSession(String plan) async {
    final url = Uri.parse('$apiUrl/create-checkout-session'); // Replace with your backend URL
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'plan': plan,
          /* 'customerId': widget.uid, */ // If you have an existing customer
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final checkoutUrl = data['url'];
        // Navigate to WebViewScreen instead of launching URL
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewScreen(url: checkoutUrl),
          ),
        );
      } else {
        setState(() {
          _status = 'Error: ${jsonDecode(response.body)['error']}';
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Error creating session: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Subscribe')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _createCheckoutSession('mensuel'),
              child: Text('Subscribe to Starter Plan'),
            ),
            ElevatedButton(
              onPressed: () => _createCheckoutSession('annuel'),
              child: Text('Subscribe to Pro Plan'),
            ),
            if (_status != null)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(_status!),
              ),
          ],
        ),
      ),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  final String url;

  const WebViewScreen({required this.url, super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    // Initialize WebViewController
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('schoollifetrack://success')) {
              Navigator.pop(context);
              // Handle success (update UI or notify parent widget)
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Subscription successful!')),
              );
              return NavigationDecision.prevent;
            } else if (request.url.startsWith('schoollifetrack://cancel')) {
              Navigator.pop(context);
              // Handle cancel
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Subscription cancelled')),
              );
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Stripe Checkout')),
      body: WebViewWidget(controller: _controller),
    );
  }
}
