# md_tools

将 TSV（Tab 分隔）或 CSV（逗号分隔）格式文本转换为 Markdown 表格，并支持 Markdown 格式化的 Flutter 桌面工具。
已支持 `Windows`、`macOS`、`Linux` 三个平台。

## 功能特性

- **两种工作模式**：通过 SegmentedButton 切换「表格转 Markdown」/「格式化 Markdown」
- **表格转换**（TSV/CSV → Markdown 表格）
  - 支持 Tab 分隔（TSV）和逗号分隔（CSV）
  - CSV 引号场景处理（如字段内含逗号）
  - 自动转义 Markdown 特殊字符（`|`、`\`）
  - 兼容多套中文表头并按固定顺序重排：
    `分类 → 参数 → 完整示例/对应命令示例 → 功能说明/功能描述 → 推荐指数(可选)`
- **Markdown 格式化**：规范化表格分隔线（`---`）、单元格间距、对齐冒号（`:---` / `:---:` / `---:`），自动补全首尾 `|`
- **Markdown 预览**：Source/Preview 切换，使用 `flutter_markdown` 渲染
- **国际化 (l10n)**：支持 English / 简体中文 / 繁體中文，通过 `Localizations` delegate 实现
- **主题切换**：跟随系统 / 浅色 / 深色

## 使用方式

1. 选择工作模式（表格转 Markdown / 格式化 Markdown）
2. 粘贴输入内容到文本框
3. 点击「转换」或「格式化」
4. 在输出区查看源码或切换 Preview 预览渲染效果
5. 点击「复制结果」粘贴到文档中

## 本地运行

```bash
fvm flutter pub get
fvm flutter run -d windows
fvm flutter run -d macos
fvm flutter run -d linux
```

## 构建桌面应用

```bash
fvm flutter build windows --debug
fvm flutter build macos --debug
fvm flutter build linux --debug
```

## 构建产物路径

`build/windows/x64/runner/Debug/md_tools.exe`

## 项目结构

```
lib/
  main.dart       — 应用入口、UI 组件、核心转换/格式化函数
  i18n.dart       — 国际化字符串定义及 Localizations delegate
test/
  converter_test.dart  — convertGoogleSheetTextToMarkdown 和 formatMarkdown 单元测试
  widget_test.dart     — 基础 Widget 渲染测试
```

## 关键说明

- macOS 构建需在 macOS 主机执行（需要 Xcode）
- Linux 构建需在 Linux 主机执行（需要 GTK/clang/cmake）
- 核心文本处理逻辑在 `lib/main.dart` 中，为纯 Dart 函数，不依赖 Flutter/平台 API，跨平台行为一致
- 国际化方案采用手写 `I18n` 类 + `Localizations` delegate，无需 ARB 代码生成工具
