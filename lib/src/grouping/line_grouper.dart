import '../models/text_item.dart';

/// Step 2 of the OpenResume algorithm: text items often get broken up by
/// the PDF text layer (e.g. "(123) 456-7890" -> "(123) 456", "-", "7890").
/// This merges adjacent items on the same line back together when the gap
/// between them is smaller than the document's typical character width.
class LineGrouper {
  /// How many extra "character widths" of gap are still considered part
  /// of the same token. OpenResume uses ~1x; slightly loosened here to
  /// tolerate PDF-to-PDF variance in kerning.
  final double gapFactor;

  const LineGrouper({this.gapFactor = 1.0});

  List<Line> merge(List<Line> rawLines) {
    final avgCharWidth = _averageCharWidth(rawLines);

    return rawLines.map((line) {
      if (line.length <= 1) return line;

      final merged = <TextItem>[];
      var current = line.first;

      for (var i = 1; i < line.length; i++) {
        final next = line[i];
        final gap = next.x - current.x2;

        if (gap < avgCharWidth * gapFactor) {
          current = current.copyWith(
            text: '${current.text}${gap < 0 ? '' : ' '}${next.text}'.trim(),
            width: next.x2 - current.x,
            hasEOL: next.hasEOL,
          );
        } else {
          merged.add(current);
          current = next;
        }
      }
      merged.add(current);
      return merged;
    }).toList();
  }

  double _averageCharWidth(List<Line> lines) {
    double totalWidth = 0;
    int totalChars = 0;
    for (final line in lines) {
      for (final item in line) {
        // Exclude bold/EOL items to avoid skew, matching OpenResume.
        if (item.bold || item.hasEOL) continue;
        totalWidth += item.width;
        totalChars += item.text.length;
      }
    }
    if (totalChars == 0) return 1.0;
    return totalWidth / totalChars;
  }
}
