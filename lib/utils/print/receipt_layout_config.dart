import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

class ReceiptLayoutConfig {
  final int printerWidth; // 58 or 80
  final int maxCharsPerLine;
  final int leftColumnWidth;
  final int rightColumnWidth;
  final int imageMaxWidth;

  // Styles
  final PosStyles header;
  final PosStyles centerNormal;
  final PosStyles normal;
  final PosStyles bold;
  final PosStyles total;

  ReceiptLayoutConfig._({
    required this.printerWidth,
    required this.maxCharsPerLine,
    required this.leftColumnWidth,
    required this.rightColumnWidth,
    required this.imageMaxWidth,
    required this.header,
    required this.centerNormal,
    required this.normal,
    required this.bold,
    required this.total,
  });

  /// Factory berdasarkan printer width
  factory ReceiptLayoutConfig.fromPrinter(int width) {
    if (width == 80) {
      return ReceiptLayoutConfig._(
        printerWidth: 80,
        maxCharsPerLine: 48,
        leftColumnWidth: 32,
        rightColumnWidth: 16,
        imageMaxWidth: 200,
        header: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
        normal: const PosStyles(
          align: PosAlign.left,
          height: PosTextSize.size1,
          width: PosTextSize.size1,
        ),
        centerNormal: const PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size1,
          width: PosTextSize.size1,
        ),
        bold: const PosStyles(
          bold: true,
          height: PosTextSize.size1,
          width: PosTextSize.size1,
        ),
        total: const PosStyles(
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size1,
        ),
      );
    }

    // Default 58mm
    return ReceiptLayoutConfig._(
      printerWidth: 58,
      maxCharsPerLine: 32,
      leftColumnWidth: 20,
      rightColumnWidth: 12,
      imageMaxWidth: 160,
      header: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size1,
        width: PosTextSize.size1,
      ),
      normal: const PosStyles(
        align: PosAlign.left,
        height: PosTextSize.size1,
        width: PosTextSize.size1,
      ),
      centerNormal: const PosStyles(
        align: PosAlign.center,
        height: PosTextSize.size1,
        width: PosTextSize.size1,
      ),
      bold: const PosStyles(
        bold: true,
        height: PosTextSize.size1,
        width: PosTextSize.size1,
      ),
      total: const PosStyles(
        bold: true,
        height: PosTextSize.size1,
        width: PosTextSize.size1,
      ),
    );
  }

  String divider([String char = '-']) {
    return char * maxCharsPerLine;
  }
}
