import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

abstract class FilePickerService {
  Future<File?> pickFile({List<String>? allowedExtensions});

  Future<List<File>> pickMultipleFiles({List<String>? allowedExtensions});

  Future<File?> pickPDF();
}

/// file_picker ≥ 12: API statis, `pickFile()` → `PlatformFile?` dan
/// `pickFiles()` → `List<PlatformFile>` (list kosong = dibatalkan).
/// Isi file dibaca via `readAsBytes()` lalu disalin ke direktori temp agar
/// pemanggil tetap menerima `dart:io` [File].
@LazySingleton(as: FilePickerService)
class FilePickerServiceImpl implements FilePickerService {
  FileType _typeFor(List<String>? ext) =>
      ext != null ? FileType.custom : FileType.any;

  @override
  Future<File?> pickFile({List<String>? allowedExtensions}) async {
    final picked = await FilePicker.pickFile(
      type: _typeFor(allowedExtensions),
      allowedExtensions: allowedExtensions,
    );
    if (picked == null) return null;
    return _toFile(picked);
  }

  @override
  Future<List<File>> pickMultipleFiles({List<String>? allowedExtensions}) async {
    final picked = await FilePicker.pickFiles(
      type: _typeFor(allowedExtensions),
      allowedExtensions: allowedExtensions,
    );
    return Future.wait(picked.map(_toFile));
  }

  @override
  Future<File?> pickPDF() => pickFile(allowedExtensions: ['pdf']);

  Future<File> _toFile(PlatformFile picked) async {
    final dir = await Directory.systemTemp.createTemp('picked_');
    final file = File('${dir.path}${Platform.pathSeparator}${picked.name}');
    return file.writeAsBytes(await picked.readAsBytes());
  }
}
