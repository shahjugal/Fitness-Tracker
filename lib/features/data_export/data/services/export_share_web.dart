import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/data_export/domain/services/export_share_service.dart';

class _WebExportShareService implements ExportShareService {
  @override
  ResultVoid shareCsvFile({
    required String fileName,
    required String csvContent,
    required String subject,
  }) async =>
      const Result.failure(
        UnexpectedFailure(
          message: 'Use Copy / Preview CSV on Web until blob download is enabled.',
        ),
      );
}

ExportShareService createExportShareService() => _WebExportShareService();
