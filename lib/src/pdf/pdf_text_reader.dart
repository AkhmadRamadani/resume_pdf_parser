import 'dart:typed_data';

import 'package:pdf_document/pdf_document.dart';
import 'package:pdf_graphics/pdf_graphics.dart';

import '../models/text_item.dart';

/// Abstraction over "give me the lines of words + bounding boxes out of a
/// PDF". Only this file talks to a concrete PDF library. If you'd rather
/// use another PDF text-extraction lib, write another class that implements
/// [PdfWordSource] and nothing else in the package needs to change.
abstract class PdfWordSource {
  List<Line> readLines(Uint8List pdfBytes);
}

/// Implementation backed by `pdf_graphics` and `pdf_document`, pure Dart
/// content-stream interpreter with positioning and layout geometry.
class PdfGraphicsWordSource implements PdfWordSource {
  const PdfGraphicsWordSource();

  @override
  List<Line> readLines(Uint8List pdfBytes) {
    final doc = PdfDocument.open(pdfBytes);
    final lines = <Line>[];

    for (var pageIndex = 0; pageIndex < doc.pageCount; pageIndex++) {
      final pageText = PdfTextExtractor.extract(doc, pageIndex);
      final rawText = pageText.text;
      if (rawText.trim().isEmpty) continue;

      final textLines = rawText.split(RegExp(r'\r?\n'));
      int charOffset = 0;

      for (final textLine in textLines) {
        final lineStartOffset = charOffset;
        charOffset += textLine.length + 1; // account for \n

        final trimmedLine = textLine.trim();
        if (trimmedLine.isEmpty) continue;

        final lineEndOffset = lineStartOffset + textLine.length;
        final lineRuns = pageText.runs.where((r) {
          final runEnd = r.startIndex + r.text.length;
          return r.startIndex < lineEndOffset && runEnd > lineStartOffset;
        }).toList();

        final words = trimmedLine.split(RegExp(r'\s+'));
        final items = <TextItem>[];
        int searchOffset = 0;

        for (var i = 0; i < words.length; i++) {
          final word = words[i];
          final wordIndexInLine = textLine.indexOf(word, searchOffset);
          if (wordIndexInLine != -1) {
            searchOffset = wordIndexInLine + word.length;
          }
          final globalWordStart =
              lineStartOffset + (wordIndexInLine != -1 ? wordIndexInLine : 0);

          PdfExtractedRun? matchingRun;
          for (final run in lineRuns) {
            final runEnd = run.startIndex + run.text.length;
            if (globalWordStart >= run.startIndex && globalWordStart < runEnd) {
              matchingRun = run;
              break;
            }
          }
          matchingRun ??= lineRuns.isNotEmpty ? lineRuns.first : null;

          final double x = matchingRun?.bounds.left ?? (i * 50.0);
          final double y = matchingRun?.bounds.top ?? 0.0;
          final double width = matchingRun != null
              ? (matchingRun.bounds.width /
                      (matchingRun.text.isEmpty
                          ? 1
                          : matchingRun.text.length)) *
                  word.length
              : (word.length * 7.0);
          final double height = matchingRun?.bounds.height ?? 12.0;

          final isBold =
              trimmedLine == trimmedLine.toUpperCase() && words.length <= 5;

          items.add(
            TextItem(
              text: word,
              x: x,
              y: y,
              width: width,
              height: height,
              bold: isBold,
              hasEOL: i == words.length - 1,
            ),
          );
        }

        if (items.isNotEmpty) {
          lines.add(items);
        }
      }
    }

    return lines;
  }
}
