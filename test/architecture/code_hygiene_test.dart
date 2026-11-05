import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String stripLiterals(String line) {
  final StringBuffer out = StringBuffer();
  String? quote;
  for (int i = 0; i < line.length; i++) {
    final String c = line[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
        continue;
      }
      if (c == quote) {
        quote = null;
        out.write(c);
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
      out.write(c);
      continue;
    }
    if (c == '/' && i + 1 < line.length && line[i + 1] == '/') break;
    out.write(c);
  }
  return out.toString();
}

bool hasNullAssertion(String line) {
  final String a = line.replaceAll('is!', '   ');
  final String b = a.replaceAll('!=', '  ');
  return RegExp(r'[A-Za-z0-9_\)\]]!').hasMatch(b);
}

bool isCommentLine(String line) {
  final String t = line.trim();
  return t.startsWith('//') || t.startsWith('*') || t.startsWith('/*');
}

String normalized(File file) => file.path.replaceAll(r'\', '/');

List<File> libFiles() {
  final Directory lib = Directory('lib');
  expect(
    lib.existsSync(),
    isTrue,
    reason: 'run the tests from the project root',
  );
  return lib
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (File f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
      )
      .toList();
}

List<String> scan(
  List<File> files,
  bool Function(String stripped, String raw) matches,
) {
  final List<String> found = <String>[];
  for (final File file in files) {
    final List<String> lines = file.readAsLinesSync();
    for (int i = 0; i < lines.length; i++) {
      if (isCommentLine(lines[i])) continue;
      if (matches(stripLiterals(lines[i]), lines[i])) {
        found.add(normalized(file) + ':' + (i + 1).toString());
      }
    }
  }
  return found;
}

final RegExp _print = RegExp(r'(^|[^\w.])print\(');
final RegExp _debugPrint = RegExp(r'\bdebugPrint\(');
final RegExp _rawLogger = RegExp(r'\bLogger\(');
final RegExp _developerLog = RegExp(r'\bdeveloper\.log\(');
final RegExp _dynamicWord = RegExp(r'\bdynamic\b');

void main() {
  test('the scanner understands strings, comments and its patterns', () {
    expect(
      stripLiterals("final x = 'Hello!'; // print(x)").contains('!'),
      isFalse,
    );
    expect(
      stripLiterals('final y = "it\'s dynamic";').contains('dynamic'),
      isFalse,
    );
    expect(hasNullAssertion('value!.length'), isTrue);
    expect(hasNullAssertion('list[0]!'), isTrue);
    expect(hasNullAssertion('if (!ready && a != b)'), isFalse);
    expect(hasNullAssertion('if (x is! File)'), isFalse);
    expect(_print.hasMatch('  print(x);'), isTrue);
    expect(_print.hasMatch('blueprint(x)'), isFalse);
    expect(_rawLogger.hasMatch("AppLogger('x')"), isFalse);
    expect(_rawLogger.hasMatch("Logger('x')"), isTrue);
  });

  test('no print() or debugPrint() anywhere in lib', () {
    final List<String> offenders = scan(
      libFiles(),
      (String code, String raw) =>
          _print.hasMatch(code) || _debugPrint.hasMatch(code),
    );
    expect(offenders, isEmpty);
  });

  test('every logger goes through AppLogger: no raw Logger() or developer.log() outside app_logger.dart', () {
    final List<File> files = libFiles()
        .where(
          (File f) =>
              !normalized(f).endsWith('lib/core/logging/app_logger.dart'),
        )
        .toList();
    final List<String> offenders = scan(
      files,
      (String code, String raw) =>
          _rawLogger.hasMatch(code) || _developerLog.hasMatch(code),
    );
    expect(offenders, isEmpty);
  });

  test('no dynamic in domain code', () {
    final List<File> files = libFiles()
        .where((File f) => normalized(f).contains('lib/domain/'))
        .toList();
    expect(files, isNotEmpty);
    final List<String> offenders = scan(
      files,
      (String code, String raw) => _dynamicWord.hasMatch(code),
    );
    expect(offenders, isEmpty);
  });

  test('feature code never imports drift or queries the database directly', () {
    final List<File> files = libFiles()
        .where((File f) => normalized(f).contains('lib/features/'))
        .toList();
    expect(files, isNotEmpty);
    final List<String> offenders = scan(files, (String code, String raw) {
      return raw.contains("import 'package:drift/") ||
          code.contains('.select(') ||
          code.contains('.customSelect(') ||
          code.contains('.customStatement(');
    });
    expect(offenders, isEmpty);
  });

  test('no null-assertion operator (!) without a // safe: comment', () {
    final List<String> offenders = <String>[];
    for (final File file in libFiles()) {
      final List<String> lines = file.readAsLinesSync();
      for (int i = 0; i < lines.length; i++) {
        if (isCommentLine(lines[i])) continue;
        final String stripped = stripLiterals(lines[i]);
        if (!hasNullAssertion(stripped)) continue;
        bool hasSafe = false;
        for (int k = i - 5; k <= i + 5; k++) {
          if (k >= 0 && k < lines.length && lines[k].contains('// safe:')) {
            hasSafe = true;
            break;
          }
        }
        if (!hasSafe) {
          offenders.add(normalized(file) + ':' + (i + 1).toString());
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
