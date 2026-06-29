import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BackupFileService {
  BackupFileService._();

  /// Saves the JSON backup file to the device or downloads it on Web.
  static Future<void> saveBackupFile(Map<String, dynamic> jsonData, String filename) async {
    final String jsonString = jsonEncode(jsonData);
    final Uint8List bytes = Uint8List.fromList(utf8.encode(jsonString));

    if (kIsWeb) {
      // On Web, use SharePlus to trigger download (or FilePicker saveFile if supported)
      final xFile = XFile.fromData(
        bytes,
        name: filename,
        mimeType: 'application/json',
      );
      await Share.shareXFiles([xFile]);
    } else {
      if (Platform.isAndroid || Platform.isIOS) {
        // Mobile: Share it or save it to temp and share
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$filename');
        await file.writeAsBytes(bytes);
        final xFile = XFile(file.path);
        await Share.shareXFiles([xFile]);
      } else {
        // Desktop: Try to save to Downloads directory
        final dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$filename');
        await file.writeAsBytes(bytes);
        // Note: For a real desktop app, we'd notify the user where it was saved.
        debugPrint('File saved to: ${file.path}');
      }
    }
  }

  /// Picks a JSON backup file and reads its content.
  static Future<Map<String, dynamic>?> pickAndReadBackupFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true, // load bytes directly for cross-platform support
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      String jsonString;
      
      if (file.bytes != null) {
        jsonString = utf8.decode(file.bytes!);
      } else if (file.path != null && !kIsWeb) {
        final f = File(file.path!);
        jsonString = await f.readAsString();
      } else {
        return null;
      }

      try {
        return jsonDecode(jsonString) as Map<String, dynamic>;
      } catch (e) {
        return null; // Invalid JSON
      }
    }
    return null;
  }
}
