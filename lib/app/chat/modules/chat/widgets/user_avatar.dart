import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.size = 40,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: size / 2,
        backgroundImage:
        imageUrl != null && imageUrl!.isNotEmpty ? NetworkImage(imageUrl!) : null,
        child: imageUrl == null || imageUrl!.isEmpty
            ? Icon(
          Icons.person,
          size: size * 0.6,
          color: Colors.white,
        )
            : null,
        backgroundColor: Colors.grey.shade400,
      ),
    );
  }
}
