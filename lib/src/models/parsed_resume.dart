class ProfileInfo {
  final String name;
  final String email;
  final String phone;
  final String location;
  final String url;

  const ProfileInfo({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.url = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'location': location,
        'url': url,
      };
}

class EducationEntry {
  final String school;
  final String degree;
  final String date;
  final String gpa;
  final List<String> descriptions;

  const EducationEntry({
    this.school = '',
    this.degree = '',
    this.date = '',
    this.gpa = '',
    this.descriptions = const [],
  });

  Map<String, dynamic> toJson() => {
        'school': school,
        'degree': degree,
        'date': date,
        'gpa': gpa,
        'descriptions': descriptions,
      };
}

class WorkExperienceEntry {
  final String company;
  final String jobTitle;
  final String date;
  final List<String> descriptions;

  const WorkExperienceEntry({
    this.company = '',
    this.jobTitle = '',
    this.date = '',
    this.descriptions = const [],
  });

  Map<String, dynamic> toJson() => {
        'company': company,
        'jobTitle': jobTitle,
        'date': date,
        'descriptions': descriptions,
      };
}

class ProjectEntry {
  final String project;
  final String date;
  final List<String> descriptions;

  const ProjectEntry({
    this.project = '',
    this.date = '',
    this.descriptions = const [],
  });

  Map<String, dynamic> toJson() => {
        'project': project,
        'date': date,
        'descriptions': descriptions,
      };
}

class ParsedResume {
  final ProfileInfo profile;
  final List<EducationEntry> educations;
  final List<WorkExperienceEntry> workExperiences;
  final List<String> skills;
  final List<ProjectEntry> projects;
  final Map<String, List<String>> otherSections;

  const ParsedResume({
    required this.profile,
    this.educations = const [],
    this.workExperiences = const [],
    this.skills = const [],
    this.projects = const [],
    this.otherSections = const {},
  });

  Map<String, dynamic> toJson() => {
        'profile': profile.toJson(),
        'educations': educations.map((e) => e.toJson()).toList(),
        'workExperiences': workExperiences.map((e) => e.toJson()).toList(),
        'skills': skills,
        'projects': projects.map((e) => e.toJson()).toList(),
        'otherSections': otherSections,
      };
}
