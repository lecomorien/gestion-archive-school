import 'dart:io';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

Widget profileWidget({
  String? imageUrl,
  File? image,
  Uint8List? webImageBytes,
}) {
  if (kIsWeb) {
    if (webImageBytes != null) {
      return Image.memory(
        webImageBytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
  } else {
    if (image != null) {
      return Image.file(
        image,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
  }

  if (imageUrl != null && imageUrl.isNotEmpty) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (context, url) => const Center(
        child: CircularProgressIndicator(),
      ),
      errorWidget: (context, url, error) => const Icon(
        Icons.person,
        size: 40,
        color: Colors.grey,
      ),
    );
  }

  return const Icon(
    Icons.person,
    size: 40,
    color: Colors.grey,
  );
}
  /* if (webImageBytes != null) {
    return Image.memory(
      webImageBytes,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
    );
  } else if (image != null) {
    return Image.file(
      image,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
    );
  } else if (imageUrl != null && imageUrl.isNotEmpty) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      progressIndicatorBuilder:
          (context, url, downloadProgress) => const CircularProgressIndicator(),
      errorWidget: (context, url, error) => const Icon(Icons.error),
    );
  } else {
    return Image.asset('assets/images/profile_default.png', fit: BoxFit.cover);
  }
} */
