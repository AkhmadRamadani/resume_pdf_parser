import '../keywords/keyword_config.dart';
import '../models/text_item.dart';

/// Step 3 of the OpenResume algorithm: group lines under the closest
/// section title above them.
///
/// A line is treated as a section title if:
///  - it is the only text item on the line, AND
///  - it is bold, AND
///  - it is all uppercase
///
/// If nothing in the document satisfies all three (common with less
/// rigidly formatted resumes / exports where boldness didn't survive),
/// falls back to keyword matching against [KeywordConfig.sectionKeywords].
///
/// Any lines before the first detected title are bucketed under
/// "profile", matching OpenResume's behavior.
class SectionGrouper {
  final KeywordConfig config;
  const SectionGrouper(this.config);

  Map<String, List<Line>> group(List<Line> lines) {
    final sections = <String, List<Line>>{'profile': []};
    var currentKey = 'profile';

    for (final line in lines) {
      final detectedKey = _detectSectionKey(line);
      if (detectedKey != null) {
        currentKey = detectedKey;
        sections.putIfAbsent(currentKey, () => []);
        continue; // the title line itself isn't part of the section body
      }
      sections.putIfAbsent(currentKey, () => []).add(line);
    }

    return sections;
  }

  String? _detectSectionKey(Line line) {
    final isStrictTitle = line.length == 1 && line.isBold && line.isUppercase;

    final text = line.text.trim();
    final matchedByKeyword = _matchKeyword(text);

    if (isStrictTitle || matchedByKeyword != null) {
      return matchedByKeyword ?? _slugify(text);
    }
    return null;
  }

  String? _matchKeyword(String text) {
    final upper = text.toUpperCase();
    for (final entry in config.sectionKeywords.entries) {
      for (final keyword in entry.value) {
        if (upper == keyword.toUpperCase() ||
            upper.contains(keyword.toUpperCase())) {
          // Only treat as a title if the line is short (a title, not a
          // sentence that happens to mention the word "experience").
          if (text.split(' ').length <= 5) return entry.key;
        }
      }
    }
    return null;
  }

  String _slugify(String text) {
    final words = text
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'section';
    return words.first +
        words.skip(1).map((w) => w[0].toUpperCase() + w.substring(1)).join();
  }
}
