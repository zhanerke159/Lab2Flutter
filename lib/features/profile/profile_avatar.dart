import 'dart:io';

import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.path, this.radius = 56});

  final String? path;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final file = path;
    return CircleAvatar(
      radius: radius,
      backgroundImage: file == null ? null : FileImage(File(file)),
      onBackgroundImageError: file == null ? null : (_, _) {},
      child: file == null ? Icon(Icons.person, size: radius) : null,
    );
  }
}
