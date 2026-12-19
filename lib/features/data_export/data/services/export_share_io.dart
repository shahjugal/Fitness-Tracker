import 'dart:io';

import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/data_export/domain/services/export_share_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class _IoExportShareService implements ExportShareService {
  @override
  ResultVoid shareCsvFile({
    required String fileName,
    required String csvContent,
    required String subject,
  }) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}$fileName');
      await file.writeAsString(csvContent, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          subject: subject,
          files: [
            XFile(file.path, mimeType: 'text/csv', name: fileName),
          ],
        ),
      );
      return const Result.success(null);
    } on Object catch (error) {
      return Result.failure(
        UnexpectedFailure(message: 'Failed to export CSV: $error'),
      );
    }
  }
}

ExportShareService createExportShareService() => _IoExportShareService();
