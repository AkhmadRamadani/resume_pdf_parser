# resume_pdf_parser

A fast, pure-Dart resume PDF parser built on the OpenResume algorithm. Reads resume PDFs and extracts structured data—profile details, education, work experience, skills, projects, and custom sections—into structured Dart objects and JSON.

Powered by [`pdf_graphics`](https://pub.dev/packages/pdf_graphics) and [`pdf_document`](https://pub.dev/packages/pdf_document) for pure-Dart text extraction with zero native dependencies (works on iOS, Android, Web, macOS, Windows, Linux, CLI, and servers).

---

## Features

- **Pure Dart & Multiplatform** — Runs anywhere Dart runs (Flutter mobile/desktop/web, server-side Dart, and CLI).
- **Structured Fields** — Automatically extracts:
  - **Profile**: Name, email, phone number, location, portfolio/URL.
  - **Education**: School, degree, dates, GPA, descriptions.
  - **Work Experience**: Job title, company, dates, bullet point descriptions.
  - **Skills**: List of extracted technical and professional skills.
  - **Projects**: Project title, date, descriptions.
  - **Other Sections**: Dynamically captures unrecognized sections (e.g., Certifications, Awards, Languages).
- **Extensible & Data-Driven** — Keyword rules and feature-scoring weights live in customizable JSON configuration files.

---

## Quick Start Guide

### 1. Add Dependency

Add `resume_pdf_parser` to your `pubspec.yaml`:

```yaml
dependencies:
  resume_pdf_parser:
    git:
      url: https://github.com/AkhmadRamadani/resume_pdf_parser.git
```

Then fetch the dependencies:

```bash
flutter pub get
```

---

### 2. Parse a Resume PDF

Here is a complete example showing how to load the English keyword rules, parse PDF bytes, access individual fields, and convert to JSON:

```dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:resume_pdf_parser/resume_pdf_parser.dart';

Future<void> main() async {
  // 1. Read PDF bytes (e.g., from file, file_picker, or network download)
  final Uint8List pdfBytes = await File('path/to/resume.pdf').readAsBytes();

  // 2. Load language keyword configuration (English built-in)
  final config = await KeywordConfig.english();

  // 3. Instantiate the parser
  final parser = ResumePdfParser(config: config);

  // 4. Parse the PDF bytes synchronously
  final ParsedResume resume = parser.parseBytes(pdfBytes);

  // --- Accessing Extracted Fields ---
  
  // Profile
  print('--- Profile ---');
  print('Name: ${resume.profile.name}');
  print('Email: ${resume.profile.email}');
  print('Phone: ${resume.profile.phone}');
  print('Location: ${resume.profile.location}');
  print('URL: ${resume.profile.url}');

  // Educations
  print('\n--- Education ---');
  for (final edu in resume.educations) {
    print('${edu.degree} at ${edu.school} (${edu.date}) [GPA: ${edu.gpa}]');
    for (final desc in edu.descriptions) {
      print('  • $desc');
    }
  }

  // Work Experience
  print('\n--- Work Experience ---');
  for (final exp in resume.workExperiences) {
    print('${exp.jobTitle} at ${exp.company} (${exp.date})');
    for (final desc in exp.descriptions) {
      print('  • $desc');
    }
  }

  // Skills
  print('\n--- Skills ---');
  print(resume.skills.join(', '));

  // Projects
  print('\n--- Projects ---');
  for (final proj in resume.projects) {
    print('${proj.project} (${proj.date})');
  }

  // Other Sections (Certifications, Awards, etc.)
  if (resume.otherSections.isNotEmpty) {
    print('\n--- Other Sections ---');
    resume.otherSections.forEach((sectionName, lines) {
      print('$sectionName:');
      for (final line in lines) {
        print('  $line');
      }
    });
  }

  // 5. Convert to JSON Map
  final Map<String, dynamic> jsonOutput = resume.toJson();
  print('\n--- Complete JSON ---');
  print(const JsonEncoder.withIndent('  ').convert(jsonOutput));
}
```

---

## Output Data Structure

`parseBytes` returns a `ParsedResume` object. Calling `resume.toJson()` produces the following JSON structure:

```json
{
  "profile": {
    "name": "Jane Doe",
    "email": "jane.doe@example.com",
    "phone": "(555) 123-4567",
    "location": "San Francisco, CA",
    "url": "https://linkedin.com/in/janedoe"
  },
  "educations": [
    {
      "school": "University of California, Berkeley",
      "degree": "Bachelor of Science in Computer Science",
      "date": "2018 - 2022",
      "gpa": "3.8",
      "descriptions": [
        "Dean's Honor List"
      ]
    }
  ],
  "workExperiences": [
    {
      "jobTitle": "Senior Software Engineer",
      "company": "Tech Corp",
      "date": "2022 - Present",
      "descriptions": [
        "Architected scalable Flutter applications used by over 1M users.",
        "Reduced app latency by 40% using optimized Dart code structures."
      ]
    }
  ],
  "skills": [
    "Flutter",
    "Dart",
    "REST APIs",
    "Git",
    "CI/CD"
  ],
  "projects": [
    {
      "project": "OpenSource Resume Parser",
      "date": "2024",
      "descriptions": [
        "Built a pure-Dart PDF text extraction and scoring engine."
      ]
    }
  ],
  "otherSections": {
    "certifications": [
      "AWS Certified Solutions Architect",
      "Google Associate Android Developer"
    ]
  }
}
```

---

## Customizing Keywords & Languages

Language keywords, section header aliases, and scoring heuristics live in JSON files (`lib/src/keywords/en.json`).

To load custom keyword rules from an asset or JSON string:

```dart
// From an asset bundle
final config = await KeywordConfig.fromAsset('assets/keywords/custom.json');

// Or directly from a JSON map
final config = KeywordConfig.fromJson(jsonMap);
```

### JSON Configuration Structure

A keyword JSON file consists of two main parts:

1. **`sectionKeywords`**: Maps section headers (e.g. `workExperience`, `education`, `skills`) to target keywords.
2. **`featureSets`**: Defines heuristic scoring rules (e.g., regex patterns, bold checks, uppercase checks) for attributes.

---

## Custom PDF Reader Backend

By default, `ResumePdfParser` uses `PdfGraphicsWordSource()` (`pdf_graphics`). You can swap out the PDF text reader backend by providing a custom implementation of `PdfWordSource`:

```dart
class MyCustomPdfWordSource implements PdfWordSource {
  @override
  List<Line> readLines(Uint8List pdfBytes) {
    // Custom PDF text & bounding box extraction logic
    return <Line>[];
  }
}

// Pass custom reader to parser
final parser = ResumePdfParser(
  config: config,
  wordSource: const MyCustomPdfWordSource(),
);
```

---

## License

Apache-2.0
