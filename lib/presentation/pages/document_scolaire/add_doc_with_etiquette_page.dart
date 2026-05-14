import 'dart:io';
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
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:gestion_archive/presentation/cubit/document_scolaire/document_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etiquette/etiquette_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/document_scolaire/liste_doc_page.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:gestion_archive/presentation/pages/login/login_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_dropdown_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/presentation/widgets/drawer_widget.dart';
import 'package:gestion_archive/presentation/widgets/error_text_widget.dart';
import 'package:uuid/uuid.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'dart:typed_data';

class AddDocWithEtiquettePage extends StatefulWidget {
  final String uid;
  const AddDocWithEtiquettePage({super.key, required this.uid});

  @override
  State<AddDocWithEtiquettePage> createState() =>
      _AddDocWithEtiquettePageState();
}

class _AddDocWithEtiquettePageState extends State<AddDocWithEtiquettePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  final _libelleController = TextEditingController();
  final _classeController = TextEditingController();
  final _periodeController = TextEditingController();
  final _niveauEtudeController = TextEditingController();
  final _specialiteController = TextEditingController();
  final _etablissementController = TextEditingController();
  final _dateObtentionController = TextEditingController();
  final _emetteurController = TextEditingController();
  final _categorieController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _delivranceDateController = TextEditingController();
  final _etiquetteLibelleController = TextEditingController();
  final _etiquetteDateController = TextEditingController();
  final _creationDateController = TextEditingController();
  int _selectedIndex = 0;

  String? _selectedEtudiantId;
  bool _etudiantError = false;
  String? _etudiantErrorMessage;
  bool _libelleError = false;
  String? _libelleErrorMessage;
  bool _anneeScolaireError = false;
  String? _anneeScolaireErrorMessage;
  bool _fileError = false;
  String? _fileErrorMessage;
  bool _isUploading = false;

  String? selectedTypeDocument = 'Sélectionner le type de document';
  String? selectedTypeCertificat = 'Sélectionner le type de Certificat';
  bool addEtiquette = false;
  String? etiquetteId;
  List<EtiquetteEntity> etiquettes = [];
  String? selectedExistingEtiquetteId;
  bool isCreatingNewEtiquette = true;

  Uint8List? _webFileBytes;
  String? _fileUrl;
  File? _file;
  bool _isImage = false;
  bool _isPdf = false;
  bool _isDoc = false;
  bool _isUnsupported = false;
  bool _pdfLoadFailed = false;
  String? selectedYear;

  @override
  void dispose() {
    _libelleController.dispose();
    _classeController.dispose();
    _periodeController.dispose();
    _niveauEtudeController.dispose();
    _specialiteController.dispose();
    _etablissementController.dispose();
    _dateObtentionController.dispose();
    _emetteurController.dispose();
    _categorieController.dispose();
    _descriptionController.dispose();
    _delivranceDateController.dispose();
    _etiquetteLibelleController.dispose();
    _etiquetteDateController.dispose();
    _creationDateController.dispose();
    super.dispose();
  }

  Future<void> getDocument() async {
    try {
      setState(() {
        _isUploading = true;
        _fileError = false;
        _fileErrorMessage = null;
      });

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'png',
          'jpg',
          'jpeg',
          'pdf',
          'doc',
          'docx',
          'ppt',
          'pptx',
        ],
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
      _determineFileType(result.files.single.extension);

      try {
        final downloadUrl =
            await StorageProviderRemoteDataSource.uploadDocument(
              file: _file,
              bytes: _webFileBytes,
              fileName: fileName,
              contentType: contentType,
            );
        setState(() {
          _fileUrl = downloadUrl;
          _isUploading = false;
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

  void _determineFileType(String? extension) {
    if (_fileUrl == null && _webFileBytes == null && _file == null) {
      setState(() {
        _isUnsupported = true;
        _isImage = false;
        _isPdf = false;
        _isDoc = false;
      });
      return;
    }

    final ext = extension?.toLowerCase();
    if (['jpg', 'jpeg', 'png'].contains(ext)) {
      setState(() {
        _isImage = true;
        _isPdf = false;
        _isDoc = false;
        _isUnsupported = false;
      });
    } else if (['pdf'].contains(ext)) {
      setState(() {
        _isPdf = true;
        _isImage = false;
        _isDoc = false;
        _isUnsupported = false;
      });
    } else if (['doc', 'docx', 'ppt', 'pptx'].contains(ext)) {
      setState(() {
        _isDoc = true;
        _isImage = false;
        _isPdf = false;
        _isUnsupported = false;
      });
    } else {
      setState(() {
        _isUnsupported = true;
        _isImage = false;
        _isPdf = false;
        _isDoc = false;
      });
    }
  }

  Map<String, (bool, String?)> _validateForm() {
    return {
      'etudiant': validateEtudiant(_selectedEtudiantId),
      'libelle': validateLibelle(_libelleController.text),
      'anneeScolaire': validateAnneeScolaire(selectedYear),
      'file': validateFile(_fileUrl, _webFileBytes, _file),
    };
  }

  (bool, String?) validateEtudiant(String? etudiantId) {
    if (etudiantId == null) {
      return (false, "Veuillez sélectionner un enfant dans la liste.");
    }
    return (true, null);
  }

  (bool, String?) validateLibelle(String? libelle) {
    if (libelle == null || libelle.isEmpty) {
      return (false, "Veuillez entrer un libellé pour le document.");
    }
    return (true, null);
  }

  (bool, String?) validateAnneeScolaire(String? anneeScolaire) {
    if (anneeScolaire == null) {
      return (false, "Veuillez sélectionner une année scolaire.");
    }
    return (true, null);
  }

  (bool, String?) validateFile(
    String? fileUrl,
    Uint8List? webFileBytes,
    File? file,
  ) {
    if (fileUrl == null && webFileBytes == null && file == null) {
      return (false, "Veuillez sélectionner un fichier à uploader.");
    }
    return (true, null);
  }

  void _submitForm() async {
    final validations = _validateForm();
    setState(() {
      _etudiantError = !validations['etudiant']!.$1;
      _etudiantErrorMessage = validations['etudiant']!.$2;
      _libelleError = !validations['libelle']!.$1;
      _libelleErrorMessage = validations['libelle']!.$2;
      _anneeScolaireError = !validations['anneeScolaire']!.$1;
      _anneeScolaireErrorMessage = validations['anneeScolaire']!.$2;
      _fileError = !validations['file']!.$1;
      _fileErrorMessage = validations['file']!.$2;
    });

    if (!_etudiantError &&
        !_libelleError &&
        !_anneeScolaireError &&
        !_fileError) {
      if (_formKey.currentState!.validate() &&
          _selectedEtudiantId != null &&
          selectedYear != null) {
        DocumentEntity document;
        final id = const Uuid().v4();

        if (_fileUrl == null && (_file != null || _webFileBytes != null)) {
          setState(() {
            _isUploading = true;
          });
          try {
            _fileUrl = await StorageProviderRemoteDataSource.uploadDocument(
              file: _file,
              bytes: _webFileBytes,
              fileName:
                  _file != null
                      ? StorageProviderRemoteDataSource.getNameOnly(_file!.path)
                      : DateTime.now().millisecondsSinceEpoch.toString(),
              contentType: _getContentType(
                _file?.path.split('.').last ?? 'png',
              ),
            );
          } catch (e) {
            setState(() {
              _isUploading = false;
              _fileError = true;
              _fileErrorMessage = "Erreur lors de l'upload : $e";
            });
            return;
          }
        }

        switch (selectedTypeDocument) {
          case 'Diplome':
            document = DiplomeEntity(
              id: id,
              libelleDocument: _libelleController.text,
              fichierUrl: _fileUrl,
              dateAjout: DateTime.now().toIso8601String(),
              etudiantId: _selectedEtudiantId!,
              etiquetteId: addEtiquette ? etiquetteId : null,
              userId: widget.uid,
              active: true,
              niveauEtude:
                  _niveauEtudeController.text.isNotEmpty
                      ? _niveauEtudeController.text
                      : null,
              specialite:
                  _specialiteController.text.isNotEmpty
                      ? _specialiteController.text
                      : null,
              etablissement:
                  _etablissementController.text.isNotEmpty
                      ? _etablissementController.text
                      : null,
              dateObtention:
                  _dateObtentionController.text.isNotEmpty
                      ? _dateObtentionController.text
                      : null,
              anneeScolaire: selectedYear,
            );
            break;
          case 'Bulletin':
            document = BulletinEntity(
              id: id,
              libelleDocument: _libelleController.text,
              fichierUrl: _fileUrl,
              dateAjout: DateTime.now().toIso8601String(),
              etudiantId: _selectedEtudiantId!,
              etiquetteId: addEtiquette ? etiquetteId : null,
              userId: widget.uid,
              active: true,
              classe:
                  _classeController.text.isNotEmpty
                      ? _classeController.text
                      : null,
              periode:
                  _periodeController.text.isNotEmpty
                      ? _periodeController.text
                      : null,
              anneeScolaire: selectedYear,
            );
            break;
          case 'Certificat':
            document = CertificatEntity(
              id: id,
              libelleDocument: _libelleController.text,
              fichierUrl: _fileUrl,
              dateAjout: DateTime.now().toIso8601String(),
              etudiantId: _selectedEtudiantId!,
              etiquetteId: addEtiquette ? etiquetteId : null,
              userId: widget.uid,
              active: true,
              emetteur:
                  _emetteurController.text.isNotEmpty
                      ? _emetteurController.text
                      : null,
              dateDelivrance:
                  _delivranceDateController.text.isNotEmpty
                      ? _delivranceDateController.text
                      : null,
              typeCertificat: selectedTypeCertificat,
              anneeScolaire: selectedYear,
            );
            break;
          case 'Autre':
            document = AutreEntity(
              id: id,
              libelleDocument: _libelleController.text,
              fichierUrl: _fileUrl,
              dateAjout: DateTime.now().toIso8601String(),
              etudiantId: _selectedEtudiantId!,
              etiquetteId: addEtiquette ? etiquetteId : null,
              userId: widget.uid,
              active: true,
              categorie:
                  _categorieController.text.isNotEmpty
                      ? _categorieController.text
                      : null,
              description:
                  _descriptionController.text.isNotEmpty
                      ? _descriptionController.text
                      : null,
              dateCreation:
                  _creationDateController.text.isNotEmpty
                      ? _creationDateController.text
                      : DateTime.now().toIso8601String(),
              anneeScolaire: selectedYear,
            );
            break;
          default:
            document = DocumentEntity(
              id: id,
              libelleDocument: _libelleController.text,
              fichierUrl: _fileUrl,
              dateAjout: DateTime.now().toIso8601String(),
              etudiantId: _selectedEtudiantId!,
              etiquetteId: addEtiquette ? etiquetteId : null,
              userId: widget.uid,
              active: true,
              anneeScolaire: selectedYear,
            );
        }
        setState(() {
          _isUploading = false;
        });
        context.read<DocumentCubit>().createDocumentSubmit(document: document);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ListeDocPage(uid: widget.uid)),
        );
      } else {
        setState(() {
          if (selectedYear == null) {
            _anneeScolaireError = true;
            _anneeScolaireErrorMessage =
                "Veuillez sélectionner une année scolaire.";
          }
        });
      }
    }
  }

  void _showEtiquetteDialog() {
    bool localIsCreatingNewEtiquette = true;
    String? localSelectedEtiquetteId;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setStateDialog) {
            return AlertDialog(
              title: const Text('Ajouter une étiquette'),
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
                      const Expanded(
                        child: Divider(thickness: 1, color: Colors.black),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          "Ou",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      const Expanded(
                        child: Divider(thickness: 1, color: Colors.black),
                      ),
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
                      if (localIsCreatingNewEtiquette &&
                          (value == null || value.isEmpty)) {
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
                      selectedExistingEtiquetteId = null;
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
                          msg:
                              "Veuillez entrer un libellé pour la nouvelle étiquette",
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
                      await context
                          .read<EtiquetteCubit>()
                          .createEtiquetteSubmit(etiquette: newEtiquette);
                      setState(() {
                        etiquetteId = newEtiquette.id;
                        selectedExistingEtiquetteId = null;
                        addEtiquette = true;
                        isCreatingNewEtiquette = true;
                      });
                    } else {
                      setState(() {
                        etiquetteId = localSelectedEtiquetteId;
                        selectedExistingEtiquetteId = localSelectedEtiquetteId;
                        addEtiquette = true;
                        isCreatingNewEtiquette = false;
                      });
                    }
                    Navigator.pop(dialogContext);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text(
                    'Ajouter',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<EtudiantCubit>().getEtudiants(widget.uid);
    context.read<EtiquetteCubit>().getEtiquettesByUserId(widget.uid);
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
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
          ),
          title: Text(
            'Ajouter un document',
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
                    msg:
                        state.error ??
                        "Erreur lors du chargement des étiquettes",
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
                    msg: "Document ajouté avec succès !",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                    backgroundColor: Colors.green,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
                } else if (state is DocumentFailure) {
                  Fluttertoast.showToast(
                    msg: state.error ?? "Erreur lors de l'ajout du document",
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
              height: MediaQuery.of(context).size.height,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20.0,
              ),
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
                        if (state is EtudiantLoaded) {
                          final filteredEtudiants =
                              state.etudiants
                                  .where(
                                    (etudiant) =>
                                        etudiant.userId == widget.uid &&
                                        etudiant.active == true,
                                  )
                                  .toList();
                          return CustomDropdownWidget<String>(
                            value: _selectedEtudiantId,
                            items:
                                filteredEtudiants
                                    .map((etudiant) => etudiant.id)
                                    .whereType<String>()
                                    .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedEtudiantId = value;
                                _etudiantError = false;
                                _etudiantErrorMessage = null;
                              });
                            },
                            displayValue: (value) {
                              final etudiant = filteredEtudiants.firstWhere(
                                (e) => e.id == value,
                                orElse: () => filteredEtudiants.first,
                              );
                              return etudiant.firstName ?? 'Inconnu';
                            },
                            labelText: "Les enfants",
                            borderColor:
                                _etudiantError
                                    ? AppColors.textRed
                                    : AppColors.textBlack,
                          );
                        } else if (state is EtudiantFailure) {
                          return Text(
                            "Erreur lors du chargement des enfants : ${state.error}",
                            style: const TextStyle(fontSize: 14),
                          );
                        } else {
                          return const Text(
                            "Chargement des enfants...",
                            style: TextStyle(fontSize: 14),
                          );
                        }
                      },
                    ),
                    ErrorTextWidget(
                      hasError: _etudiantError,
                      message: _etudiantErrorMessage,
                    ),
                    const SizedBox(height: 5),
                    CustomTextField(
                      label: "Libellé",
                      controller: _libelleController,
                      keyboardType: TextInputType.text,
                      validator:
                          (value) =>
                              value == null || value.isEmpty
                                  ? 'Veuillez entrer un libellé'
                                  : null,
                      hasError: _libelleError,
                    ),
                    ErrorTextWidget(
                      hasError: _libelleError,
                      message: _libelleErrorMessage,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: DropdownButtonFormField<String>(
                        value: selectedYear,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                        ),
                        decoration: InputDecoration(
                          /* labelText: "Année scolaire", */
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                              color:
                                  _anneeScolaireError
                                      ? AppColors.textRed
                                      : AppColors.textBlack,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                              color:
                                  _anneeScolaireError
                                      ? AppColors.textRed
                                      : AppColors.textBlack,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 8,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text(
                              "Sélectionner l'année",
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          ...List.generate(10, (index) {
                            final currentYear = DateTime.now().year;
                            final startYear = currentYear - index;
                            return DropdownMenuItem<String>(
                              value: '$startYear/${startYear + 1}',
                              child: Text(
                                '$startYear/${startYear + 1}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }),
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
                    ErrorTextWidget(
                      hasError: _anneeScolaireError,
                      message: _anneeScolaireErrorMessage,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _isUploading
                                    ? 'Upload en cours...'
                                    : _fileUrl != null ||
                                        _webFileBytes != null ||
                                        _file != null
                                    ? 'Fichier sélectionné'
                                    : 'Aucun fichier sélectionné',
                                style: TextStyle(
                                  color:
                                      _isUploading
                                          ? Colors.blue
                                          : _fileUrl != null ||
                                              _webFileBytes != null ||
                                              _file != null
                                          ? Colors.green
                                          : Colors.grey,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.upload_file),
                              onPressed: _isUploading ? null : getDocument,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_webFileBytes != null ||
                            _file != null ||
                            _fileUrl != null)
                          Container(
                            height: 200,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _buildPreview(),
                          ),
                      ],
                    ),
                    ErrorTextWidget(
                      hasError: _fileError,
                      message: _fileErrorMessage,
                    ),
                    const SizedBox(height: 10),
                    CustomDropdownWidget(
                      value: selectedTypeDocument,
                      items: [
                        'Sélectionner le type de document',
                        'Bulletin',
                        'Diplome',
                        'Certificat',
                        'Autre',
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedTypeDocument = value;
                        });
                      },
                    ),
                    const SizedBox(height: 5),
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
                    if (selectedTypeDocument == 'Diplome') ...[
                      CustomTextField(
                        label: "Niveau étude",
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
                        label: "Date délivrance",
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
                    const SizedBox(height: 5),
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
                                selectedExistingEtiquetteId = null;
                                _etiquetteLibelleController.clear();
                                _etiquetteDateController.clear();
                              }
                            });
                          },
                        ),
                        const Text('Ajouter une étiquette'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: MyButton(
                        widthValue: 390,
                        heightValue: 45,
                        text:
                            _isUploading
                                ? "Enregistrement en cours..."
                                : "Enregistrer",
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
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'Recherche',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (_isUploading) {
      return const Center(child: CircularProgressIndicator());
    } else if (_isImage) {
      if (kIsWeb && _webFileBytes != null) {
        return Image.memory(_webFileBytes!, fit: BoxFit.contain);
      } else if (_file != null) {
        return Image.file(_file!, fit: BoxFit.contain);
      } else if (_fileUrl != null) {
        return CachedNetworkImage(
          imageUrl: _fileUrl!,
          placeholder:
              (context, url) =>
                  const Center(child: CircularProgressIndicator()),
          errorWidget:
              (context, url, error) =>
                  const Center(child: Icon(Icons.error, color: Colors.red)),
          fit: BoxFit.contain,
        );
      }
    } else if (_isPdf) {
      if (kIsWeb && _webFileBytes != null) {
        return _pdfLoadFailed
            ? const Center(child: Text('Erreur de prévisualisation PDF'))
            : SfPdfViewer.memory(
              _webFileBytes!,
              pageLayoutMode: PdfPageLayoutMode.single,
              initialZoomLevel: 1.0,
              onDocumentLoadFailed: (details) {
                setState(() {
                  _pdfLoadFailed = true;
                });
              },
            );
      } else if (_file != null) {
        return _pdfLoadFailed
            ? const Center(child: Text('Erreur de prévisualisation PDF'))
            : SfPdfViewer.file(
              _file!,
              pageLayoutMode: PdfPageLayoutMode.single,
              initialZoomLevel: 1.0,
              onDocumentLoadFailed: (details) {
                setState(() {
                  _pdfLoadFailed = true;
                });
              },
            );
      } else if (_fileUrl != null) {
        return _pdfLoadFailed
            ? const Center(child: Text('Erreur de prévisualisation PDF'))
            : SfPdfViewer.network(
              _fileUrl!,
              pageLayoutMode: PdfPageLayoutMode.single,
              initialZoomLevel: 1.0,
              onDocumentLoadFailed: (details) {
                setState(() {
                  _pdfLoadFailed = true;
                });
              },
            );
      }
    } else if (_isDoc) {
      return const Center(
        child: Text('Prévisualisation non disponible pour DOC/PPT'),
      );
    } else if (_isUnsupported) {
      return const Center(child: Text('Type de fichier non pris en charge'));
    }
    return const Center(child: CircularProgressIndicator());
  }
}
