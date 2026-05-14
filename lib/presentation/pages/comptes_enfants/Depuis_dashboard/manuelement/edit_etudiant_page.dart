import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gestion_archive/core/theme.dart';
import 'package:gestion_archive/data/remote_data_source/storage_provider_remote_data_source.dart';
import 'package:gestion_archive/domain/entities/etudiant_entity.dart';
import 'package:gestion_archive/presentation/cubit/etudiant/etudiant_cubit.dart';
import 'package:gestion_archive/presentation/pages/comptes_enfants/Depuis_dashboard/manuelement/liste_enfant_page.dart';
import 'package:gestion_archive/presentation/widgets/button_widget.dart';
import 'package:gestion_archive/presentation/widgets/custom_text_field.dart';
import 'package:gestion_archive/presentation/widgets/profile_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class EditEtudiantPage extends StatefulWidget {
  final String uid;
  final EtudiantEntity etudiant;

  const EditEtudiantPage({
    super.key,
    required this.etudiant,
    required this.uid,
  });

  @override
  State<EditEtudiantPage> createState() => _EditEtudiantPageState();
}

class _EditEtudiantPageState extends State<EditEtudiantPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  late TextEditingController _idController;
  late TextEditingController _emailController;
  late TextEditingController _lastNameController;
  late TextEditingController _firstNameController;
  late TextEditingController _usernameController;
  late TextEditingController _phoneController;
  late TextEditingController _birthDateController;

  bool _firstNameError = false;

  String? _firstNameErrorMessage;

  Uint8List? _webImageBytes;
  String? _photoUrl;
  File? _image;
  final picker = ImagePicker();

  String? _selectedCountryCode;
  final List<Map<String, String>> _countryCodes = [
    {'code': '+33', 'country': 'France'},
    {'code': '+216', 'country': 'Tunisie'},
    {'code': '+44', 'country': 'Royaume-Uni'},
    {'code': '+225', 'country': 'Côte d\'Ivoire'},
  ];

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController();
    _emailController = TextEditingController();
    _lastNameController = TextEditingController();
    _firstNameController = TextEditingController();
    _usernameController = TextEditingController();
    _phoneController = TextEditingController();
    _birthDateController = TextEditingController();
    _selectedCountryCode = _countryCodes[1]['code'];
  }

  @override
  void dispose() {
    _idController.dispose();
    _emailController.dispose();
    _lastNameController.dispose();
    _firstNameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  Future<void> getImage() async {
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) {
        return;
      }

      setState(() {
        if (kIsWeb) {
          // Web : lire les bytes de l'image
          pickedFile.readAsBytes().then((bytes) {
            setState(() {
              _webImageBytes = bytes;
              _image = null;
            });
            // Uploader l'image
            StorageProviderRemoteDataSource.uploadFile(
                  bytes: bytes,
                  fileName: pickedFile.name,
                )
                .then((value) {
                  setState(() {
                    _photoUrl = value;
                  });
                })
                .catchError((e) {});
          });
        } else {
          // Mobile : utiliser File
          _image = File(pickedFile.path);
          _webImageBytes = null;
          StorageProviderRemoteDataSource.uploadFile(
                file: _image,
                fileName: StorageProviderRemoteDataSource.getNameOnly(
                  pickedFile.path,
                ),
              )
              .then((value) {
                setState(() {
                  _photoUrl = value;
                });
              })
              .catchError((e) {});
        }
      });
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Erreur lors de la sélection ou de l'upload de l'image : $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _birthDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _submitEditEtudiant(EtudiantEntity etudiant) async {
    setState(() {
      _firstNameError = false;
      _firstNameErrorMessage = null;
    });

    String? phoneNumber;
    if (_phoneController.text.isNotEmpty) {
      phoneNumber = "$_selectedCountryCode ${_phoneController.text}";
    }

    String? finalPhotoUrl = _photoUrl;
    if (_image != null || _webImageBytes != null) {
      finalPhotoUrl = await StorageProviderRemoteDataSource.uploadFile(
        file: _image,
        bytes: _webImageBytes,
        fileName:
            _image != null
                ? StorageProviderRemoteDataSource.getNameOnly(_image!.path)
                : DateTime.now().millisecondsSinceEpoch.toString(),
      );
      setState(() {
        _photoUrl = finalPhotoUrl;
      });
    }

    final updatedEtudiant = widget.etudiant.copyWith(
      lastName:
          _lastNameController.text.isEmpty ? null : _lastNameController.text,
      firstName: _firstNameController.text,
      username:
          _usernameController.text.isEmpty ? null : _usernameController.text,
      email: _emailController.text.isEmpty ? null : _emailController.text,
      phone: phoneNumber,
      birthDate:
          _birthDateController.text.isEmpty ? null : _birthDateController.text,
      photo: _photoUrl,
    );
    

    await context.read<EtudiantCubit>().updateEtudiant(updatedEtudiant);
    Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ListeEnfantPage(uid: widget.uid),
              ),
            );
    
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EtudiantCubit, EtudiantState>(
      listener: (context, state) {
        /* if (state is EtudiantUpdated) {
          Fluttertoast.showToast(
            msg: "Enfant mis à jour avec succès !",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
            backgroundColor: Colors.green,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        } */
        if (state is EtudiantFailure) {
          Fluttertoast.showToast(
            msg: state.error ?? "Erreur lors de la mise à jour de l'enfant",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
            backgroundColor: Colors.red,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.blue,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: AppColors.backgroundColor),
          ),
          title: Text(
            "Modifier enfant",
            style: TextStyle(fontSize: 22, color: AppColors.backgroundColor),
          ),
          centerTitle: true,
          backgroundColor: AppColors.primaryColor,
          elevation: 0,
        ),
        body: Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          margin: const EdgeInsets.only(top: 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: FutureBuilder<EtudiantEntity?>(
            future: context.read<EtudiantCubit>().getEtudiantById(widget.etudiant.id!),
            builder: (context, snapshot) {
              if ( /* snapshot.hasError ||  */ snapshot.data == null) {
                return const Center(
                  child: Text(
                    "Erreur lors du chargement de l'enfant",
                    style: TextStyle(color: Colors.red),
                  ),
                );
              } else {
                final etudiant = snapshot.data!;
                _lastNameController.text = etudiant.lastName ?? '';
                _firstNameController.text = etudiant.firstName ?? '';
                _usernameController.text = etudiant.username ?? '';
                _emailController.text = etudiant.email ?? '';
                _birthDateController.text = etudiant.birthDate ?? '';
                _photoUrl = etudiant.photo;

                if (etudiant.phone != null && etudiant.phone!.isNotEmpty) {
                  final phoneParts = etudiant.phone!.split(' ');
                  if (phoneParts.length > 1) {
                    _selectedCountryCode = phoneParts[0];
                    _phoneController.text = phoneParts.sublist(1).join(' ');
                  } else {
                    _phoneController.text = etudiant.phone!;
                  }
                }

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Modifier vos informations',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Column(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        getImage();
                                      },
                                      child: Container(
                                        height: 62,
                                        width: 62,
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(50),
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(50),
                                          ),
                                          child: profileWidget(
                                            imageUrl: etudiant.photo,
                                            image: _image,
                                            webImageBytes: _webImageBytes,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 14),
                                    Text(
                                      'Remove profile photo',
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                label: "Nom de famille",
                                controller: _lastNameController,
                                icon: Icons.person,
                              ),
                              _buildTextField(
                                label: "Prénom",
                                controller: _firstNameController,
                                icon: Icons.person,
                              ),
                              _buildTextField(
                                label: "Nom d'utilisateur",
                                controller: _usernameController,
                                icon: Icons.account_circle,
                              ),
                              _buildTextField(
                                label: "Email",
                                controller: _emailController,
                                icon: Icons.email,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              _buildPhoneField(
                                label: "Téléphone",
                                controller: _phoneController,
                                icon: Icons.phone,
                                keyboardType: TextInputType.phone,
                              ),
                              _buildDateField(
                                label: "Date de naissance (YYYY-MM-DD)",
                                controller: _birthDateController,
                                icon: Icons.calendar_today,
                                onTap: () => _selectDate(context),
                              ),
                              const SizedBox(height: 16),
                              Center(
                                child: MyButton(
                                  text: "Mettre à jour",
                                  onPressed: () => _submitEditEtudiant(etudiant),
                                  widthValue: 200,
                                  heightValue: 45,
                                  customBackgroundColor: Colors.blue,
                                  textColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool hasError = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: label,
          controller: controller,
          keyboardType: keyboardType,
          prefixIcon: icon,
          hasError: hasError,
          validator: validator,
        ),
        if (hasError && validator != null && validator(controller.text) != null)
          Padding(
            padding: const EdgeInsets.only(top: 5.0),
            child: Text(
              validator(controller.text)!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildPhoneField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 120,
              child: DropdownButtonFormField<String>(
                value: _selectedCountryCode,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 15,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.blue),
                  ),
                ),
                items:
                    _countryCodes.map((country) {
                      return DropdownMenuItem<String>(
                        value: country['code'],
                        child: Text(country['code']!),
                      );
                    }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCountryCode = value;
                  });
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomTextField(
                label: label,
                controller: controller,
                keyboardType: keyboardType,
                prefixIcon: icon,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: label,
          controller: controller,
          keyboardType: TextInputType.datetime,
          prefixIcon: icon,
          suffixIcon: Icons.date_range,
          onChanged: (value) {},
          validator: (value) => null,
          onObscureTextChanged: null,
        ),
        GestureDetector(
          onTap: onTap,
          child: const SizedBox(height: 48, width: double.infinity),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
