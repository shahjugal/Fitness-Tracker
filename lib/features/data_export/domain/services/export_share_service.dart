import 'package:fitness_tracker/core/utils/typedefs.dart';

abstract interface class ExportShareService {
  /// Writes [csvContent] to a temporary CSV file named [fileName] and invokes
  /// the platform share/save sheet.
  ResultVoid shareCsvFile({
    required String fileName,
    required String csvContent,
    required String subject,
  });
}
