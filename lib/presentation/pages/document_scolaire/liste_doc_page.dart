import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/document_scolaire/document_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etiquette/etiquette_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/abonnement/abonnement_page.dart';
import 'package:gestion_archive/presentation/pages/document_scolaire/add_doc_with_etiquette_page.dart';
import 'package:gestion_archive/presentation/pages/document_scolaire/detail_doc_page.dart';
import 'package:gestion_archive/presentation/pages/document_scolaire/edit_doc_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';

class ListeDocPage extends StatefulWidget {
  final String uid;
  const ListeDocPage({super.key, required this.uid});

  @override
  State<ListeDocPage> createState() => _ListeDocPageState();
}

class _ListeDocPageState extends State<ListeDocPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  final _etiquetteLibelleController = TextEditingController();
  final _etiquetteDateController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  Timer? _trialTimer;

  String? selectedChildId;
  String? selectedEtiquetteId;
  String? selectedYear;
  List<DocumentEntity> documents = [];
  List<DocumentEntity> filteredDocuments = [];
  List<EtiquetteEntity> etiquettes = [];

  bool _childError = false;
  String? _childErrorMessage;
  bool _etiquetteError = false;
  String? _etiquetteErrorMessage;
  bool _yearError = false;
  String? _yearErrorMessage;

  DateTime? _trialEndDate;
  int _minutesRemaining = 0;
  bool _isTrialActive = false;
  bool _isSubscribed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    context.read<DocumentCubit>().getDocumentsByUser(widget.uid);
    context.read<EtiquetteCubit>().getEtiquettesByUserId(widget.uid);
    context.read<EtudiantCubit>().getEtudiants(widget.uid);
    _loadSubscriptionStatus();

    _trialTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_trialEndDate != null) {
        _calculateTrialTime();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _trialTimer?.cancel();
    _etiquetteLibelleController.dispose();
    _etiquetteDateController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSubscriptionStatus() async {
    try {
      final abonnementSnapshot = await FirebaseFirestore.instance
          .collection('abonnements')
          .where('userId', isEqualTo: widget.uid)
          .where('status', whereIn: ['active', 'en_attente'])
          .limit(1)
          .get();

      if (abonnementSnapshot.docs.isNotEmpty) {
        final abonnementData = abonnementSnapshot.docs.first.data();
        final isTrial = abonnementData['isTrial'] as bool? ?? false;
        final endDateStr = isTrial
            ? abonnementData['trialEnd'] as String?
            : abonnementData['dateFin'] as String?;

        if (endDateStr != null) {
          final endDate = DateTime.parse(endDateStr);
          final now = DateTime.now();
          setState(() {
            if (now.isBefore(endDate)) {
              if (isTrial) {
                _isTrialActive = true;
                _trialEndDate = endDate;
                _calculateTrialTime();
              } else {
                _isSubscribed = true;
              }
            } else {
              _isTrialActive = false;
              _isSubscribed = false;
            }
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Erreur lors du chargement des données d'abonnement : $e";
      });
    }
  }

  void _calculateTrialTime() {
    if (_trialEndDate != null) {
      try {
        final now = DateTime.now();
        final difference = _trialEndDate!.difference(now).inMinutes;
        setState(() {
          _minutesRemaining = difference > 0 ? difference : 0;
          _isTrialActive = difference > 0;
        });
      } catch (e) {
        setState(() {
          _errorMessage = "Erreur lors du calcul du temps d'essai : $e";
          _isTrialActive = false;
        });
      }
    }
  }

  void _showTrialEndedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Expanded(
              child: Text(
                "Votre période d'essai est terminée, veuillez vous abonner pour profiter pleinement de toutes les fonctionnalités.",
                style: TextStyle(color: Colors.white),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AbonnementPage(uid: widget.uid)),
                );
              },
              child: const Text(
                "S'abonner",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  bool _canPerformActions() {
    if (_isTrialActive || _isSubscribed) {
      return true;
    } else {
      _showTrialEndedMessage();
      return false;
    }
  }

  void _applyFilters(List<DocumentEntity> allDocuments) {
    setState(() {
      filteredDocuments = List.from(allDocuments);

      if (selectedChildId != null) {
        filteredDocuments =
            filteredDocuments.where((e) => e.etudiantId == selectedChildId).toList();
      }
      if (selectedYear != null && selectedYear != 'Année') {
        filteredDocuments =
            filteredDocuments.where((e) => e.anneeScolaire == selectedYear).toList();
      }
      if (selectedEtiquetteId != null) {
        filteredDocuments =
            filteredDocuments.where((e) => e.etiquetteId == selectedEtiquetteId).toList();
      }
    });
  }

  void _applyFiltersWithDebounce(List<DocumentEntity> allDocuments) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _applyFilters(allDocuments);
    });
  }

  void _filterDocuments(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        if (query.isEmpty) {
          _applyFilters(documents);
        } else {
          filteredDocuments = documents.where((document) {
            final libelle = document.libelleDocument?.toLowerCase() ?? '';
            return libelle.contains(query.toLowerCase());
          }).toList();
          if (selectedChildId != null) {
            filteredDocuments =
                filteredDocuments.where((e) => e.etudiantId == selectedChildId).toList();
          }
          if (selectedYear != null && selectedYear != 'Année') {
            filteredDocuments =
                filteredDocuments.where((e) => e.anneeScolaire == selectedYear).toList();
          }
          if (selectedEtiquetteId != null) {
            filteredDocuments =
                filteredDocuments.where((e) => e.etiquetteId == selectedEtiquetteId).toList();
          }
        }
      });
    });
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      setState(() {
        _selectedIndex = index;
      });
      switch (index) {
        case 0:
        case 1:
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
          );
          break;
      }
    }
  }

  void _showDeleteConfirmationDialog(String documentId) {
    if (!_canPerformActions()) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Center(child: Text("Confirmer la suppression")),
          content: SizedBox(
            height: 100,
            child: const Center(
              child: Text("Voulez-vous vraiment supprimer ce document ?"),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MyButton(
                  widthValue: 120,
                  heightValue: 25,
                  text: "Annuler",
                  textColor: Colors.red,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  borderColor: Colors.red,
                ),
                MyButton(
                  widthValue: 120,
                  heightValue: 25,
                  text: "Confirmer",
                  textColor: const Color(0xFF52BBF3),
                  onPressed: () async {
                    context.read<DocumentCubit>().deleteDocument(documentId, widget.uid);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ListeDocPage(uid: widget.uid)),
                    );
                  },
                  borderColor: const Color(0xFF52BBF3),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  String _formatRelativeDate(String? dateAjout) {
    if (dateAjout == null) return "Sans date";
    final date = DateTime.parse(dateAjout);
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return "il y a $years an${years > 1 ? 's' : ''}";
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return "il y a $months mois";
    } else if (difference.inDays > 0) {
      return "il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}";
    } else if (difference.inHours > 0) {
      return "il y a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}";
    } else if (difference.inMinutes > 0) {
      return "il y a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}";
    } else {
      return "à l'instant";
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is UnAuthenticated) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LoginPage()),
          );
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: CustomDrawerWidget(uid: widget.uid),
        backgroundColor: Colors.blue,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
              );
            },
            icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
          ),
          title: Text(
            "Documents",
            style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
          ),
          centerTitle: true,
          backgroundColor: Colors.blue,
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(Icons.notifications, color: AppColors.backgroundColor),
              onPressed: () {},
            ),
          ],
        ),
        body: MultiBlocListener(
          listeners: [
            BlocListener<DocumentCubit, DocumentState>(
              listener: (context, state) {
                if (state is DocumentLoaded) {
                  setState(() {
                    documents = state.documents;
                    _applyFilters(documents);
                  });
                } else if (state is DocumentDeleted) {
                  context.read<DocumentCubit>().getDocumentsByUser(widget.uid);
                  Fluttertoast.showToast(
                    msg: "Document supprimé avec succès !",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                    backgroundColor: Colors.green,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                } else if (state is DocumentFailure) {
                  Fluttertoast.showToast(
                    msg: state.error ?? "Erreur lors de la gestion des documents",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                }
              },
            ),
            BlocListener<EtiquetteCubit, EtiquetteState>(
              listener: (context, state) {
                if (state is EtiquetteLoaded) {
                  setState(() {
                    etiquettes = state.etiquettes;
                    if (selectedEtiquetteId != null &&
                        !state.etiquettes.any((e) => e.id == selectedEtiquetteId)) {
                      selectedEtiquetteId = null;
                    }
                  });
                  _applyFilters(documents);
                } else if (state is EtiquetteFailure) {
                  Fluttertoast.showToast(
                    msg: state.error ?? "Erreur lors du chargement des étiquettes",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                }
              },
            ),
          ],
          child: BlocBuilder<DocumentCubit, DocumentState>(
            builder: (context, state) {
              if (state is DocumentLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (_errorMessage != null) {
                return Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }
              return Container(
                margin: const EdgeInsets.only(top: 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.04,
                        vertical: MediaQuery.of(context).size.height * 0.02,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Filtrer par :',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 35,
                            child: TextField(
                              controller: _searchController,
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                hintText: "Rechercher un document...",
                                hintStyle: const TextStyle(fontSize: 12),
                                prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 16),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, color: Colors.grey, size: 16),
                                        onPressed: () {
                                          _searchController.clear();
                                          _filterDocuments('');
                                        },
                                      )
                                    : null,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: Colors.grey),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: Colors.grey),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: Colors.blue),
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                              ),
                              onChanged: _filterDocuments,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.4,
                                  child: BlocBuilder<EtudiantCubit, EtudiantState>(
                                    builder: (context, state) {
                                      if (state is EtudiantLoaded) {
                                        final activeEtudiants =
                                            state.etudiants.where((etudiant) => etudiant.active == true).toList();
                                        return SizedBox(
                                          height: MediaQuery.of(context).size.width * 0.08,
                                          child: DropdownButtonFormField<String>(
                                            value: selectedChildId,
                                            style: const TextStyle(fontSize: 12, color: Colors.black),
                                            decoration: InputDecoration(
                                              hintText: "Sélectionner l'étudiant",
                                              hintStyle: const TextStyle(fontSize: 12),
                                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8),
                                                borderSide: BorderSide(
                                                  color: _childError ? AppColors.textRed : AppColors.textBlack,
                                                ),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8),
                                                borderSide: BorderSide(
                                                  color: _childError ? AppColors.textRed : AppColors.textBlack,
                                                ),
                                              ),
                                              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
                                            ),
                                            items: [
                                              const DropdownMenuItem<String>(
                                                value: null,
                                                child: Text(
                                                  "Sélectionner l'enfant",
                                                  style: TextStyle(fontSize: 12),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              ...activeEtudiants.map((etudiant) {
                                                return DropdownMenuItem<String>(
                                                  value: etudiant.id,
                                                  child: Text(
                                                    etudiant.firstName ?? 'Inconnu',
                                                    style: const TextStyle(fontSize: 12),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                );
                                              }).toList(),
                                            ],
                                            onChanged: (value) {
                                              setState(() {
                                                selectedChildId = value;
                                                _childError = false;
                                                _childErrorMessage = null;
                                              });
                                              _applyFiltersWithDebounce(documents);
                                            },
                                          ),
                                        );
                                      } else if (state is EtudiantFailure) {
                                        return const Text("Erreur", style: TextStyle(fontSize: 12, color: Colors.red));
                                      }
                                      return const Text("Chargement...", style: TextStyle(fontSize: 12));
                                    },
                                  ),
                                ),
                                const SizedBox(width: 4),
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.25,
                                  child: BlocBuilder<EtiquetteCubit, EtiquetteState>(
                                    builder: (context, state) {
                                      if (state is EtiquetteLoaded) {
                                        if (selectedEtiquetteId != null &&
                                            !state.etiquettes.any((e) => e.id == selectedEtiquetteId)) {
                                          selectedEtiquetteId = null;
                                        }
                                        return SizedBox(
                                          height: MediaQuery.of(context).size.width * 0.08,
                                          child: DropdownButtonFormField<String>(
                                            value: selectedEtiquetteId,
                                            style: const TextStyle(fontSize: 12, color: Colors.black),
                                            decoration: InputDecoration(
                                              hintText: "Étiquettes",
                                              hintStyle: const TextStyle(fontSize: 12),
                                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8),
                                                borderSide: BorderSide(
                                                  color: _etiquetteError ? AppColors.textRed : AppColors.textBlack,
                                                ),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8),
                                                borderSide: BorderSide(
                                                  color: _etiquetteError ? AppColors.textRed : AppColors.textBlack,
                                                ),
                                              ),
                                              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
                                            ),
                                            items: [
                                              const DropdownMenuItem<String>(
                                                value: null,
                                                child: Text(
                                                  "Étiquettes",
                                                  style: TextStyle(fontSize: 12),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              ...state.etiquettes.map((etiquette) {
                                                return DropdownMenuItem<String>(
                                                  value: etiquette.id,
                                                  child: Text(
                                                    etiquette.libelle ?? 'Inconnu',
                                                    style: const TextStyle(fontSize: 12),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                );
                                              }).toList(),
                                            ],
                                            onChanged: (value) {
                                              setState(() {
                                                selectedEtiquetteId = value;
                                                _etiquetteError = false;
                                                _etiquetteErrorMessage = null;
                                              });
                                              _applyFiltersWithDebounce(documents);
                                            },
                                          ),
                                        );
                                      } else if (state is EtiquetteFailure) {
                                        return const Text("Erreur", style: TextStyle(fontSize: 12, color: Colors.red));
                                      }
                                      return const Text("Chargement...", style: TextStyle(fontSize: 12));
                                    },
                                  ),
                                ),
                                const SizedBox(width: 4),
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.25,
                                  child: SizedBox(
                                    height: MediaQuery.of(context).size.width * 0.08,
                                    child: DropdownButtonFormField<String>(
                                      value: selectedYear,
                                      style: const TextStyle(fontSize: 12, color: Colors.black),
                                      decoration: InputDecoration(
                                        hintText: "Année",
                                        hintStyle: const TextStyle(fontSize: 12),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          borderSide: BorderSide(
                                            color: _yearError ? AppColors.textRed : AppColors.textBlack,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          borderSide: BorderSide(
                                            color: _yearError ? AppColors.textRed : AppColors.textBlack,
                                          ),
                                        ),
                                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                                      ),
                                      items: [
                                        const DropdownMenuItem<String>(
                                          value: null,
                                          child: Text("Année", style: TextStyle(fontSize: 12)),
                                        ),
                                        ...List.generate(10, (index) {
                                          final currentYear = DateTime.now().year; // 2025
                                          final startYear = currentYear - index;
                                          final endYear = startYear + 1;
                                          final yearOption = '$startYear/$endYear';
                                          return DropdownMenuItem<String>(
                                            value: yearOption,
                                            child: Text(
                                              yearOption,
                                              style: const TextStyle(fontSize: 12),
                                            ),
                                          );
                                        }),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          selectedYear = value;
                                          _yearError = false;
                                          _yearErrorMessage = null;
                                        });
                                        _applyFiltersWithDebounce(documents);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filteredDocuments.isEmpty
                          ? const Center(
                              child: Text(
                                "Aucun document trouvé.",
                                style: TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: filteredDocuments.length,
                              separatorBuilder: (context, index) => const Divider(
                                color: Colors.grey,
                                thickness: 1,
                                height: 0.5,
                              ),
                              itemBuilder: (context, index) {
                                final document = filteredDocuments[index];
                                final associatedEtiquette = etiquettes.firstWhere(
                                  (etiquette) => etiquette.id == document.etiquetteId,
                                  orElse: () => EtiquetteEntity(libelle: 'Sans étiquette', id: null),
                                );

                                return InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DetailDocPage(
                                          uid: widget.uid,
                                          document: document,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.picture_as_pdf, color: Colors.blue),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      document.libelleDocument ?? 'Sans titre',
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  Text(
                                                    _formatRelativeDate(document.dateAjout),
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              if (associatedEtiquette.libelle != null)
                                                Text(
                                                  associatedEtiquette.libelle!,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        PopupMenuButton<String>(
                                          icon: const Icon(Icons.more_horiz, color: Colors.grey),
                                          onSelected: (value) {
                                            switch (value) {
                                              case 'afficher':
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => DetailDocPage(
                                                      uid: widget.uid,
                                                      document: document,
                                                    ),
                                                  ),
                                                );
                                                break;
                                              case 'modifier':
                                                if (!_canPerformActions()) return;
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => EditDocPage(
                                                      uid: widget.uid,
                                                      document: document,
                                                    ),
                                                  ),
                                                );
                                                break;
                                              case 'supprimer':
                                                _showDeleteConfirmationDialog(document.id!);
                                                break;
                                            }
                                          },
                                          itemBuilder: (BuildContext context) => [
                                            const PopupMenuItem<String>(
                                              value: 'afficher',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.visibility),
                                                  SizedBox(width: 5),
                                                  Text('Afficher'),
                                                ],
                                              ),
                                            ),
                                            const PopupMenuItem<String>(
                                              value: 'modifier',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.edit),
                                                  SizedBox(width: 5),
                                                  Text('Modifier'),
                                                ],
                                              ),
                                            ),
                                            const PopupMenuItem<String>(
                                              value: 'supprimer',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.delete),
                                                  SizedBox(width: 5),
                                                  Text('Supprimer'),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    SizedBox(height: 60),
                  ],
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(color: Colors.blue),
          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            currentIndex: _selectedIndex > 1 ? 0 : _selectedIndex,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
              BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Recherche'),
              BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            if (!_canPerformActions()) return;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddDocWithEtiquettePage(uid: widget.uid),
              ),
            );
          },
          backgroundColor: Colors.blue,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}