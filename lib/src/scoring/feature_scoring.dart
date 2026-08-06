import '../models/text_item.dart';
import 'feature_rule.dart';

class ScoredLine {
  final Line line;
  final double score;
  const ScoredLine(this.line, this.score);

  String get text => line.text;
}

/// Step 4 of the OpenResume algorithm: for a given resume attribute
/// (defined as a list of [FeatureRule]s), score every candidate line and
/// return the highest scorer, plus the full ranked list for debugging /
/// UI display (mirrors the "Feature Scores of Other Texts" column in the
/// original web app).
class FeatureScoringEngine {
  const FeatureScoringEngine();

  List<ScoredLine> scoreLines(List<Line> lines, List<FeatureRule> rules) {
    final scored = lines
        .where((l) => l.text.isNotEmpty)
        .map((l) => ScoredLine(l, _score(l, rules)))
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return scored;
  }

  /// Convenience: returns the winning line's text, or '' if nothing
  /// scored above [minScore] (default 0, i.e. no negative-only matches).
  String extractBest(
    List<Line> lines,
    List<FeatureRule> rules, {
    double minScore = 0,
  }) {
    final scored = scoreLines(lines, rules);
    if (scored.isEmpty || scored.first.score <= minScore) return '';
    return scored.first.text;
  }

  double _score(Line line, List<FeatureRule> rules) {
    final text = line.text;
    double total = 0;
    for (final rule in rules) {
      if (_matches(line, text, rule)) total += rule.score;
    }
    return total;
  }

  bool _matches(Line line, String text, FeatureRule rule) {
    switch (rule.type) {
      case 'regex':
        if (rule.pattern == null) return false;
        return RegExp(rule.pattern!).hasMatch(text);

      case 'keywords':
        final values = rule.values ?? const [];
        final haystack = rule.caseSensitive ? text : text.toLowerCase();
        for (final v in values) {
          final needle = rule.caseSensitive ? v : v.toLowerCase();
          if (haystack.contains(needle)) return true;
        }
        return false;

      case 'bold':
        return line.isBold;

      case 'uppercase':
        return line.isUppercase;

      case 'onlyItemInLine':
        return line.length == 1;

      case 'hasSymbol':
        return rule.symbol != null && text.contains(rule.symbol!);

      case 'hasDigit':
        return RegExp(r'\d').hasMatch(text);

      default:
        return false;
    }
  }
}
