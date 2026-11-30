import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lupus_app/features/medical_test/data/models/medical_test_model.dart';
import 'package:open_filex/open_filex.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

class FilePickResult {
  final List<MedicalTestFile> files;
  final String? errorMessage;

  const FilePickResult({
    this.files = const [],
    this.errorMessage,
  });
}

class MedicalFileService {
  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  final ImagePicker _imagePicker = ImagePicker();
  final Uuid _uuid = const Uuid();

  /// Pick one or more PDF / JPG / PNG files using FilePicker.
  Future<FilePickResult> pickFiles() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) {
        return const FilePickResult();
      }

      final List<MedicalTestFile> picked = [];
      int oversizedCount = 0;

      for (final platformFile in result.files) {
        final path = platformFile.path;
        if (path == null || path.isEmpty) continue;

        final file = File(path);
        final size = platformFile.size > 0
            ? platformFile.size
            : (await file.exists() ? await file.length() : 0);

        if (size > maxFileSizeBytes) {
          oversizedCount++;
          continue;
        }

        final ext = (platformFile.extension ?? _extractExtension(platformFile.name))
            .toLowerCase();

        picked.add(
          MedicalTestFile(
            id: _uuid.v4(),
            name: platformFile.name,
            path: path,
            extension: ext,
            sizeBytes: size,
            uploadedAt: DateTime.now(),
          ),
        );
      }

      final error = oversizedCount > 0
          ? 'تم تجاهل $oversizedCount ملف لتجاوز الحد الأقصى (5 ميجابايت)'
          : null;

      return FilePickResult(files: picked, errorMessage: error);
    } catch (e) {
      return FilePickResult(errorMessage: 'تعذر اختيار الملفات: $e');
    }
  }

  /// Pick image(s) from gallery or capture from camera with permission handling.
  Future<FilePickResult> pickImage({required ImageSource source}) async {
    try {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (status.isPermanentlyDenied) {
          return const FilePickResult(
            errorMessage: 'يرجى تفعيل صلاحية الكاميرا من إعدادات التطبيق',
          );
        }
        if (!status.isGranted) {
          return const FilePickResult(
            errorMessage: 'يجب السماح بالوصول إلى الكاميرا لالتقاط صورة',
          );
        }
      }

      if (source == ImageSource.gallery) {
        final images = await _imagePicker.pickMultiImage(imageQuality: 85);
        if (images.isEmpty) return const FilePickResult();
        return _convertXFiles(images);
      } else {
        final image = await _imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        if (image == null) return const FilePickResult();
        return _convertXFiles([image]);
      }
    } catch (e) {
      return FilePickResult(errorMessage: 'تعذر اختيار الصورة: $e');
    }
  }

  Future<FilePickResult> _convertXFiles(List<XFile> xFiles) async {
    final List<MedicalTestFile> picked = [];
    int oversizedCount = 0;

    for (final xFile in xFiles) {
      final size = await xFile.length();
      if (size > maxFileSizeBytes) {
        oversizedCount++;
        continue;
      }

      final ext = _extractExtension(xFile.name);
      picked.add(
        MedicalTestFile(
          id: _uuid.v4(),
          name: xFile.name,
          path: xFile.path,
          extension: ext.isEmpty ? 'jpg' : ext,
          sizeBytes: size,
          uploadedAt: DateTime.now(),
        ),
      );
    }

    final error = oversizedCount > 0
        ? 'تم تجاهل $oversizedCount صورة لتجاوز الحد الأقصى (5 ميجابايت)'
        : null;

    return FilePickResult(files: picked, errorMessage: error);
  }

  /// Open PDF or image file using the system default viewer.
  Future<String?> openFile(MedicalTestFile file) async {
    try {
      final f = File(file.path);
      if (!await f.exists()) {
        return 'الملف غير موجود على الجهاز';
      }
      final result = await OpenFilex.open(file.path);
      if (result.type != ResultType.done) {
        return result.message.isNotEmpty
            ? result.message
            : 'تعذر فتح الملف';
      }
      return null;
    } catch (e) {
      return 'حدث خطأ أثناء فتح الملف: $e';
    }
  }

  /// Save / download a copy of the file to a user-chosen location.
  Future<String?> downloadFile(MedicalTestFile file) async {
    try {
      final source = File(file.path);
      if (!await source.exists()) {
        return 'الملف الأصلي غير موجود على الجهاز';
      }

      final bytes = await source.readAsBytes();
      final savedPath = await FilePicker.saveFile(
        dialogTitle: 'حفظ ملف التحليل',
        fileName: file.name,
        bytes: bytes,
      );

      if (savedPath == null) {
        return null; // User cancelled
      }

      // On desktop platforms, saveFile returns the path without writing bytes.
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        await File(savedPath).writeAsBytes(bytes);
      }

      return 'تم حفظ الملف بنجاح';
    } catch (e) {
      return 'تعذر حفظ الملف: $e';
    }
  }

  String _extractExtension(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == fileName.length - 1) return '';
    return fileName.substring(dotIndex + 1).toLowerCase();
  }
}
