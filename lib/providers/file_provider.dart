import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:movie_finder/api/api_handler.dart';
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/screens/loading_v3.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class FileProvider with ChangeNotifier {
  File? file;
  final ImagePicker _picker = ImagePicker();

  /// Prevents overlapping picker / permission requests that crash with
  /// `already_active` / `A request for permissions is already running`.
  bool _busy = false;

  /// Gallery picks use the Android/iOS system photo picker and do not need
  /// READ_MEDIA_* / READ_EXTERNAL_STORAGE permissions.
  Future<File?> pickImage(int clickIndex, bool isGallery) async {
    if (_busy) return null;
    _busy = true;
    try {
      if (isGallery) {
        final XFile? photo = await _picker.pickImage(
          source: ImageSource.gallery,
          // Avoid EXIF/full-metadata paths that can reintroduce storage access.
          requestFullMetadata: false,
          imageQuality: 85,
          maxWidth: 1920,
        );
        if (photo == null) return null;
        file = File(photo.path);
        log(file!.path);
        return file;
      }

      final status = await Permission.camera.status;
      PermissionStatus resolved = status;
      if (!status.isGranted && !status.isLimited) {
        if (status.isPermanentlyDenied) {
          await openAppSettings();
          return null;
        }
        resolved = await Permission.camera.request();
      }

      if (resolved.isGranted || resolved.isLimited) {
        final XFile? photo = await _picker.pickImage(
          source: ImageSource.camera,
          requestFullMetadata: false,
          imageQuality: 85,
          maxWidth: 1920,
        );
        if (photo == null) return null;
        file = File(photo.path);
        log(file!.path);
        return file;
      }

      if (resolved.isPermanentlyDenied) {
        await openAppSettings();
      }
      return null;
    } on PlatformException catch (e, st) {
      log('pickImage PlatformException: $e', stackTrace: st);
      return null;
    } catch (e, st) {
      log('pickImage error: $e', stackTrace: st);
      return null;
    } finally {
      _busy = false;
    }
  }

  Future<List<String>?> pickVideo(BuildContext context) async {
    if (_busy) return null;
    _busy = true;
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );
      if (video == null) return null;

      final videoPath = video.path;
      selectedVidepPath = videoPath;
      log(videoPath);

      if (!context.mounted) return null;

      final APIHandler apiHandler = Provider.of(context, listen: false);
      apiHandler.isLoading = true;
      apiHandler.detailsModel3 = null;
      apiHandler.processVideo(videoPath, context, VideoInputType.file);

      if (!context.mounted) return null;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const LoadingScreenV3()),
      );
      return null;
    } on PlatformException catch (e, st) {
      log('pickVideo PlatformException: $e', stackTrace: st);
      return null;
    } catch (e, st) {
      log('pickVideo error: $e', stackTrace: st);
      return null;
    } finally {
      _busy = false;
    }
  }
}
