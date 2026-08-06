import 'dart:typed_data';

import 'extraction.dart' as extract;
import 'grouping/line_grouper.dart';
import 'grouping/section_grouper.dart';
import 'keywords/keyword_config.dart';
import 'models/parsed_resume.dart';
import 'models/text_item.dart';
import 'pdf/pdf_text_reader.dart';

/// Public entry point.
///
/// ```dart
/// final config = await KeywordConfig.english();
/// final resume = ResumePdfParser(config: config).parseBytes(pdfBytes);
/// print(jsonEncode(resume.toJson()));
/// ```
class ResumePdfParser {
  final KeywordConfig config;
  final PdfWordSource wordSource;
  final LineGrouper lineGrouper;

  ResumePdfParser({
    required this.config,
    this.wordSource = const PdfGraphicsWordSource(),
    this.lineGrouper = const LineGrouper(),
  });

  static Future<ResumePdfParser> english() async {
    return ResumePdfParser(config: await KeywordConfig.english());
  }

  static Future<ResumePdfParser> indonesian() async {
    return ResumePdfParser(config: await KeywordConfig.indonesian());
  }

  ParsedResume parseBytes(Uint8List pdfBytes) {
    // Step 1: read raw word-level text items, already grouped into
    // visual lines by the underlying PDF library.
    final rawLines = wordSource.readLines(pdfBytes);

    // Step 2: repair tokens that were split up by the PDF text layer.
    final lines = lineGrouper.merge(rawLines);

    // Step 3: group lines into named sections using bold+uppercase
    // titles, falling back to the JSON keyword list.
    final sections = SectionGrouper(config).group(lines);

    // Step 4: run the feature-scoring engine per section/subsection.
    final profile = extract.extractProfile(sections['profile'] ?? [], config);
    final educations =
        extract.extractEducation(sections['education'] ?? [], config);
    final workExperiences =
        extract.extractWorkExperience(sections['workExperience'] ?? [], config);
    final skills = extract.extractSkills(sections['skills'] ?? []);
    final projects =
        extract.extractProjects(sections['projects'] ?? [], config);

    final knownKeys = {
      'profile',
      'education',
      'workExperience',
      'skills',
      'projects',
    };
    final otherSections = <String, List<String>>{
      for (final entry in sections.entries)
        if (!knownKeys.contains(entry.key))
          entry.key: entry.value.map((l) => l.text).toList(),
    };

    return ParsedResume(
      profile: profile,
      educations: educations,
      workExperiences: workExperiences,
      skills: skills,
      projects: projects,
      otherSections: otherSections,
    );
  }
}
