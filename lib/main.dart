import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'i18n.dart';

void main() {
  runApp(const MdToolsApp());
}

class MdToolsApp extends StatefulWidget {
  const MdToolsApp({super.key});

  @override
  State<MdToolsApp> createState() => _MdToolsAppState();
}

class _MdToolsAppState extends State<MdToolsApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  void _setThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  void _setLocale(Locale? locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MD Tools',
      locale: _locale,
      localizationsDelegates: const [
        I18n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: I18n.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _themeMode,
      home: ConverterPage(
        themeMode: _themeMode,
        locale: _locale,
        onThemeModeChanged: _setThemeMode,
        onLocaleChanged: _setLocale,
      ),
    );
  }
}

class ConverterPage extends StatefulWidget {
  final ThemeMode themeMode;
  final Locale? locale;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<Locale?> onLocaleChanged;

  const ConverterPage({
    super.key,
    required this.themeMode,
    required this.locale,
    required this.onThemeModeChanged,
    required this.onLocaleChanged,
  });

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

enum ConversionMode { sheetToMarkdown, formatMarkdown }

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();
  String? _statusMessage;
  ConversionMode _mode = ConversionMode.sheetToMarkdown;
  bool _showPreview = false;

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _convert() {
    final String input = _inputController.text;
    final I18n i18n = I18n.of(context);
    if (input.trim().isEmpty) {
      setState(() {
        _statusMessage = i18n.msgInputEmpty;
        _outputController.text = '';
      });
      return;
    }

    if (_looksLikeMarkdownTable(input)) {
      setState(() {
        _statusMessage = i18n.msgAlreadyMd;
        _outputController.text = '';
      });
      return;
    }

    try {
      final String markdown = convertGoogleSheetTextToMarkdown(input);
      setState(() {
        _statusMessage = i18n.msgSuccess;
        _outputController.text = markdown;
      });
    } catch (_) {
      setState(() {
        _statusMessage = i18n.msgError;
        _outputController.text = '';
      });
    }
  }

  bool _looksLikeMarkdownTable(String input) {
    for (final String line in input.split('\n')) {
      if (line.contains('|') && RegExp(r'-{3,}').hasMatch(line)) {
        return true;
      }
    }
    return false;
  }

  void _format() {
    final String input = _inputController.text;
    final I18n i18n = I18n.of(context);
    if (input.trim().isEmpty) {
      setState(() {
        _statusMessage = i18n.msgMdInputEmpty;
        _outputController.text = '';
      });
      return;
    }

    try {
      final String formatted = formatMarkdown(input);
      setState(() {
        _statusMessage = i18n.msgFormatSuccess;
        _outputController.text = formatted;
      });
    } catch (_) {
      setState(() {
        _statusMessage = i18n.msgFormatError;
        _outputController.text = '';
      });
    }
  }

  Future<void> _copyOutput() async {
    final String output = _outputController.text;
    final I18n i18n = I18n.of(context);
    if (output.trim().isEmpty) {
      setState(() {
        _statusMessage = i18n.msgNoContent;
      });
      return;
    }

    await Clipboard.setData(ClipboardData(text: output));
    if (!mounted) {
      return;
    }
    setState(() {
      _statusMessage = i18n.msgCopied;
    });
  }

