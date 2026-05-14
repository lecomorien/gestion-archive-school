import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class StorageProviderRemoteDataSource {
  static final FirebaseStorage _storage = FirebaseStorage.instance;


 static Future<String> uploadFile({
    File? file,
    Uint8List? bytes,
    required String fileName,
  }) async {
    if (kIsWeb && bytes == null) {
      throw Exception('Bytes are required for web platform');
    }
    if (!kIsWeb && file == null) {
      throw Exception('File is required for mobile platform');
    }

    final ref = _storage.ref().child(
        "Images/${DateTime.now().millisecondsSinceEpoch}$fileName");

    late UploadTask uploadTask;
    if (kIsWeb) {
      uploadTask = ref.putData(bytes!);
    } else {
      uploadTask = ref.putFile(file!);
    }

    final snapshot = await uploadTask.whenComplete(() {});
    final imageUrl = await snapshot.ref.getDownloadURL();
    return imageUrl;
  }

  static String getNameOnly(String path) {
    return path.split('/').last.split('%').last.split("?").first;
  }

  static String getFileNameOnly(String path) {
    return path.split('/').last.split("?").first;
  }


  static Future<String> uploadDocument({
    File? file,
    Uint8List? bytes,
    required String fileName,
    String? contentType,
  }) async {
    if (kIsWeb && bytes == null) {
      throw Exception('Bytes are required for web platform');
    }
    if (!kIsWeb && file == null) {
      throw Exception('File is required for mobile platform');
    }

    final ref = _storage.ref().child(
        "Documents/$fileName");

    late UploadTask uploadTask;
    if (kIsWeb) {
      uploadTask = ref.putData(
        bytes!,
        contentType != null ? SettableMetadata(contentType: contentType) : null,
      );
    } else {
      uploadTask = ref.putFile(
        file!,
        contentType != null ? SettableMetadata(contentType: contentType) : null,
      );
    }

    final snapshot = await uploadTask.whenComplete(() {});
    final fileUrl = await snapshot.ref.getDownloadURL();
    return fileUrl;
  }



  static Future<String> uploadFileFromUrl({
    required String fileUrl,
    required String fileName,
    String? contentType,
  }) async {
    try {
      // Tentative de téléchargement du fichier
      final response = await http.get(Uri.parse(fileUrl)).timeout(Duration(seconds: 10));
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final ref = _storage.ref().child("Documents/$fileName");
        final uploadTask = ref.putData(
          bytes,
          contentType != null ? SettableMetadata(contentType: contentType) : null,
        );
        final snapshot = await uploadTask.whenComplete(() {});
        return await snapshot.ref.getDownloadURL();
      } else {
        throw Exception('Erreur HTTP: ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur lors du téléversement depuis $fileUrl: $e');
      // Solution de secours : si l'URL locale échoue, tenter avec une IP générique ou signaler l'erreur
      if (e.toString().contains('Failed to fetch') || e.toString().contains('Timeout')) {
        print('URL inaccessible, vérifiez la configuration réseau ou l\'API.');
        throw Exception('Impossible d\'accéder au fichier à partir de l\'URL fournie: $e');
      }
      rethrow;
    }
  }

 

}
