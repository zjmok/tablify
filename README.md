# md_tools

将从 Google 表格复制的文本（TSV/CSV）转换为 Markdown 表格，并支持 Markdown 格式化的工具（Flutter 桌面应用）。
当前已支持 `Windows`、`macOS`、`Linux` 三个平台工程。

## 功能特性

- 支持 Google 表格常见复制格式：`Tab` 分隔（TSV）和逗号分隔（CSV）
- 自动处理 CSV 引号场景（例如字段里含逗号）
- 自动转义 Markdown 特殊字符（如 `|` 和 `\`）
- 兼容多套中文表头并按固定顺序输出：
  - `分类`
  - `参数`
  - `完整示例` / `对应命令示例`
  - `功能说明` / `功能描述`
  - `推荐指数`（可选）
- **Markdown 格式化**：规范化表格分隔线、间距、对齐冒号，自动补全首尾 `|`

## 使用方式

1. 从 Google 表格复制目标区域
2. 粘贴到应用左侧输入框
3. 点击「转换」
4. 在右侧查看 Markdown，点击「复制结果」即可粘贴到文档中

## 本地运行

先拉取依赖：

```bash
fvm flutter pub get
```

按平台运行（在对应系统上执行）：

```bash
fvm flutter run -d windows
fvm flutter run -d macos
fvm flutter run -d linux
```

## 构建桌面应用

按平台构建（在对应系统上执行）：

```bash
fvm flutter build windows --debug
fvm flutter build macos --debug
fvm flutter build linux --debug
```

## 构建产物路径（示例）

`build/windows/x64/runner/Debug/md_tools.exe`

## 关键说明

- `macOS` 构建需在 macOS 主机执行（需要 Xcode）
- `Linux` 构建需在 Linux 主机执行（需要 GTK/clang/cmake 等依赖）
- 本项目核心转换逻辑在 `lib/main.dart` 中，为纯文本处理逻辑，跨平台行为一致
