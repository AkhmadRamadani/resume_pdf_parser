/// A single scoring rule, loaded straight from JSON. Every resume
/// attribute (name, email, school, jobTitle, ...) is just a list of
/// these. Adding a new language/locale or tweaking accuracy is a JSON
/// edit, not a code change.
///
/// Supported `type` values:
///  - "regex"        : {"type":"regex","pattern":"...","score":4}
///  - "keywords"      : {"type":"keywords","values":["A","B"],"score":4,"caseSensitive":false}
///  - "bold"          : {"type":"bold","score":2}
///  - "uppercase"     : {"type":"uppercase","score":2}
///  - "onlyItemInLine": {"type":"onlyItemInLine","score":2}
///  - "hasSymbol"     : {"type":"hasSymbol","symbol":"@","score":-4}
///  - "hasDigit"      : {"type":"hasDigit","score":-4}
class FeatureRule {
  final String type;
  final double score;
  final String? pattern;
  final List<String>? values;
  final bool caseSensitive;
  final String? symbol;

  const FeatureRule({
    required this.type,
    required this.score,
    this.pattern,
    this.values,
    this.caseSensitive = false,
    this.symbol,
  });

  factory FeatureRule.fromJson(Map<String, dynamic> json) {
    return FeatureRule(
      type: json['type'] as String,
      score: (json['score'] as num).toDouble(),
      pattern: json['pattern'] as String?,
      values: (json['values'] as List?)?.map((e) => e.toString()).toList(),
      caseSensitive: json['caseSensitive'] as bool? ?? false,
      symbol: json['symbol'] as String?,
    );
  }
}
