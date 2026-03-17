import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:xml/xml.dart';

import '../errors/app_exception.dart';
import '../errors/error_messages.dart';

/// Result class for document parsing
class DocumentParseResult {
  final String content;
  final String fileName;
  final String fileExtension;
  final int fileSizeBytes;

  DocumentParseResult({
    required this.content,
    required this.fileName,
    required this.fileExtension,
    required this.fileSizeBytes,
  });

  bool get isEmpty => content.trim().isEmpty;
}

/// Helper class for parsing documents
/// Supports: .docx, .xlsx, .txt, .pdf
class DocumentParser {
  /// Maximum file size in bytes (10MB)
  static const int maxFileSizeBytes = 10 * 1024 * 1024;

  /// Supported file extensions
  static const List<String> supportedExtensions = [
    '.docx',
    '.xlsx',
    '.txt',
    '.pdf',
  ];

  /// Validates file type
  /// Returns true if file extension is supported
  static bool isValidFileType(String filePath) {
    final extension = _getFileExtension(filePath);
    return supportedExtensions.contains(extension);
  }

  /// Validates file size
  /// Returns true if file size is within limit
  static bool isValidFileSize(int fileSizeBytes) {
    return fileSizeBytes <= maxFileSizeBytes;
  }

  /// Gets file extension from path (lowercase)
  static String _getFileExtension(String filePath) {
    final lastDot = filePath.lastIndexOf('.');
    if (lastDot == -1) return '';
    return filePath.substring(lastDot).toLowerCase();
  }

  /// Validates file before parsing
  /// Throws FileFormatException or FileSizeException if invalid
  static void validateFile(String filePath, int fileSizeBytes) {
    if (!isValidFileType(filePath)) {
      throw FileFormatException(ErrorMessages.unsupportedFileFormat);
    }
    if (!isValidFileSize(fileSizeBytes)) {
      throw FileSizeException(ErrorMessages.fileTooLarge);
    }
  }

  /// Parses document and extracts text content
  /// Throws appropriate exceptions on failure
  static Future<DocumentParseResult> parseDocument(File file) async {
    final filePath = file.path;
    final fileName = filePath.split(Platform.pathSeparator).last;
    final extension = _getFileExtension(filePath);

    // Validate file
    final fileSizeBytes = await file.length();
    validateFile(filePath, fileSizeBytes);

    // Parse based on extension
    String content;
    try {
      switch (extension) {
        case '.txt':
          content = await _parseTxt(file);
          break;
        case '.pdf':
          content = await _parsePdf(file);
          break;
        case '.docx':
          content = await _parseDocx(file);
          break;
        case '.xlsx':
          content = await _parseXlsx(file);
          break;
        default:
          throw FileFormatException(ErrorMessages.unsupportedFileFormat);
      }
    } catch (e) {
      if (e is FileFormatException || e is FileSizeException) {
        rethrow;
      }
      throw ParseException('${ErrorMessages.fileParseError} Chi tiết: $e');
    }

    if (content.trim().isEmpty) {
      throw ParseException(ErrorMessages.emptyFileContent);
    }

    return DocumentParseResult(
      content: content,
      fileName: fileName,
      fileExtension: extension,
      fileSizeBytes: fileSizeBytes,
    );
  }

  /// Parses document from bytes (for web/picker)
  static Future<DocumentParseResult> parseDocumentFromBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final extension = _getFileExtension(fileName);
    final fileSizeBytes = bytes.length;

    // Validate
    if (!supportedExtensions.contains(extension)) {
      throw FileFormatException(ErrorMessages.unsupportedFileFormat);
    }
    if (!isValidFileSize(fileSizeBytes)) {
      throw FileSizeException(ErrorMessages.fileTooLarge);
    }

    // Parse based on extension
    String content;
    try {
      switch (extension) {
        case '.txt':
          content = _parseTxtFromBytes(bytes);
          break;
        case '.pdf':
          content = _parsePdfFromBytes(bytes);
          break;
        case '.docx':
          content = _parseDocxFromBytes(bytes);
          break;
        case '.xlsx':
          content = _parseXlsxFromBytes(bytes);
          break;
        default:
          throw FileFormatException(ErrorMessages.unsupportedFileFormat);
      }
    } catch (e) {
      if (e is FileFormatException || e is FileSizeException) {
        rethrow;
      }
      if (e is ParseException) {
        rethrow;
      }
      throw ParseException('${ErrorMessages.fileParseError} Chi tiết: $e');
    }

    if (content.trim().isEmpty) {
      throw ParseException(ErrorMessages.emptyFileContent);
    }

