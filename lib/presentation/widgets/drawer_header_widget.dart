import 'package:flutter/material.dart';

class DrawerHeaderWidget extends StatelessWidget {
  final String displayName;
  final String displayEmail;
  final String? photoUrl;

  const DrawerHeaderWidget({
    super.key,
    required this.displayName,
    required this.displayEmail,
    this.photoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF9EE4FF),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Row(
        
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child:
                photoUrl != null
                    ? CircleAvatar(
                      radius: 30,
                      backgroundImage: NetworkImage(photoUrl!),
                    )
                    : CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.grey.shade200,
                      child: Icon(Icons.person, size: 40, color: Colors.black),
                    ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 5),
              Text(
                displayEmail,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
