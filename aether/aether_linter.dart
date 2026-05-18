import 'dart:io';

Future<void> main() async {
  stdout.writeln('===================================================');
  stdout.writeln('Aether Architecture Linter (Diagnostic Mode)');
  stdout.writeln('===================================================');

  final File pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    stderr.writeln('CRITICAL ERROR: Not running in a Flutter project root.');
    stderr.writeln('HEALING: `cd` into your project directory before running this.');
    return;
  }

  final File reportFile = File('ARCHITECTURE_REPORT.md');
  final StringBuffer out = StringBuffer();
  out.writeln('# Aether Diagnostic Report\n');

  stdout.writeln('Running Diagnostic: Code Quality (flutter analyze)...');
  try {
    final ProcessResult analyze = await Process.run('flutter', <String>['analyze']);
    if (analyze.exitCode == 0) {
      stdout.writeln('Linter: PASS');
      out.writeln('### 1. Code Quality');
      out.writeln('PASS: Zero static analysis warnings.');
    } else {
      stderr.writeln('Linter: FAIL');
      stderr.write(analyze.stdout);
      stderr.write(analyze.stderr);
      out.writeln('### 1. Code Quality');
      out.writeln('FAIL: Static analysis found issues.');
      out.writeln(
        '\nHEALING ACTION: Look at the terminal output of `flutter analyze` and resolve the warnings. Did you specify types? Did you await all futures?',
      );
    }
  } on Object catch (error) {
    stderr.writeln(
      'CRITICAL ERROR: Could not run "flutter analyze". Is Flutter in your PATH? $error',
    );
    return;
  }

  stdout.writeln('Running Diagnostic: Concurrency Check (flutter test)...');
  final File testFile = File('test/raid_concurrency_test.dart');

  if (!testFile.existsSync()) {
    stderr.writeln('Tests: FAIL (raid_concurrency_test.dart is missing)');
    out.writeln('\n### 2. Concurrency Outcome');
    out.writeln('FAIL: Missing test file.');
    out.writeln(
      '\nHEALING ACTION: You must place the provided `raid_concurrency_test.dart` file in the `test/` directory.',
    );
  } else {
    try {
      final ProcessResult testResult = await Process.run('flutter', <String>[
        'test',
        'test/raid_concurrency_test.dart',
      ]);
      if (testResult.exitCode == 0) {
        stdout.writeln('Tests: PASS');
        out.writeln('\n### 2. Concurrency Outcome');
        out.writeln('PASS: Your architecture survived the Thundering Herd.');
      } else {
        stderr.writeln('Tests: FAIL');
        stderr.write(testResult.stdout);
        stderr.write(testResult.stderr);
        out.writeln('\n### 2. Concurrency Outcome');
        out.writeln('FAIL: The 50-request blast failed to yield exactly 15 slots.');
        out.writeln(
          '\nHEALING ACTION: Read your test failure logs. Did your `joinRaid()` method correctly handle the race condition?',
        );
      }
    } on Object catch (error) {
      stderr.writeln('CRITICAL ERROR: Could not execute "flutter test". $error');
    }
  }

  try {
    reportFile.writeAsStringSync(out.toString());
    stdout.writeln('\n===================================================');
    stdout.writeln('Report saved to ARCHITECTURE_REPORT.md');
    stdout.writeln('Read the report for healing actions to fix your architecture.');
    stdout.writeln('===================================================');
  } on FileSystemException catch (error) {
    stderr.writeln(
      'Could not write to ARCHITECTURE_REPORT.md. Check file permissions. $error',
    );
  }
}
