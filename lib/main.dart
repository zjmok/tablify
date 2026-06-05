import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'i18n.dart';

void main() {
  runApp(const TablifyApp());
}

/// 应用根组件，管理主题和语言状态，通过回调传递给子页面修改。
class TablifyApp extends StatefulWidget {
  const TablifyApp({super.key});

  @override
  State<TablifyApp> createState() => _TablifyAppState();
}

class _TablifyAppState extends State<TablifyApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale; // null = 跟随系统

  void _setThemeMode(ThemeMode mode) {
    setState(() { _themeMode = mode; });
  }

  void _setLocale(Locale? locale) {
    setState(() { _locale = locale; });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tablify',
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

/// 主页面：包含输入输出、模式切换、预览切换。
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

/// 两种工作模式：表格→Markdown / Markdown格式化
enum ConversionMode { toMarkdownTable, toFormattedTable }

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();
  String? _statusMessage;
  ConversionMode _mode = ConversionMode.toMarkdownTable;
  bool _showPreview = false; // Source/Preview 切换

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  /// 转换 TSV/CSV 文本 → Markdown 表格
  void _convertToMarkdown() {
    final String input = _inputController.text;
    final I18n i18n = I18n.of(context);
    if (input.trim().isEmpty) {
      setState(() {
        _statusMessage = i18n.msgInputEmpty;
        _outputController.text = '';
      });
      return;
    }

    // 防止用户粘贴已有的 Markdown 表格
    if (_looksLikeMarkdownTable(input)) {
      setState(() {
        _statusMessage = i18n.msgAlreadyMarkdownTable;
        _outputController.text = '';
      });
      return;
    }

    try {
      final String markdown = convertSheetTextToMarkdown(input);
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

  /// 启发式检测输入是否已经是 Markdown 表格（含 | 和 ---）
  bool _looksLikeMarkdownTable(String input) {
    for (final String line in input.split('\n')) {
      if (line.contains('|') && RegExp(r'-{3,}').hasMatch(line)) {
        return true;
      }
    }
    return false;
  }

  /// 格式化 Markdown 表格（规范分隔线、间距、对齐冒号，补齐首尾 |）
  void _formatMarkdownTable() {
    final String input = _inputController.text;
    final I18n i18n = I18n.of(context);
    if (input.trim().isEmpty) {
      setState(() {
        _statusMessage = i18n.msgMarkdownTableInputEmpty;
        _outputController.text = '';
      });
      return;
    }

    try {
      final String formatted = formatMarkdownTable(input);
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

  /// 复制输出内容到系统剪贴板
  Future<void> _copyOutput() async {
    final String output = _outputController.text;
    final I18n i18n = I18n.of(context);
    if (output.trim().isEmpty) {
      setState(() { _statusMessage = i18n.msgNoContent; });
      return;
    }

    await Clipboard.setData(ClipboardData(text: output));
    if (!mounted) return;
    setState(() { _statusMessage = i18n.msgCopied; });
  }

  /// 弹出主题选择对话框（跟随系统 / 浅色 / 深色）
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

  /// 弹出语言选择对话框（跟随系统 / 英文 / 简体中文 / 繁體中文）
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

  /// 根据当前主题模式返回对应图标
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
            // 模式切换 SegmentedButton
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<ConversionMode>(
                segments: <ButtonSegment<ConversionMode>>[
                  ButtonSegment(
                    value: ConversionMode.toMarkdownTable,
                    label: Text(i18n.modeSheetToMarkdownTable),
                  ),
                  ButtonSegment(
                    value: ConversionMode.toFormattedTable,
                    label: Text(i18n.modeFormatMarkdownTable),
                  ),
                ],
                selected: <ConversionMode>{_mode},
                onSelectionChanged: (Set<ConversionMode> selected) {
                  setState(() { _mode = selected.first; });
                },
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  selectedForegroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(_mode == ConversionMode.toMarkdownTable
                ? i18n.inputSheetLabel
                : i18n.inputMarkdownTableLabel),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _inputController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                  hintText: _mode == ConversionMode.toMarkdownTable
                      ? i18n.inputSheetHint
                      : i18n.inputMarkdownTableHint,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                SizedBox(
                  width: 110,
                  child: FilledButton(
                    onPressed: _mode == ConversionMode.toMarkdownTable ? _convertToMarkdown : _formatMarkdownTable,
                    child: Text(_mode == ConversionMode.toMarkdownTable ? i18n.btnConvert : i18n.btnFormat),
                  ),
                ),
                SizedBox(
                  width: 110,
                  child: OutlinedButton(
                    onPressed: _copyOutput,
                    child: Text(i18n.btnCopy),
                  ),
                ),
              ],
            ),
            if (_statusMessage != null) ...<Widget>[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
                ),
              ),
            ],
            const SizedBox(height: 12),
            // Source/Preview 切换栏
            Row(
              children: <Widget>[
                Text(_mode == ConversionMode.toMarkdownTable
                    ? i18n.outputSheetLabel
                    : i18n.outputMarkdownTableLabel),
                const Spacer(),
                SegmentedButton<bool>(
                  segments: <ButtonSegment<bool>>[
                    ButtonSegment(value: false, label: Text(i18n.sourceCode)),
                    ButtonSegment(value: true, label: Text(i18n.preview)),
                  ],
                  selected: <bool>{_showPreview},
                  onSelectionChanged: (Set<bool> selected) {
                    setState(() { _showPreview = selected.first; });
                  },
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    selectedForegroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 输出区域：预览模式用 Markdown widget，否则显示源码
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
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                        ),
                        hintText: _mode == ConversionMode.toMarkdownTable
                            ? i18n.outputSheetHint
                            : i18n.outputMarkdownTableHint,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 以下为纯 Dart 工具函数，不依赖 Flutter/平台 API，可独立复用。
// ============================================================

/// 将 TSV/CSV 文本解析为 Markdown 表格。
/// 支持中文表头重排（分类/参数/示例/说明/推荐指数）。
String convertSheetTextToMarkdown(String input) {
  // 统一换行符，避免不同平台解析差异
  final String normalized = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final List<String> rawLines = normalized.split('\n');
  // 跳过空行
  final List<String> lines =
      rawLines.where((String line) => line.trim().isNotEmpty).toList();

  if (lines.isEmpty) {
    throw const FormatException('Empty input');
  }

  // TSV 通常为 Tab 分隔，偶尔为 CSV
  List<List<String>> rows = <List<String>>[];
  for (final String line in lines) {
    final List<String> cols = _splitRow(line);
    rows.add(cols.map(_escapeMarkdownCell).toList());
  }

  if (rows.isEmpty) {
    throw const FormatException('No rows found');
  }

  // 补齐各行到最大列数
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

  // 兼容多套中文表头，按固定顺序重排：分类 | 参数 | 示例 | 说明 | 推荐指数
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

      // 推荐指数为可选项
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

  final int outputCols = header.length;
  final List<String> body = <String>[];
  for (int i = 1; i < rows.length; i++) {
    body.add(_formatRowAsMarkdown(rows[i]));
  }

  final String separator =
      '| ${List<String>.filled(outputCols, '---').join(' | ')} |';
  final StringBuffer buffer = StringBuffer()
    ..writeln(_formatRowAsMarkdown(header))
    ..writeln(separator);

  if (body.isEmpty) {
    buffer.writeln(_formatRowAsMarkdown(List<String>.filled(outputCols, '')));
  } else {
    for (final String row in body) {
      buffer.writeln(row);
    }
  }

  return buffer.toString().trimRight();
}

String _formatRowAsMarkdown(List<String> row) => '| ${row.join(' | ')} |';

/// 尝试多种分隔符解析一行：先 Tab、再 CSV、最后兜底单列
List<String> _splitRow(String line) {
  if (line.contains('\t')) {
    return line.split('\t').map((String s) => s.trim()).toList();
  }
  if (line.contains(',')) {
    return _parseCsvRow(line, ',');
  }
  return <String>[line.trim()];
}

/// 简易 CSV 状态机，仅在引号外拆分，支持双引号转义
List<String> _parseCsvRow(String line, String delimiter) {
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

/// 转义 Markdown 特殊字符 | 和 \
String _escapeMarkdownCell(String cell) {
  return cell.replaceAll('\\', r'\\').replaceAll('|', r'\|').trim();
}

/// 格式化 Markdown 文本：规范化表格的分隔线、间距、对齐冒号，补齐首尾 |
String formatMarkdownTable(String input) {
  final String normalized = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final List<String> lines = normalized.split('\n');

  final List<String> result = <String>[];
  int i = 0;
  while (i < lines.length) {
    // 连续含 | 的行视为一个表格块，整体格式化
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

/// 格式化单个表格块：解析行列、规范化分隔线和对齐方式
List<String> _formatTableBlock(List<String> lines) {
  final List<List<String>> allRows = lines.map(_parseMarkdownTableRow).toList();

  if (allRows.isEmpty) return lines.map((String l) => l.trimRight()).toList();

  // 补齐列数
  final int maxCols = allRows.fold<int>(0, (int m, List<String> r) => r.length > m ? r.length : m);
  for (final List<String> row in allRows) {
    while (row.length < maxCols) {
      row.add('');
    }
  }

  // 识别分隔行（如 |---|---| 或 :--:）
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

  // 提取每列对齐方式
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
      result.add(_buildMarkdownSeparatorRow(alignments));
    } else {
      result.add(_buildMarkdownTableRow(allRows[i]));
    }
  }

  return result;
}

/// 解析单行 Markdown 表格为单元格列表
List<String> _parseMarkdownTableRow(String line) {
  final String trimmed = line.trim();
  String inner = trimmed;
  if (inner.startsWith('|')) inner = inner.substring(1);
  if (inner.endsWith('|')) inner = inner.substring(0, inner.length - 1);

  return inner.split('|').map((String s) => s.trim()).toList();
}

/// 构建标准化的 Markdown 表格行
String _buildMarkdownTableRow(List<String> cells) {
  final List<String> formatted = cells.map((String c) => c.isEmpty ? ' ' : ' $c ').toList();
  return '|${formatted.join('|')}|';
}

/// 构建标准化分隔行
String _buildMarkdownSeparatorRow(List<String> alignments) {
  final List<String> formatted = alignments.map((String a) => ' $a ').toList();
  return '|${formatted.join('|')}|';
}
