import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/domain/entities/autre_entity.dart';
import 'package:gestion_archive/domain/entities/bulletin_entity.dart';
import 'package:gestion_archive/domain/entities/certificat_entity.dart';
import 'package:gestion_archive/domain/entities/diplome_entity.dart';
import 'package:gestion_archive/domain/entities/document_entity.dart';
import 'package:gestion_archive/domain/entities/etiquette_entity.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/presentation/cubit/etiquette/etiquette_cubit.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/home/dashboard.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailDocPage extends StatefulWidget {
  final String uid;
  final DocumentEntity document;

  const DetailDocPage({super.key, required this.uid, required this.document});

  @override
  State<DetailDocPage> createState() => _DetailDocPageState();
}

class _DetailDocPageState extends State<DetailDocPage> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _pdfLoadFailed = false;
  bool _isImage = false;
  bool _isPdf = false;
  bool _isUnsupported = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
    context.read<EtudiantCubit>().getEtudiants(widget.uid);
    context.read<EtiquetteCubit>().getEtiquettesById(widget.document.etiquetteId ?? '');
    _determineFileType();
  }

  void _determineFileType() {
    if (widget.document.fichierUrl == null) {
      setState(() {
        _isUnsupported = true;
        _isPdf = false;
        _isImage = false;
      });
      return;
    }

    final url = widget.document.fichierUrl!.toLowerCase();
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

    if (extension == 'pdf') {
      setState(() {
        _isPdf = true;
        _isImage = false;
        _isUnsupported = false;
      });
    } else if (['jpg', 'jpeg', 'png'].contains(extension)) {
      setState(() {
        _isImage = true;
        _isPdf = false;
        _isUnsupported = false;
      });
    } else {
      setState(() {
        _isUnsupported = true;
        _isPdf = false;
        _isImage = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _getEtudiantName(String? etudiantId, List<dynamic> etudiants) {
    if (etudiantId == null) return 'Non spécifié';
    final etudiant = etudiants.firstWhere(
      (e) => e.id == etudiantId,
      orElse: () => EtudiantEntity(),
    );
    return etudiant.firstName ?? 'Inconnu';
  }

  String _getEtiquetteInfo(String? etiquetteId, List<dynamic> etiquettes) {
    if (etiquetteId == null) return 'Aucune étiquette';
    final etiquette = etiquettes.firstWhere(
      (e) => e.id == etiquetteId,
      orElse: () => EtiquetteEntity(),
    );
    return etiquette.libelle ?? 'Inconnue';
  }

  Future<void> _downloadFile(String? url) async {
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun fichier disponible pour téléchargement')),
      );
      return;
    }
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir le fichier')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du téléchargement : $e')),
      );
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Non spécifiée';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('yyyy-MM-dd').format(date);
    } catch (e) {
      return dateStr;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.document.libelleDocument ?? 'Détails du document',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _animation.value,
                      child: child,
                    );
                  },
                  child: Builder(
                    builder: (context) {
                      if (_isPdf) {
                        if (_pdfLoadFailed) {
                          return const Center(child: Text('Erreur de chargement du PDF'));
                        }
                        return ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: 300,
                            maxHeight: MediaQuery.of(context).size.height * 0.6,
                          ),
                          child: SfPdfViewer.network(
                            widget.document.fichierUrl!,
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
                      } else if (_isImage) {
                        return CachedNetworkImage(
                          imageUrl: widget.document.fichierUrl!,
                          placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => const Center(child: Icon(Icons.error, color: Colors.red)),
                          fit: BoxFit.contain,
                        );
                      } else {
                        return Column(
                          children: [
                            const Text(
                              'Type de fichier non pris en charge pour l\'affichage',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: () => _downloadFile(widget.document.fichierUrl),
                              icon: const Icon(Icons.download),
                              label: const Text('Télécharger le fichier'),
                            ),
                          ],
                        );
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAttributeRow(
                        'Type de document',
                        widget.document.typeDocument ?? widget.document.runtimeType.toString().split('.').last,
                      ),
                      const Divider(height: 20, thickness: 1),
                      BlocBuilder<EtudiantCubit, EtudiantState>(
                        builder: (context, state) {
                          if (state is EtudiantLoading) {
                            return _buildAttributeRow('Enfant', 'Chargement...');
                          } else if (state is EtudiantLoaded) {
                            return _buildAttributeRow(
                              'Enfant',
                              _getEtudiantName(widget.document.etudiantId, state.etudiants),
                            );
                          } else if (state is EtudiantFailure) {
                            return _buildAttributeRow('Enfant', 'Erreur');
                          }
                          return _buildAttributeRow('Enfant', 'Non spécifié');
                        },
                      ),
                      const Divider(height: 20, thickness: 1),
                      BlocBuilder<EtiquetteCubit, EtiquetteState>(
                        builder: (context, state) {
                          if (state is EtiquetteLoading) {
                            return _buildAttributeRow('Étiquette', 'Chargement...');
                          } else if (state is EtiquetteLoaded) {
                            return _buildAttributeRow(
                              'Étiquette',
                              _getEtiquetteInfo(widget.document.etiquetteId, state.etiquettes),
                            );
                          } else if (state is EtiquetteFailure) {
                            return _buildAttributeRow('Étiquette', 'Erreur');
                          }
                          return _buildAttributeRow('Étiquette', 'Aucune étiquette');
                        },
                      ),
                      const Divider(height: 20, thickness: 1),
                      _buildAttributeRow('Date d\'ajout', _formatDate(widget.document.dateAjout)),
                      const Divider(height: 20, thickness: 1),
                      if (widget.document is BulletinEntity) ...[
                        _buildAttributeRow('Classe', (widget.document as BulletinEntity).classe ?? 'Non spécifiée'),
                        _buildAttributeRow('Période', (widget.document as BulletinEntity).periode ?? 'Non spécifiée'),
                        _buildAttributeRow('Année scolaire', (widget.document as BulletinEntity).anneeScolaire ?? 'Non spécifiée'),
                      ],
                      if (widget.document is DiplomeEntity) ...[
                        _buildAttributeRow('Niveau d\'étude', (widget.document as DiplomeEntity).niveauEtude ?? 'Non spécifiée'),
                        _buildAttributeRow('Spécialité', (widget.document as DiplomeEntity).specialite ?? 'Non spécifiée'),
                        _buildAttributeRow('Établissement', (widget.document as DiplomeEntity).etablissement ?? 'Non spécifiée'),
                        _buildAttributeRow('Date d\'obtention', (widget.document as DiplomeEntity).dateObtention ?? 'Non spécifiée'),
                      ],
                      if (widget.document is CertificatEntity) ...[
                        _buildAttributeRow('Émetteur', (widget.document as CertificatEntity).emetteur ?? 'Non spécifié'),
                        _buildAttributeRow('Date de délivrance', (widget.document as CertificatEntity).dateDelivrance ?? 'Non spécifiée'),
                        _buildAttributeRow('Type de certificat', (widget.document as CertificatEntity).typeCertificat ?? 'Non spécifié'),
                      ],
                      if (widget.document is AutreEntity) ...[
                        _buildAttributeRow('Catégorie', (widget.document as AutreEntity).categorie ?? 'Non spécifiée'),
                        _buildAttributeRow('Description', (widget.document as AutreEntity).description ?? 'Non spécifiée'),
                        _buildAttributeRow('Date de création', (widget.document as AutreEntity).dateCreation ?? 'Non spécifiée'),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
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

  Widget _buildAttributeRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}