  void _showThemeDialog() {
    final I18n i18n = I18n.of(context);
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return SimpleDialog(
          title: Text(i18n.themeTitle),
          children: <Widget>[
            SimpleDialogOption(
              onPressed: () {
                widget.onThemeModeChanged(ThemeMode.system);
                Navigator.pop(dialogContext);
              },
              child: Text(i18n.themeSystem),
            ),
            SimpleDialogOption(
              onPressed: () {
                widget.onThemeModeChanged(ThemeMode.light);
                Navigator.pop(dialogContext);
              },
              child: Text(i18n.themeLight),
            ),
            SimpleDialogOption(
              onPressed: () {
                widget.onThemeModeChanged(ThemeMode.dark);
                Navigator.pop(dialogContext);
              },
              child: Text(i18n.themeDark),
            ),
          ],
        );
      },
    );
  }

  void _showLanguageDialog() {
    final I18n i18n = I18n.of(context);
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return SimpleDialog(
          title: Text(i18n.langTitle),
          children: <Widget>[
            SimpleDialogOption(
              onPressed: () {
                widget.onLocaleChanged(null);
                Navigator.pop(dialogContext);
              },
              child: Text(i18n.langFollowSystem),
            ),
            SimpleDialogOption(
              onPressed: () {
                widget.onLocaleChanged(const Locale('en'));
                Navigator.pop(dialogContext);
              },
              child: Text(i18n.langEn),
            ),
            SimpleDialogOption(
              onPressed: () {
                widget.onLocaleChanged(const Locale('zh'));
                Navigator.pop(dialogContext);
              },
              child: Text(i18n.langZh),
            ),
            SimpleDialogOption(
              onPressed: () {
                widget.onLocaleChanged(const Locale('zh', 'Hant'));
                Navigator.pop(dialogContext);
              },
              child: Text(i18n.langZhTw),
            ),
          ],
        );
      },
    );
  }

  IconData _getThemeIcon() {
    switch (widget.themeMode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.brightness_auto;
    }
  }

  @override
  Widget build(BuildContext context) {
    final I18n i18n = I18n.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(i18n.title),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: i18n.langTitle,
            onPressed: _showLanguageDialog,
          ),
          IconButton(
            icon: Icon(_getThemeIcon()),
            tooltip: i18n.themeTitle,
            onPressed: _showThemeDialog,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<ConversionMode>(
                segments: <ButtonSegment<ConversionMode>>[
                  ButtonSegment(
                    value: ConversionMode.sheetToMarkdown,
                    label: Text(i18n.modeSheetToMd),
                  ),
                  ButtonSegment(
                    value: ConversionMode.formatMarkdown,
                    label: Text(i18n.modeFormatMd),
                  ),
                ],
                selected: <ConversionMode>{_mode},
                onSelectionChanged: (Set<ConversionMode> selected) {
                  setState(() {
                    _mode = selected.first;
                  });
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(_mode == ConversionMode.sheetToMarkdown
                ? i18n.inputSheetLabel
                : i18n.inputMdLabel),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _inputController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: _mode == ConversionMode.sheetToMarkdown
                      ? i18n.inputSheetHint
                      : i18n.inputMdHint,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                FilledButton(
                  onPressed: _mode == ConversionMode.sheetToMarkdown ? _convert : _format,
                  child: Text(_mode == ConversionMode.sheetToMarkdown ? i18n.btnConvert : i18n.btnFormat),
                ),
                OutlinedButton(
                  onPressed: _copyOutput,
                  child: Text(i18n.btnCopy),
                ),
              ],
            ),
            if (_statusMessage != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _statusMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Text(_mode == ConversionMode.sheetToMarkdown
                    ? i18n.outputSheetLabel
                    : i18n.outputMdLabel),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() => _showPreview = false),
                  child: Text(
                    i18n.srcCode,
                    style: TextStyle(
                      fontWeight: _showPreview ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _showPreview = true),
                  child: Text(
                    i18n.preview,
                    style: TextStyle(
                      fontWeight: _showPreview ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _showPreview && _outputController.text.isNotEmpty
                  ? Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).colorScheme.outline),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Markdown(
                        data: _outputController.text,
                        selectable: true,
                        padding: const EdgeInsets.all(12),
                      ),
                    )
                  : TextField(
                      controller: _outputController,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: _mode == ConversionMode.sheetToMarkdown
                            ? i18n.outputSheetHint
                            : i18n.outputMdHint,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

String convertGoogleSheetTextToMarkdown(String input) {
  // 该转换函数是纯 Dart 文本处理逻辑，不依赖平台 API，可在 Windows/macOS/Linux 复用。
  // 先统一换行符，避免不同平台（Windows/macOS）带来的解析差异。
  final String normalized = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final List<String> rawLines = normalized.split('\n');
  final List<String> lines =
      rawLines.where((String line) => line.trim().isNotEmpty).toList();

  if (lines.isEmpty) {
    throw const FormatException('Empty input');
  }

  // Google Sheets 复制出来的文本通常是 Tab 分隔（TSV），但有时也可能是逗号分隔（CSV）。

  List<List<String>> rows = <List<String>>[];
  for (final String line in lines) {
    // 每一行先做分隔解析，再对单元格做 Markdown 转义。
    final List<String> cols = _splitRow(line);
    rows.add(cols.map(_escapeMarkdownCell).toList());
  }

  if (rows.isEmpty) {
    throw const FormatException('No rows found');
  }

  // 计算最大列数并补齐，方便后续列重排/截断。
  final int maxCols =
      rows.fold<int>(0, (int current, List<String> row) => row.length > current ? row.length : current);
  for (final List<String> row in rows) {
    if (row.length < maxCols) {
      row.addAll(List<String>.filled(maxCols - row.length, ''));
    }
  }

  List<String> header = rows.first;
  final Map<String, int> headerIndexByName = <String, int>{};
  for (int i = 0; i < header.length; i++) {
    final String name = header[i].trim();
    if (name.isEmpty) continue;
    headerIndexByName[name] = i;
  }

  // 兼容多套表头命名，并按固定顺序输出：
  // 分类 | 参数 | (完整示例/对应命令示例) | (功能说明/功能描述) | 推荐指数
  // 若无法识别为这类表头，则保持原始列顺序不改动。
  final List<List<String>> headerAliasesInOrder = <List<String>>[
    <String>['分类'],
    <String>['参数'],
    <String>['完整示例', '对应命令示例'],
    <String>['功能说明', '功能描述'],
    <String>['推荐指数'],
  ];

  final bool hasKnownHeader = headerAliasesInOrder
      .expand((List<String> aliases) => aliases)
      .any((String h) => headerIndexByName.containsKey(h));

  if (hasKnownHeader) {
    final List<int?> indices = <int?>[];
    final List<String> outputHeader = <String>[];

    for (final List<String> aliases in headerAliasesInOrder) {
      int? matchedIndex;
      String? matchedName;
      for (final String alias in aliases) {
        final int? idx = headerIndexByName[alias];
        if (idx != null) {
          matchedIndex = idx;
          matchedName = alias;
          break;
        }
      }

      // 推荐指数是可选列：输入没有就不输出。
      if (aliases.contains('推荐指数') && matchedIndex == null) {
        continue;
      }

      indices.add(matchedIndex);
      outputHeader.add(_escapeMarkdownCell(matchedName ?? aliases.first));
    }

    rows = <List<String>>[
      outputHeader,
      for (int rowIdx = 1; rowIdx < rows.length; rowIdx++)
        <String>[
          for (final int? idx in indices) (idx == null ? '' : (idx < rows[rowIdx].length ? rows[rowIdx][idx] : '')),
        ],
    ];
    header = rows.first;
  }

  // header 已经是最终输出顺序，后续按这个列数生成分隔线和正文。
  final int outputCols = header.length;
  final List<String> body = <String>[];
  for (int i = 1; i < rows.length; i++) {
    body.add(_rowToMarkdown(rows[i]));
  }

  final String separator =
      '| ${List<String>.filled(outputCols, '---').join(' | ')} |';
  final StringBuffer buffer = StringBuffer()
    ..writeln(_rowToMarkdown(header))
    ..writeln(separator);

  if (body.isEmpty) {
    buffer.writeln(_rowToMarkdown(List<String>.filled(outputCols, '')));
  } else {
    for (final String row in body) {
      buffer.writeln(row);
    }
  }

  return buffer.toString().trimRight();
}

String _rowToMarkdown(List<String> row) => '| ${row.join(' | ')} |';

List<String> _splitRow(String line) {
  // 1) Tab 分隔（最常见）
  if (line.contains('\t')) {
    return line.split('\t').map((String s) => s.trim()).toList();
  }
  // 2) CSV/逗号分隔（处理引号内的逗号）
  if (line.contains(',')) {
    return _parseCsvRow(line, ',');
  }
  // 3) 兜底：单列
  return <String>[line.trim()];
}

List<String> _parseCsvRow(String line, String delimiter) {
  // 简易 CSV 状态机：只在非引号区识别分隔符，避免拆坏命令示例等字段。
  // 支持双引号包裹字段，双引号内用 "" 表示一个 "
  // 例如：a,"b,c",d => ["a","b,c","d"]
  final List<String> cells = <String>[];
  final StringBuffer current = StringBuffer();
  bool inQuotes = false;

  for (int i = 0; i < line.length; i++) {
    final String ch = line[i];
    if (ch == '"') {
      final bool isEscapedQuote = inQuotes && i + 1 < line.length && line[i + 1] == '"';
      if (isEscapedQuote) {
        current.write('"');
        i++;
      } else {
        inQuotes = !inQuotes;
      }
      continue;
    }

    if (!inQuotes && ch == delimiter) {
      cells.add(current.toString().trim());
      current.clear();
      continue;
    }

    current.write(ch);
  }

  cells.add(current.toString().trim());
  return cells;
}

String _escapeMarkdownCell(String cell) {
  return cell.replaceAll('\\', r'\\').replaceAll('|', r'\|').trim();
}

String formatMarkdown(String input) {
  final String normalized = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final List<String> lines = normalized.split('\n');

  final List<String> result = <String>[];
  int i = 0;
  while (i < lines.length) {
    if (lines[i].contains('|')) {
      final List<String> tableLines = <String>[];
      while (i < lines.length && lines[i].contains('|')) {
        tableLines.add(lines[i]);
        i++;
      }
      result.addAll(_formatTableBlock(tableLines));
    } else {
      result.add(lines[i].trimRight());
      i++;
    }
  }

  return result.join('\n');
}

List<String> _formatTableBlock(List<String> lines) {
  final List<List<String>> allRows = lines.map(_parseMdTableRow).toList();

  if (allRows.isEmpty) return lines.map((String l) => l.trimRight()).toList();

  final int maxCols = allRows.fold<int>(0, (int m, List<String> r) => r.length > m ? r.length : m);
  for (final List<String> row in allRows) {
    while (row.length < maxCols) {
      row.add('');
    }
  }

  final RegExp sepPattern = RegExp(r'^:?-{2,}:?$');
  int sepIndex = -1;
  for (int i = 0; i < allRows.length; i++) {
    if (allRows[i].isNotEmpty && allRows[i].every((String cell) => sepPattern.hasMatch(cell.trim()))) {
      sepIndex = i;
      break;
    }
  }

  if (sepIndex == -1) {
    return lines.map((String l) => l.trimRight()).toList();
  }

  final List<String> alignments = allRows[sepIndex].map((String cell) {
    final String t = cell.trim();
    final bool left = t.startsWith(':');
    final bool right = t.endsWith(':');
    if (left && right) return ':---:';
    if (left) return ':---';
    if (right) return '---:';
    return '---';
  }).toList();

  final List<String> result = <String>[];
  for (int i = 0; i < allRows.length; i++) {
    if (i == sepIndex) {
      result.add(_buildMdSeparatorRow(alignments));
    } else {
      result.add(_buildMdTableRow(allRows[i]));
    }
  }

  return result;
}

List<String> _parseMdTableRow(String line) {
  final String trimmed = line.trim();
  String inner = trimmed;
  if (inner.startsWith('|')) inner = inner.substring(1);
  if (inner.endsWith('|')) inner = inner.substring(0, inner.length - 1);

  return inner.split('|').map((String s) => s.trim()).toList();
}

String _buildMdTableRow(List<String> cells) {
  final List<String> formatted = cells.map((String c) => c.isEmpty ? ' ' : ' $c ').toList();
  return '|${formatted.join('|')}|';
}

String _buildMdSeparatorRow(List<String> alignments) {
  final List<String> formatted = alignments.map((String a) => ' $a ').toList();
  return '|${formatted.join('|')}|';
}
