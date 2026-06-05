import 'package:flutter_test/flutter_test.dart';
import 'package:tablify/main.dart';

void main() {
  test('convert tsv text to markdown table', () {
    const String input = 'Name\tDesc\tNote\nAlice\tA|B\t中文\nBob\t\tDone';

    final String output = convertSheetTextToMarkdown(input);

    expect(
      output,
      '| Name | Desc | Note |\n'
      '| --- | --- | --- |\n'
      '| Alice | A\\|B | 中文 |\n'
      '| Bob |  | Done |',
    );
  });

  group('formatMarkdown', () {
    test('normalize separator dashes (3+ to exactly 3)', () {
      const String input = '| a | b |\n|---|---|\n| 1 | 2 |';
      expect(formatMarkdownTable(input), '| a | b |\n| --- | --- |\n| 1 | 2 |');
    });

    test('normalize multiple separator dashes', () {
      const String input = '| a | b |\n|-------|---------|\n| 1 | 2 |';
      expect(formatMarkdownTable(input), '| a | b |\n| --- | --- |\n| 1 | 2 |');
    });

    test('normalize inconsistent cell spacing', () {
      const String input = '|a  |  b|\n|---|---|\n|1 | 2|';
      expect(formatMarkdownTable(input), '| a | b |\n| --- | --- |\n| 1 | 2 |');
    });

    test('preserve alignment colons', () {
      const String input = '| a | b | c |\n|:-----|:-----:|-----:|\n| 1 | 2 | 3 |';
      expect(formatMarkdownTable(input), '| a | b | c |\n| :--- | :---: | ---: |\n| 1 | 2 | 3 |');
    });

    test('add missing leading and trailing pipes', () {
      const String input = 'a | b\n--|--\n1 | 2';
      expect(formatMarkdownTable(input), '| a | b |\n| --- | --- |\n| 1 | 2 |');
    });

    test('add missing trailing pipe only', () {
      const String input = '| a | b\n|---|---\n| 1 | 2';
      expect(formatMarkdownTable(input), '| a | b |\n| --- | --- |\n| 1 | 2 |');
    });

    test('handle empty cells with single space', () {
      const String input = '| a | b | c |\n|---|---|---|\n| 1 || 3 |';
      expect(formatMarkdownTable(input), '| a | b | c |\n| --- | --- | --- |\n| 1 | | 3 |');
    });

    test('preserve non-table content unchanged', () {
      const String input = 'Hello world\n\nSome text.';
      expect(formatMarkdownTable(input), 'Hello world\n\nSome text.');
    });

    test('normalize dashes to 3 even with longer separator', () {
      const String input = '| col1 | col2 |\n|:----------|----------:|\n| left | right |';
      expect(formatMarkdownTable(input), '| col1 | col2 |\n| :--- | ---: |\n| left | right |');
    });
  });
}
