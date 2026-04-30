// class EscPosFormatter {
//   final int totalWidth;
//   final int leftWidth;
//   final int rightWidth;

//   EscPosFormatter({
//     required this.totalWidth,
//     required this.leftWidth,
//     required this.rightWidth,
//   });

//   factory EscPosFormatter.forPrinter(int printerWidth) {
//     if (printerWidth == 80) {
//       return EscPosFormatter(totalWidth: 48, leftWidth: 30, rightWidth: 18);
//     }

//     // default 58mm
//     return EscPosFormatter(totalWidth: 32, leftWidth: 20, rightWidth: 12);
//   }

//   /// Header dua kolom
//   String header(String left, String right) {
//     return _fit(left, leftWidth).padRight(leftWidth) +
//         _fit(right, rightWidth).padLeft(rightWidth);
//   }

//   /// Baris qty x harga + subtotal
//   String row(String left, String right) {
//     return _fit(left, leftWidth).padRight(leftWidth) +
//         _fit(right, rightWidth).padLeft(rightWidth);
//   }

//   /// Divider
//   String divider([String char = '-']) {
//     return char * totalWidth;
//   }

//   /// Wrap text panjang
//   List<String> wrapText(String text) {
//     List<String> lines = [];
//     int start = 0;

//     while (start < text.length) {
//       final end =
//           (start + totalWidth > text.length) ? text.length : start + totalWidth;
//       lines.add(text.substring(start, end));
//       start = end;
//     }

//     return lines;
//   }

//   String _fit(String text, int width) {
//     return text.length > width ? text.substring(0, width) : text;
//   }
// }

import 'package:pos/utils/print/receipt_layout_config.dart';

class EscPosFormatter {
  final ReceiptLayoutConfig layout;

  EscPosFormatter(this.layout);

  String header(String left, String right) {
    return left.padRight(layout.leftColumnWidth) +
        right.padLeft(layout.rightColumnWidth);
  }

  String row(String left, String right) {
    final l =
        left.length > layout.leftColumnWidth
            ? left.substring(0, layout.leftColumnWidth)
            : left;

    final r =
        right.length > layout.rightColumnWidth
            ? right.substring(0, layout.rightColumnWidth)
            : right;

    return l.padRight(layout.leftColumnWidth) +
        r.padLeft(layout.rightColumnWidth);
  }

  List<String> wrap(String text) {
    final List<String> lines = [];
    int start = 0;

    while (start < text.length) {
      int end = start + layout.maxCharsPerLine;
      if (end > text.length) end = text.length;
      lines.add(text.substring(start, end));
      start = end;
    }

    return lines;
  }
}
