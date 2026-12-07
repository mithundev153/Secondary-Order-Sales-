import 'dart:io';

import 'package:secondary_sales/core/common/domain/entities/document_report.dart';
import 'package:path_provider/path_provider.dart';

/// Where a downloaded [DocumentReportEntity] is saved on the device.
abstract final class DocumentReportFiles {
  /// The path to save [report] at, in [folder] of the app's temporary directory, which is made if
  /// it is missing. A later download of the same report replaces the file.
  static Future<String> savePathFor(DocumentReportEntity report, {required String folder}) async {
    final dir = Directory('${(await getTemporaryDirectory()).path}/$folder');
    await dir.create(recursive: true);
    return '${dir.path}/${fileName(report.filename)}';
  }

  /// [filename] made safe to save: no path separators or characters a file system refuses, and a
  /// `.pdf` ending so the viewer recognises it. "WH/OUT/00358" in a delivery slip's name would
  /// otherwise read as folders.
  static String fileName(String filename) {
    final safe = filename.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_').trim();
    final named = safe.isEmpty ? 'report' : safe;
    return named.toLowerCase().endsWith('.pdf') ? named : '$named.pdf';
  }
}
