import 'package:flutter_test/flutter_test.dart';
import 'package:gsheets2md/main.dart';

void main() {
  test('convert tsv text to markdown table', () {
    const String input = 'Name\tDesc\tNote\nAlice\tA|B\t中文\nBob\t\tDone';

    final String output = convertGoogleSheetTextToMarkdown(input);

    expect(
      output,
      '| Name | Desc | Note |\n'
      '| --- | --- | --- |\n'
      '| Alice | A\\|B | 中文 |\n'
      '| Bob |  | Done |',
    );
  });
}
