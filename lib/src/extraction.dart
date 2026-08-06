import 'keywords/keyword_config.dart';
import 'models/parsed_resume.dart';
import 'models/text_item.dart';
import 'scoring/feature_scoring.dart';

const _engine = FeatureScoringEngine();

ProfileInfo extractProfile(List<Line> profileLines, KeywordConfig config) {
  return ProfileInfo(
    name: _engine.extractBest(profileLines, config.rulesFor('name')),
    email: _engine.extractBest(profileLines, config.rulesFor('email')),
    phone: _engine.extractBest(profileLines, config.rulesFor('phone')),
    location: _engine.extractBest(profileLines, config.rulesFor('location')),
    url: _engine.extractBest(profileLines, config.rulesFor('url')),
  );
}

List<EducationEntry> extractEducation(
  List<Line> sectionLines,
  KeywordConfig config,
) {
  final subsections = _splitSubsections(sectionLines);
  return subsections.map((lines) {
    final school = _engine.extractBest(lines, config.rulesFor('school'));
    final degree = _engine.extractBest(lines, config.rulesFor('degree'));
    final date = _engine.extractBest(lines, config.rulesFor('date'));
    final gpa = _engine.extractBest(lines, config.rulesFor('gpa'));
    final used = {school, degree, date, gpa}..remove('');
    final descriptions = lines
        .map((l) => l.text)
        .where((t) => t.isNotEmpty && !used.contains(t))
        .toList();
    return EducationEntry(
      school: school,
      degree: degree,
      date: date,
      gpa: gpa,
      descriptions: descriptions,
    );
  }).toList();
}

List<WorkExperienceEntry> extractWorkExperience(
  List<Line> sectionLines,
  KeywordConfig config,
) {
  final subsections = _splitSubsections(sectionLines);
  return subsections.map((lines) {
    final jobTitle = _engine.extractBest(lines, config.rulesFor('jobTitle'));
    final company = _engine.extractBest(lines, config.rulesFor('company'));
    final date = _engine.extractBest(lines, config.rulesFor('date'));
    final used = {jobTitle, company, date}..remove('');
    final descriptions = lines
        .map((l) => l.text)
        .where((t) => t.isNotEmpty && !used.contains(t))
        .toList();
    return WorkExperienceEntry(
      jobTitle: jobTitle,
      company: company,
      date: date,
      descriptions: descriptions,
    );
  }).toList();
}

List<ProjectEntry> extractProjects(
  List<Line> sectionLines,
  KeywordConfig config,
) {
  final subsections = _splitSubsections(sectionLines);
  return subsections.map((lines) {
    final project = _engine.extractBest(lines, config.rulesFor('project'));
    final date = _engine.extractBest(lines, config.rulesFor('date'));
    final used = {project, date}..remove('');
    final descriptions = lines
        .map((l) => l.text)
        .where((t) => t.isNotEmpty && !used.contains(t))
        .toList();
    return ProjectEntry(
        project: project, date: date, descriptions: descriptions);
  }).toList();
}

/// Skills sections are usually comma/pipe/bullet separated rather than
/// one-skill-per-line, so this just flattens and splits on common
/// separators instead of running the scoring engine.
List<String> extractSkills(List<Line> sectionLines) {
  final skills = <String>[];
  final separator = RegExp(r'[,•|/]');
  for (final line in sectionLines) {
    for (final part in line.text.split(separator)) {
      final trimmed = part.trim();
      if (trimmed.isNotEmpty) skills.add(trimmed);
    }
  }
  return skills;
}

List<List<Line>> _splitSubsections(
  List<Line> lines, {
  double gapMultiplier = 1.4,
}) {
  final fake = ResumeSection(key: '_', rawTitle: '_', lines: lines);
  return fake.splitIntoSubsections(gapMultiplier: gapMultiplier);
}
