import 'dart:convert';
import 'dart:io';

import 'package:resume_pdf_parser/resume_pdf_parser.dart';

/// Minimal CLI-style example: parse a PDF from disk and print the JSON.
/// (In a real Flutter app, get bytes from file_picker / image_picker /
/// a network download instead of dart:io.)
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run example/lib/main.dart <resume.pdf>');
    exit(1);
  }

  final bytes = await File(args.first).readAsBytes();

  final config = await KeywordConfig.english();
  final parser = ResumePdfParser(config: config);
  final resume = parser.parseBytes(bytes);

  const encoder = JsonEncoder.withIndent('  ');
  print(encoder.convert(resume.toJson()));
}
