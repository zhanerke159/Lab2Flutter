import 'dart:developer';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'photo_gateway.dart';
import 'photo_outcome.dart';
import 'photo_result.dart';
import 'photo_source.dart';

class SystemPhotoGateway implements PhotoGateway {
  SystemPhotoGateway({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PhotoResult> pick(PhotoSource source) async {
    if (source == PhotoSource.camera) {
      // Разрешение спрашиваем в момент нажатия, а не при запуске.
      final status = await Permission.camera.request();
      if (status.isPermanentlyDenied) {
        return const PhotoResult(PhotoOutcome.permanentlyDenied);
      }
      if (!status.isGranted) {
        return const PhotoResult(PhotoOutcome.denied);
      }
    }
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null) return const PhotoResult(PhotoOutcome.cancelled);

    // Папка документов, не временная: файл переживёт перезапуск (R32).
    final dir = await getApplicationDocumentsDirectory();
    final target = File(
      '${dir.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await File(file.path).copy(target.path);
    return PhotoResult(PhotoOutcome.picked, target.path);
  }

  @override
  Future<void> discard(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException catch (error) {
      log('discard failed: $error', name: 'photo');
    }
  }

  @override
  Future<bool> openSettings() => openAppSettings();
}