    return DocumentParseResult(
      content: content,
      fileName: fileName,
      fileExtension: extension,
      fileSizeBytes: fileSizeBytes,
    );
  }

  // ============ TXT Parsing ============

  /// Parses TXT file
  static Future<String> _parseTxt(File file) async {
    return await file.readAsString();
  }

  /// Parses TXT from bytes
  static String _parseTxtFromBytes(Uint8List bytes) {
    return String.fromCharCodes(bytes);
  }

  // ============ PDF Parsing ============

  /// Parses PDF file using Syncfusion
  static Future<String> _parsePdf(File file) async {
    final bytes = await file.readAsBytes();
    return _parsePdfFromBytes(bytes);
  }

  /// Parses PDF from bytes using Syncfusion
  static String _parsePdfFromBytes(Uint8List bytes) {
    final PdfDocument document = PdfDocument(inputBytes: bytes);
    final StringBuffer textBuffer = StringBuffer();

    // Extract text from all pages
    for (int i = 0; i < document.pages.count; i++) {
      final PdfTextExtractor extractor = PdfTextExtractor(document);
      final String pageText = extractor.extractText(startPageIndex: i);
      textBuffer.writeln(pageText);
    }

    document.dispose();
    return textBuffer.toString();
  }

  // ============ DOCX Parsing ============

  /// Parses DOCX file (basic text extraction)
  static Future<String> _parseDocx(File file) async {
    final bytes = await file.readAsBytes();
    return _parseDocxFromBytes(bytes);
  }

  /// Parses DOCX from bytes
  /// DOCX is a ZIP archive containing XML files
  static String _parseDocxFromBytes(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final StringBuffer textBuffer = StringBuffer();

    // Find document.xml in the archive
    for (final file in archive) {
      if (file.name == 'word/document.xml') {
        final content = String.fromCharCodes(file.content as List<int>);
        final document = XmlDocument.parse(content);

        // Extract text from <w:t> elements
        final textElements = document.findAllElements('w:t');
        for (final element in textElements) {
          textBuffer.write(element.innerText);
        }

        // Add paragraph breaks
        final paragraphs = document.findAllElements('w:p');
        if (paragraphs.isNotEmpty) {
          // Re-extract with proper paragraph handling
          textBuffer.clear();
          for (final para in paragraphs) {
            final texts = para.findAllElements('w:t');
            for (final t in texts) {
              textBuffer.write(t.innerText);
            }
            textBuffer.writeln();
          }
        }
        break;
      }
    }

    return textBuffer.toString();
  }

  // ============ XLSX Parsing ============

  /// Parses XLSX file
  static Future<String> _parseXlsx(File file) async {
    final bytes = await file.readAsBytes();
    return _parseXlsxFromBytes(bytes);
  }

  /// Parses XLSX from bytes
  static String _parseXlsxFromBytes(Uint8List bytes) {
    try {
      final excel = Excel.decodeBytes(bytes);
      final StringBuffer textBuffer = StringBuffer();

      final tables = excel.tables;
      if (tables.isEmpty) {
        throw ParseException('File Excel không có sheet nào.');
      }

      // Iterate through all sheets
      for (final sheetName in tables.keys) {
        final sheet = tables[sheetName];
        if (sheet == null) continue;

        textBuffer.writeln('--- $sheetName ---');

        // Get rows safely
        final rows = sheet.rows;
        if (rows.isEmpty) continue;

        // Iterate through all rows
        for (final row in rows) {
          final rowTexts = <String>[];
          for (final cell in row) {
            // Safely extract cell value
            final cellValue = _extractCellValue(cell);
            if (cellValue.isNotEmpty) {
              rowTexts.add(cellValue);
            }
          }
          if (rowTexts.isNotEmpty) {
            textBuffer.writeln(rowTexts.join('\t'));
          }
        }
        textBuffer.writeln();
      }

      return textBuffer.toString();
    } catch (e) {
      if (e is ParseException) {
        rethrow;
      }
      throw ParseException('Không thể đọc file Excel. Lỗi: $e');
    }
  }

  /// Safely extract value from Excel cell
  static String _extractCellValue(Data? cell) {
    if (cell == null) return '';

    try {
      final value = cell.value;
      if (value == null) return '';

      // Handle different CellValue types safely
      if (value is TextCellValue) {
        // TextCellValue.value returns TextSpan
        final textSpan = value.value;
        return textSpan.text ?? '';
      } else if (value is IntCellValue) {
        return value.value.toString();
      } else if (value is DoubleCellValue) {
        return value.value.toString();
      } else if (value is BoolCellValue) {
        return value.value.toString();
      } else if (value is DateCellValue) {
        return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
      } else if (value is TimeCellValue) {
        return '${value.hour}:${value.minute.toString().padLeft(2, '0')}';
      } else if (value is DateTimeCellValue) {
        return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')} ${value.hour}:${value.minute.toString().padLeft(2, '0')}';
      } else if (value is FormulaCellValue) {
        return value.formula;
      }

      // Fallback: try toString()
      return value.toString();
    } catch (e) {
      // If any error occurs, return empty string
      return '';
    }
  }
}
