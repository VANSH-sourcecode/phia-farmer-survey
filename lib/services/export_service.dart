import 'dart:io';
import 'package:excel/excel.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// Service for exporting survey data to Excel (.xlsx) and CSV formats.
///
/// Generated files are saved to the device's temporary directory and
/// can be shared via the system share sheet.
class ExportService {
  static const _tag = 'ExportService';

  /// Column headers used in both Excel and CSV exports.
  static const _headers = [
    'Survey ID',
    'Farmer Name',
    "Father's Name",
    'Gender',
    'Mobile Number',
    'Aadhaar Number',
    'Village',
    'Panchayat',
    'Block',
    'District',
    'State',
    'Land Area',
    'Land Unit',
    'Primary Crop',
    'Latitude',
    'Longitude',
    'Remarks',
    'Status',
    'Staff Name',
    'Staff Email',
    'Staff Role',
    'Created At',
    'Updated At',
    'Submitted At',
    'Photo URL',
  ];

  /// Exports surveys to an Excel (.xlsx) file.
  ///
  /// Returns the absolute path to the generated file.
  Future<String> exportToExcel(
    List<SurveyModel> surveys, {
    String? filename,
  }) async {
    try {
      final excel = Excel.createExcel();
      final sheetName = 'Surveys';

      // Remove the default sheet and create our own
      excel.delete('Sheet1');
      final sheet = excel[sheetName];

      // Style the header row
      final headerStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#2E7D32'),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        horizontalAlign: HorizontalAlign.Center,
      );

      // Add header row
      for (int i = 0; i < _headers.length; i++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
        );
        cell.value = TextCellValue(_headers[i]);
        cell.cellStyle = headerStyle;
      }

      // Add data rows
      for (int rowIdx = 0; rowIdx < surveys.length; rowIdx++) {
        final survey = surveys[rowIdx];
        final rowData = _surveyToRow(survey);

        for (int colIdx = 0; colIdx < rowData.length; colIdx++) {
          final cell = sheet.cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIdx,
              rowIndex: rowIdx + 1,
            ),
          );
          final value = rowData[colIdx];
          if (value is num) {
            cell.value = DoubleCellValue(value.toDouble());
          } else {
            cell.value = TextCellValue(value?.toString() ?? '');
          }
        }
      }

      // Set column widths for better readability
      for (int i = 0; i < _headers.length; i++) {
        sheet.setColumnWidth(i, 18.0);
      }

      // Save to file
      final bytes = excel.save();
      if (bytes == null) throw 'Failed to generate Excel file.';

      final dir = await getTemporaryDirectory();
      final fileName = filename ?? 'phia_surveys_${_timestamp()}.xlsx';
      final filePath = '${dir.path}/$fileName';

      await File(filePath).writeAsBytes(bytes);
      AppLogger.info(_tag, 'Excel export saved: $filePath (${surveys.length} rows)');

      return filePath;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Excel export failed', e, stack);
      throw 'Failed to export data to Excel. Please try again.';
    }
  }

  /// Exports surveys to a CSV file.
  ///
  /// Returns the absolute path to the generated file.
  Future<String> exportToCsv(
    List<SurveyModel> surveys, {
    String? filename,
  }) async {
    try {
      final rows = <List<dynamic>>[
        _headers,
        ...surveys.map(_surveyToRow),
      ];

      final csvData = const ListToCsvConverter().convert(rows);

      final dir = await getTemporaryDirectory();
      final fileName = filename ?? 'phia_surveys_${_timestamp()}.csv';
      final filePath = '${dir.path}/$fileName';

      await File(filePath).writeAsString(csvData);
      AppLogger.info(_tag, 'CSV export saved: $filePath (${surveys.length} rows)');

      return filePath;
    } catch (e, stack) {
      AppLogger.error(_tag, 'CSV export failed', e, stack);
      throw 'Failed to export data to CSV. Please try again.';
    }
  }

  /// Shares a file using the system share sheet.
  Future<void> shareFile(String filePath, String fileName) async {
    try {
      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'PHIA Foundation Survey Data - $fileName',
      );
      AppLogger.info(_tag, 'File shared: $fileName');
    } catch (e, stack) {
      AppLogger.error(_tag, 'File sharing failed', e, stack);
      throw 'Failed to share file. Please try again.';
    }
  }

  /// Converts a survey to a list of cell values for export.
  List<dynamic> _surveyToRow(SurveyModel survey) {
    return [
      survey.surveyId,
      survey.farmerName,
      survey.fatherName ?? '',
      survey.gender,
      survey.mobileNumber,
      survey.aadhaarNumber ?? '',
      survey.village,
      survey.panchayat,
      survey.block,
      survey.district,
      survey.state,
      survey.landArea,
      survey.landUnit,
      survey.primaryCrop,
      survey.latitude?.toString() ?? '',
      survey.longitude?.toString() ?? '',
      survey.remarks ?? '',
      survey.status,
      survey.createdByName,
      survey.createdByEmail,
      survey.createdByRole,
      AppFormatters.formatDateTime(survey.createdAt),
      AppFormatters.formatDateTime(survey.updatedAt),
      survey.submittedAt != null
          ? AppFormatters.formatDateTime(survey.submittedAt!)
          : '',
      survey.photoUrl ?? '',
    ];
  }

  /// Generates a timestamp string for file naming.
  String _timestamp() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}';
  }
}
