/// A single "word" extracted from the PDF, analogous to OpenResume's
/// TextItem. Coordinates follow the source PDF library's convention
/// (top-left origin, y increasing downward) -- see [PdfWordSource].
class TextItem {
  final String text;
  final double x;
  final double y;
  final double width;
  final double height;
  final bool bold;

  /// True if this item is the last item on its visual line (End Of Line).
  final bool hasEOL;

  const TextItem({
    required this.text,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.bold = false,
    this.hasEOL = false,
  });

  double get x2 => x + width;

  TextItem copyWith({
    String? text,
    double? x,
    double? y,
    double? width,
    double? height,
    bool? bold,
    bool? hasEOL,
  }) {
    return TextItem(
      text: text ?? this.text,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      bold: bold ?? this.bold,
      hasEOL: hasEOL ?? this.hasEOL,
    );
  }

  Map<String, dynamic> toJson() => {
        'text': text,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'bold': bold,
        'hasEOL': hasEOL,
      };
}

/// A visual line made up of one or more [TextItem]s, left-to-right.
typedef Line = List<TextItem>;

extension LineX on Line {
  /// The whole line's text, items joined by a single space.
  String get text => map((i) => i.text).join(' ').trim();

  bool get isBold => isNotEmpty && every((i) => i.bold);

  bool get isUppercase {
    final t = text;
    final letters = t.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (letters.isEmpty) return false;
    return letters == letters.toUpperCase();
  }

  /// Top y-coordinate of the line (min of its items' y).
  double get top =>
      isEmpty ? 0 : map((i) => i.y).reduce((a, b) => a < b ? a : b);

  /// Bottom y-coordinate of the line (max of y + height).
  double get bottom =>
      isEmpty ? 0 : map((i) => i.y + i.height).reduce((a, b) => a > b ? a : b);
}

/// A named group of lines, e.g. "profile", "education", "workExperience".
class ResumeSection {
  final String key;
  final String rawTitle;
  final List<Line> lines;

  const ResumeSection({
    required this.key,
    required this.rawTitle,
    required this.lines,
  });

  /// Splits this section's lines into subsections using OpenResume's
  /// heuristic: a new subsection starts when the vertical gap between two
  /// lines exceeds `typicalLineGap * gapMultiplier`, falling back to "next
  /// bolded line starts a new subsection" when gaps are too uniform to
  /// tell (e.g. a tightly-packed PDF export).
  List<List<Line>> splitIntoSubsections({double gapMultiplier = 1.4}) {
    if (lines.length <= 1) return lines.isEmpty ? [] : [lines];

    final gaps = <double>[];
    for (var i = 1; i < lines.length; i++) {
      gaps.add(lines[i].top - lines[i - 1].bottom);
    }
    final positiveGaps = gaps.where((g) => g > 0).toList();
    final typicalGap = positiveGaps.isEmpty
        ? 0
        : positiveGaps.reduce((a, b) => a + b) / positiveGaps.length;

    final subsections = <List<Line>>[];
    var current = <Line>[lines.first];
    for (var i = 1; i < lines.length; i++) {
      final gap = gaps[i - 1];
      final bigGap = typicalGap > 0 && gap > typicalGap * gapMultiplier;
      final boldFallback =
          typicalGap == 0 && lines[i].isBold && !lines[i - 1].isBold;
      if (bigGap || boldFallback) {
        subsections.add(current);
        current = <Line>[];
      }
      current.add(lines[i]);
    }
    subsections.add(current);
    return subsections;
  }
}
