import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/data/remote_data_source/storage_provider_remote_data_source.dart';
import 'package:gestion_archive/domain/entities/autre_entity.dart';
import 'package:gestion_archive/domain/entities/bulletin_entity.dart';
import 'package:gestion_archive/domain/entities/certificat_entity.dart';
import 'package:gestion_archive/domain/entities/diplome_entity.dart';
import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/presentation/cubit/document_scolaire/document_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etiquette/etiquette_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/document_scolaire/liste_doc_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_dropdown_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestion_archive/presentation/widgets/error_text_widget.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'dart:typed_data';

class EditDocPage extends StatefulWidget {
  final String uid;
  final DocumentEntity document;

  const EditDocPage({super.key, required this.uid, required this.document});

  @override
  State<EditDocPage> createState() => _EditDocPageState();
}

class _EditDocPageState extends State<EditDocPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  final _formKey = GlobalKey<FormState>();
  final _libelleController = TextEditingController();
  final _classeController = TextEditingController();
  final _periodeController = TextEditingController();
  final _niveauEtudeController = TextEditingController();
  final _specialiteController = TextEditingController();
  final _etablissementController = TextEditingController();
  final _dateObtentionController = TextEditingController();
  final _etiquetteLibelleController = TextEditingController();
  final _etiquetteDateController = TextEditingController();
  final _emetteurController = TextEditingController();
  final _categorieController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _delivranceDateController = TextEditingController();
  final _creationDateController = TextEditingController();

  String? selectedChild;
  String? selectedTypeDocument;
  String? selectedTypeCertificat = 'Sélectionner le type de Certificat';
  bool addEtiquette = false;
  String? etiquetteId;
  String? existingEtiquetteId;
  List<EtiquetteEntity> etiquettes = [];
  bool isCreatingNewEtiquette = true;
  bool _etudiantError = false;
  String? _etudiantErrorMessage;
  bool _isUploading = false;
  bool _fileError = false;
  String? _fileErrorMessage;
  bool _anneeScolaireError = false;
  String? _anneeScolaireErrorMessage;
  String? selectedYear;

  // Variables pour gérer le fichier
  Uint8List? _webFileBytes;
  File? _file;
  String? _fileUrl;
  bool _isImage = false;
  bool _isPdf = false;
  bool _isUnsupported = false;
  bool _pdfLoadFailed = false;

  @override
  void initState() {
    super.initState();
    _initializeFields();
    context.read<EtudiantCubit>().getEtudiants(widget.uid);
    context.read<EtiquetteCubit>().getEtiquettesByUserId(widget.uid);
    _fileUrl = widget.document.fichierUrl;
    _determineFileType();
  }

  void _initializeFields() {
    _libelleController.text = widget.document.libelleDocument ?? '';
    
    selectedYear = widget.document.anneeScolaire ?? '';
    if (widget.document is BulletinEntity) {
      final bulletin = widget.document as BulletinEntity;
      selectedTypeDocument = 'Bulletin';
      _classeController.text = bulletin.classe ?? '';
      _periodeController.text = bulletin.periode ?? '';
    } else if (widget.document is DiplomeEntity) {
      final diplome = widget.document as DiplomeEntity;
      selectedTypeDocument = 'Diplôme';
      _niveauEtudeController.text = diplome.niveauEtude ?? '';
      _specialiteController.text = diplome.specialite ?? '';
      _etablissementController.text = diplome.etablissement ?? '';
      _dateObtentionController.text = diplome.dateObtention ?? '';
    } else if (widget.document is CertificatEntity) {
      final certificat = widget.document as CertificatEntity;
      selectedTypeDocument = 'Certificat';
      _emetteurController.text = certificat.emetteur ?? '';
      _delivranceDateController.text = certificat.dateDelivrance ?? '';
      selectedTypeCertificat = certificat.typeCertificat ?? 'Sélectionner le type de Certificat';
    } else if (widget.document is AutreEntity) {
      final autre = widget.document as AutreEntity;
      selectedTypeDocument = 'Autre';
      _categorieController.text = autre.categorie ?? '';
      _descriptionController.text = autre.description ?? '';
      _creationDateController.text = autre.dateCreation ?? '';
    }
    selectedChild = widget.document.etudiantId;

    if (widget.document.etiquetteId != null) {
      addEtiquette = true;
      existingEtiquetteId = widget.document.etiquetteId;
    }
  }

  void _determineFileType() {
    if (_fileUrl == null) {
      setState(() {
        _isUnsupported = true;
        _isPdf = false;
        _isImage = false;
      });
      return;
    }

    final url = _fileUrl!.toLowerCase();
    String? extension;
    try {
      final fileName = url.split('/').last.split('?').first;
      if (fileName.contains('.')) {
        extension = fileName.split('.').last;
      }
    } catch (e) {
      print('Error extracting extension: $e');
    }

    if (extension == null) {
      if (url.contains('pdf')) {
        extension = 'pdf';
      } else if (url.contains('image') || ['jpg', 'jpeg', 'png'].any((ext) => url.contains(ext))) {
        extension = 'png';
      }
    }

    setState(() {
      if (extension == 'pdf') {
        _isPdf = true;
        _isImage = false;
        _isUnsupported = false;
      } else if (['jpg', 'jpeg', 'png'].contains(extension)) {
        _isImage = true;
        _isPdf = false;
        _isUnsupported = false;
      } else {
        _isUnsupported = true;
        _isPdf = false;
        _isImage = false;
      }
    });
  }

  @override
  void dispose() {
    _libelleController.dispose();
    _classeController.dispose();
    _periodeController.dispose();
    _niveauEtudeController.dispose();
    _specialiteController.dispose();
    _etablissementController.dispose();
    _dateObtentionController.dispose();
    _etiquetteLibelleController.dispose();
    _etiquetteDateController.dispose();
    _emetteurController.dispose();
    _categorieController.dispose();
    _descriptionController.dispose();
    _delivranceDateController.dispose();
    _creationDateController.dispose();
    super.dispose();
  }

  Future<void> getFile() async {
    try {
      setState(() {
        _isUploading = true;
        _fileError = false;
        _fileErrorMessage = null;
      });

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf', 'doc', 'docx', 'ppt', 'pptx'],
      );

      if (result == null) {
        setState(() {
          _isUploading = false;
        });
        return;
      }

      final fileName = result.files.single.name;
      final contentType = _getContentType(result.files.single.extension);

      if (kIsWeb) {
        _webFileBytes = result.files.single.bytes;
        _file = null;
      } else {
        _file = File(result.files.single.path!);
        _webFileBytes = null;
      }

      try {
        final downloadUrl = await StorageProviderRemoteDataSource.uploadDocument(
          file: _file,
          bytes: _webFileBytes,
          fileName: fileName,
          contentType: contentType,
        );
        setState(() {
          _fileUrl = downloadUrl;
          _isUploading = false;
          _determineFileType(); // Update file type after new URL is set
        });
      } catch (e) {
        setState(() {
          _isUploading = false;
          _fileError = true;
          _fileErrorMessage = "Erreur lors de l'upload : $e";
        });
        Fluttertoast.showToast(
          msg: "Erreur lors de l'upload du fichier : $e",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.CENTER,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
        _fileError = true;
        _fileErrorMessage = "Erreur lors de la sélection : $e";
      });
      Fluttertoast.showToast(
        msg: "Erreur lors de la sélection du fichier : $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }

  String? _getContentType(String? extension) {
    switch (extension?.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      case 'ppt':
      case 'pptx':
        return 'application/vnd.ms-powerpoint';
      default:
        return null;
    }
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      setState(() {
        _selectedIndex = index;
      });
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Dashboard(uid: widget.uid)),
      );
    }
  }

  void _showEtiquetteDialog() {
    bool localIsCreatingNewEtiquette = isCreatingNewEtiquette;
    String? localSelectedEtiquetteId = existingEtiquetteId;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setStateDialog) {
            return AlertDialog(
              title: const Text('Modifier une étiquette'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: localSelectedEtiquetteId,
                    decoration: InputDecoration(
                      labelText: "Étiquettes",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text("Choisir une étiquette"),
                      ),
                      ...etiquettes.map((etiquette) {
                        return DropdownMenuItem<String>(
                          value: etiquette.id,
                          child: Text(etiquette.libelle ?? 'Sans nom'),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setStateDialog(() {
                        localSelectedEtiquetteId = value;
                        localIsCreatingNewEtiquette = value == null;
                        if (!localIsCreatingNewEtiquette) {
                          _etiquetteLibelleController.clear();
                          _etiquetteDateController.clear();
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(child: Divider(thickness: 1, color: Colors.black)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text("Ou", style: TextStyle(color: Colors.black)),
                      ),
                      const Expanded(child: Divider(thickness: 1, color: Colors.black)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text("Saisir une nouvelle étiquette"),
                  CustomTextField(
                    label: "Libellé",
                    controller: _etiquetteLibelleController,
                    enabled: localIsCreatingNewEtiquette,
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (localIsCreatingNewEtiquette && (value == null || value.isEmpty)) {
                        return 'Veuillez entrer un libellé';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      addEtiquette = false;
                      etiquetteId = null;
                      existingEtiquetteId = null;
                      _etiquetteLibelleController.clear();
                      _etiquetteDateController.clear();
                    });
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (localIsCreatingNewEtiquette) {
                      if (_etiquetteLibelleController.text.isEmpty) {
                        Fluttertoast.showToast(
                          msg: "Veuillez entrer un libellé pour la nouvelle étiquette",
                          toastLength: Toast.LENGTH_SHORT,
                          gravity: ToastGravity.CENTER,
                          backgroundColor: Colors.red,
                          textColor: Colors.white,
                          fontSize: 16.0,
                        );
                        return;
                      }
                      final newEtiquette = EtiquetteEntity(
                        id: const Uuid().v4(),
                        libelle: _etiquetteLibelleController.text,
                        date: DateTime.now().toIso8601String(),
                        userId: widget.uid,
                      );
                      await context.read<EtiquetteCubit>().createEtiquetteSubmit(etiquette: newEtiquette);
                      setState(() {
                        etiquetteId = newEtiquette.id;
                        existingEtiquetteId = null;
                        addEtiquette = true;
                        isCreatingNewEtiquette = true;
                      });
                    } else {
                      setState(() {
                        etiquetteId = localSelectedEtiquetteId;
                        existingEtiquetteId = localSelectedEtiquetteId;
                        addEtiquette = true;
                        isCreatingNewEtiquette = false;
                      });
                    }
                    Navigator.pop(dialogContext);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('Valider', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _submitForm() {
    final validations = _validateForm();
    setState(() {
      _etudiantError = !validations['etudiant']!.$1;
      _etudiantErrorMessage = validations['etudiant']!.$2;
      _anneeScolaireError = !validations['anneeScolaire']!.$1;
      _anneeScolaireErrorMessage = validations['anneeScolaire']!.$2;
    });

    if (!_fileError && !_etudiantError && !_anneeScolaireError && _formKey.currentState!.validate()) {
      String? newEtiquetteId;
      if (addEtiquette && isCreatingNewEtiquette && _etiquetteLibelleController.text.isNotEmpty) {
        newEtiquetteId = etiquetteId;
      } else if (addEtiquette && !isCreatingNewEtiquette) {
        newEtiquetteId = existingEtiquetteId;
      } else if (!addEtiquette && existingEtiquetteId != null) {
        context.read<EtiquetteCubit>().deleteEtiquette(existingEtiquetteId!);
        newEtiquetteId = null;
      }

      DocumentEntity updatedDocument;
      if (selectedTypeDocument == 'Bulletin') {
        updatedDocument = BulletinEntity(
          id: widget.document.id,
          libelleDocument: _libelleController.text,
          fichierUrl: _fileUrl ?? widget.document.fichierUrl,
          dateAjout: widget.document.dateAjout,
          etudiantId: selectedChild != 'Sélectionner l\'enfant' ? selectedChild : null,
          etiquetteId: newEtiquetteId,
          userId: widget.uid,
          classe: _classeController.text,
          periode: _periodeController.text,
          anneeScolaire: selectedYear,
        );
      } else if (selectedTypeDocument == 'Diplôme') {
        updatedDocument = DiplomeEntity(
          id: widget.document.id,
          libelleDocument: _libelleController.text,
          fichierUrl: _fileUrl ?? widget.document.fichierUrl,
          dateAjout: widget.document.dateAjout,
          etudiantId: selectedChild != 'Sélectionner l\'enfant' ? selectedChild : null,
          etiquetteId: newEtiquetteId,
          userId: widget.uid,
          niveauEtude: _niveauEtudeController.text,
          specialite: _specialiteController.text,
          etablissement: _etablissementController.text,
          dateObtention: _dateObtentionController.text,
        );
      } else if (selectedTypeDocument == 'Certificat') {
        updatedDocument = CertificatEntity(
          id: widget.document.id,
          libelleDocument: _libelleController.text,
          fichierUrl: _fileUrl ?? widget.document.fichierUrl,
          dateAjout: widget.document.dateAjout,
          etudiantId: selectedChild != 'Sélectionner l\'enfant' ? selectedChild : null,
          etiquetteId: newEtiquetteId,
          userId: widget.uid,
          emetteur: _emetteurController.text,
          dateDelivrance: _delivranceDateController.text,
          typeCertificat: selectedTypeCertificat != 'Sélectionner le type de Certificat' ? selectedTypeCertificat : null,
        );
      } else {
        updatedDocument = AutreEntity(
          id: widget.document.id,
          libelleDocument: _libelleController.text,
          fichierUrl: _fileUrl ?? widget.document.fichierUrl,
          dateAjout: widget.document.dateAjout,
          etudiantId: selectedChild != 'Sélectionner l\'enfant' ? selectedChild : null,
          etiquetteId: newEtiquetteId,
          userId: widget.uid,
          categorie: _categorieController.text,
          description: _descriptionController.text,
          dateCreation: _creationDateController.text,
        );
      }

      _cleanDocumentFields();
      context.read<DocumentCubit>().updateDocument(updatedDocument);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ListeDocPage(uid: widget.uid)),
      );
      Fluttertoast.showToast(
        msg: "Document mis à jour avec succès !",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }

  Map<String, (bool, String?)> _validateForm() {
    return {
      'etudiant': validateEtudiant(selectedChild),
      'anneeScolaire': validateAnneeScolaire(selectedYear),
    };
  }

  (bool, String?) validateEtudiant(String? etudiantId) {
    if (etudiantId == null || etudiantId == 'Sélectionner l\'enfant') {
      return (false, "Veuillez sélectionner un enfant dans la liste.");
    }
    return (true, null);
  }

  (bool, String?) validateAnneeScolaire(String? anneeScolaire) {
    if (anneeScolaire == null) {
      return (false, "Veuillez sélectionner une année scolaire.");
    }
    return (true, null);
  }

  void _cleanDocumentFields() async {
    final Map<String, dynamic> resetData = {
      'typeDocument': null,
      'niveauEtude': null,
      'specialite': null,
      'etablissement': null,
      'dateObtention': null,
      'classe': null,
      'periode': null,
      'anneeScolaire': null,
      'emetteur': null,
      'dateDelivrance': null,
      'typeCertificat': null,
      'categorie': null,
      'description': null,
      'dateCreation': null,
    };

    await FirebaseFirestore.instance
        .collection('documents')
        .doc(widget.document.id)
        .update(resetData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
        ),
        title: Text(
          'Modifier un document',
          style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<EtiquetteCubit, EtiquetteState>(
            listener: (context, state) {
              if (state is EtiquetteLoaded) {
                setState(() {
                  etiquettes = state.etiquettes;
                });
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
          BlocListener<DocumentCubit, DocumentState>(
            listener: (context, state) {
              if (state is DocumentSuccess) {
                Fluttertoast.showToast(
                  msg: "Document mis à jour avec succès !",
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.CENTER,
                  backgroundColor: Colors.green,
                  textColor: Colors.white,
                  fontSize: 16.0,
                );
              } else if (state is DocumentFailure) {
                Fluttertoast.showToast(
                  msg: state.error ?? "Erreur lors de la mise à jour du document",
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
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20.0),
            margin: const EdgeInsets.only(top: 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlocBuilder<EtudiantCubit, EtudiantState>(
                    builder: (context, state) {
                      if (state is EtudiantLoading) {
                        return CustomDropdownWidget<String>(
                          value: null,
                          items: [],
                          onChanged: (value) {},
                          isLoading: true,
                        );
                      } else if (state is EtudiantLoaded) {
                        if (selectedChild != null &&
                            !state.etudiants.any((e) => e.id == selectedChild && e.active == true)) {
                          selectedChild = null;
                        }

                        final activeEtudiants = state.etudiants.where((etudiant) => etudiant.active == true).toList();

                        return CustomDropdownWidget<String>(
                          value: selectedChild,
                          items: [
                            'Sélectionner l\'enfant',
                            ...activeEtudiants.map((etudiant) => etudiant.id ?? '').toList(),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedChild = value;
                              _etudiantError = false;
                              _etudiantErrorMessage = null;
                            });
                          },
                          displayValue: (value) {
                            if (value == 'Sélectionner l\'enfant') return value!;
                            final etudiant = activeEtudiants.firstWhere(
                              (e) => e.id == value,
                              orElse: () => activeEtudiants.first,
                            );
                            return etudiant.firstName ?? 'Inconnu';
                          },
                          labelText: 'Enfant',
                          borderColor: _etudiantError ? AppColors.textRed : AppColors.textBlack,
                        );
                      } else if (state is EtudiantFailure) {
                        return CustomDropdownWidget<String>(
                          value: null,
                          items: [],
                          onChanged: (value) {},
                          errorMessage: "Erreur : ${state.error}",
                          borderColor: AppColors.textRed,
                        );
                      }
                      return CustomDropdownWidget<String>(
                        value: null,
                        items: [],
                        onChanged: (value) {},
                        labelText: 'Chargement des étudiants...',
                      );
                    },
                  ),
                  if (_etudiantError)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        _etudiantErrorMessage ?? '',
                        style: TextStyle(color: AppColors.textRed, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    label: "Libellé",
                    controller: _libelleController,
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer un libellé';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 10,),
                  SizedBox(
                    width: double.infinity,
                    child: DropdownButtonFormField<String>(
                      value: selectedYear,
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                      decoration: InputDecoration(
                        labelText: "Année scolaire",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: _anneeScolaireError ? AppColors.textRed : AppColors.textBlack,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: _anneeScolaireError ? AppColors.textRed : AppColors.textBlack,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text("Sélectionner l'année", style: TextStyle(fontSize: 12)),
                        ),
                        ...List.generate(
                          10,
                          (index) {
                            final currentYear = DateTime.now().year;
                            final startYear = currentYear - index;
                            return DropdownMenuItem<String>(
                              value: '$startYear/${startYear + 1}',
                              child: Text('$startYear/${startYear + 1}', style: const TextStyle(fontSize: 12)),
                            );
                          },
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedYear = value;
                          _anneeScolaireError = false;
                          _anneeScolaireErrorMessage = null;
                        });
                      },
                    ),
                  ),
                  ErrorTextWidget(hasError: _anneeScolaireError, message: _anneeScolaireErrorMessage),
                  const SizedBox(height: 20),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          height: 300,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildFilePreview(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            if (!_isUploading) {
                              getFile();
                              Fluttertoast.showToast(
                                msg: "Sélection d'un nouveau fichier...",
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.CENTER,
                                backgroundColor: Colors.blue,
                                textColor: Colors.white,
                                fontSize: 16.0,
                              );
                            }
                          },
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Text(
                              _isUploading
                                  ? 'Upload en cours...'
                                  : _fileUrl != null
                                      ? 'Cliquer ici pour uploader un nouveau fichier'
                                      : 'Aucun fichier sélectionné',
                              style: TextStyle(
                                color: _isUploading
                                    ? Colors.blue
                                    : _fileUrl != null
                                        ? Colors.green
                                        : Colors.grey,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                decoration: _fileUrl != null ? TextDecoration.underline : null,
                              ),
                            ),
                          ),
                        ),
                        if (_fileError)
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              _fileErrorMessage ?? '',
                              style: TextStyle(color: AppColors.textRed, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomDropdownWidget(
                    value: selectedTypeDocument,
                    items: [
                      'Sélectionner le type de document',
                      'Bulletin',
                      'Diplôme',
                      'Certificat',
                      'Autre',
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedTypeDocument = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  if (selectedTypeDocument == 'Bulletin') ...[
                    CustomTextField(
                      label: "Classe",
                      controller: _classeController,
                      keyboardType: TextInputType.text,
                    ),
                    CustomTextField(
                      label: "Période",
                      controller: _periodeController,
                      keyboardType: TextInputType.text,
                    ),
                  ],
                  if (selectedTypeDocument == 'Diplôme') ...[
                    CustomTextField(
                      label: "Niveau d'étude",
                      controller: _niveauEtudeController,
                      keyboardType: TextInputType.text,
                    ),
                    CustomTextField(
                      label: "Spécialité",
                      controller: _specialiteController,
                      keyboardType: TextInputType.text,
                    ),
                    CustomTextField(
                      label: "Établissement",
                      controller: _etablissementController,
                      keyboardType: TextInputType.text,
                    ),
                    CustomTextField(
                      label: "Date d'obtention",
                      controller: _dateObtentionController,
                      keyboardType: TextInputType.text,
                      suffixIcon: Icons.calendar_today,
                    ),
                  ],
                  if (selectedTypeDocument == 'Certificat') ...[
                    CustomDropdownWidget(
                      value: selectedTypeCertificat,
                      items: [
                        'Sélectionner le type de Certificat',
                        'Certificat1',
                        'Certificat2',
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedTypeCertificat = value;
                        });
                      },
                    ),
                    CustomTextField(
                      label: "Émetteur",
                      controller: _emetteurController,
                      keyboardType: TextInputType.text,
                    ),
                    CustomTextField(
                      label: "Date de délivrance",
                      controller: _delivranceDateController,
                      keyboardType: TextInputType.text,
                      suffixIcon: Icons.calendar_today,
                    ),
                  ],
                  if (selectedTypeDocument == 'Autre') ...[
                    CustomTextField(
                      label: "Catégorie",
                      controller: _categorieController,
                      keyboardType: TextInputType.text,
                    ),
                    CustomTextField(
                      label: "Date de création",
                      controller: _creationDateController,
                      keyboardType: TextInputType.text,
                      suffixIcon: Icons.calendar_today,
                    ),
                    CustomTextField(
                      label: "Description",
                      controller: _descriptionController,
                      keyboardType: TextInputType.text,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Checkbox(
                        value: addEtiquette,
                        onChanged: (value) {
                          setState(() {
                            addEtiquette = value!;
                            if (addEtiquette) {
                              _showEtiquetteDialog();
                            } else {
                              etiquetteId = null;
                              existingEtiquetteId = null;
                              _etiquetteLibelleController.clear();
                              _etiquetteDateController.clear();
                            }
                          });
                        },
                      ),
                      const Text('Ajouter une étiquette'),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: MyButton(
                      widthValue: 390,
                      heightValue: 45,
                      text: _isUploading ? "Mise à jour en cours..." : "Mettre à jour",
                      textColor: Colors.blue,
                      onPressed: _isUploading ? null : _submitForm,
                      borderColor: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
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
    );
  }

  Widget _buildFilePreview() {
    if (_isUploading) {
      return const Center(child: CircularProgressIndicator());
    } else if (_isImage) {
      if (_fileUrl != null) {
        return CachedNetworkImage(
          imageUrl: _fileUrl!,
          placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
          errorWidget: (context, url, error) => const Center(child: Icon(Icons.error, color: Colors.red)),
          fit: BoxFit.cover,
        );
      }
    } else if (_isPdf) {
      if (_fileUrl != null) {
        if (_pdfLoadFailed) {
          return const Center(child: Text('Erreur de prévisualisation PDF'));
        }
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: 300,
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          child: SfPdfViewer.network(
            _fileUrl!,
            onDocumentLoadFailed: (details) {
              setState(() {
                _pdfLoadFailed = true;
              });
            },
            canShowScrollHead: true,
            canShowScrollStatus: true,
            pageLayoutMode: PdfPageLayoutMode.continuous,
          ),
        );
      }
    } else if (_isUnsupported) {
      return Column(
        children: [
          const Text(
            'Type de fichier non pris en charge pour l\'affichage',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _fileUrl != null ? () async {
              final uri = Uri.parse(_fileUrl!);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Impossible d\'ouvrir le fichier')),
                );
              }
            } : null,
            icon: const Icon(Icons.download),
            label: const Text('Télécharger le fichier'),
          ),
        ],
      );
    }
    return const Center(child: Icon(Icons.file_copy, size: 50, color: Colors.grey));
  }
}