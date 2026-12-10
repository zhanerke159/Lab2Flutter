import 'dart:io';

import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final file = path;
    return CircleAvatar(
      radius: 56,
      backgroundImage: file == null ? null : FileImage(File(file)),
      onBackgroundImageError: file == null ? null : (_, _) {},
      child: file == null ? const Icon(Icons.person, size: 56) : null,
    );
  }
}
