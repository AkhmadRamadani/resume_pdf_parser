import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../scoring/feature_rule.dart';

/// Everything the parser needs to know that is language/locale-specific,
/// loaded from a plain JSON file (see `lib/src/keywords/en.json`).
///
/// To support a new language:
///  1. Copy `en.json` to e.g. `id.json`, translate `sectionKeywords` and
///     the `keywords`-type entries in `featureSets` (regex rules like
///     email/phone/gpa/date-year usually don't need to change).
///  2. Add it to `pubspec.yaml` under `flutter: assets:`.
///  3. Load it with `KeywordConfig.fromAsset('lib/src/keywords/id.json')`
///     and pass it to `ResumePdfParser.parse(bytes, config: config)`.
class KeywordConfig {
  final String locale;
  final Map<String, List<String>> sectionKeywords;
  final Map<String, List<FeatureRule>> featureSets;

  const KeywordConfig({
    required this.locale,
    required this.sectionKeywords,
    required this.featureSets,
  });

  factory KeywordConfig.fromJson(Map<String, dynamic> json) {
    final sectionKeywordsJson =
        json['sectionKeywords'] as Map<String, dynamic>? ?? {};
    final sectionKeywords = <String, List<String>>{
      for (final entry in sectionKeywordsJson.entries)
        entry.key: (entry.value as List).map((e) => e.toString()).toList(),
    };

    final featureSetsJson = json['featureSets'] as Map<String, dynamic>? ?? {};
    final featureSets = <String, List<FeatureRule>>{
      for (final entry in featureSetsJson.entries)
        entry.key: (entry.value as List)
            .map((r) => FeatureRule.fromJson(r as Map<String, dynamic>))
            .toList(),
    };

    return KeywordConfig(
      locale: json['locale'] as String? ?? 'en',
      sectionKeywords: sectionKeywords,
      featureSets: featureSets,
    );
  }

  static Future<KeywordConfig> fromAsset(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return KeywordConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<KeywordConfig> english() =>
      fromAsset('lib/src/keywords/en.json');

  static Future<KeywordConfig> indonesian() =>
      fromAsset('lib/src/keywords/id.json');

  List<FeatureRule> rulesFor(String attribute) =>
      featureSets[attribute] ?? const [];
}
