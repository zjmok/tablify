# Tool Scripts

构建与发布脚本，通过 `dart run` 在项目根目录执行。

## 脚本一览

| 脚本 | 用途 |
|------|------|
| `build.dart` | 本地开发构建（analyze / test / build） |
| `release_zip.dart` | Release 压缩包发布 |
| `release_installer.dart` | Release 安装包发布 |
| `md_tools.iss` | Inno Setup 模板（Windows 安装包配置） |

## 通用选项

所有脚本支持以下 flutter 命令指定方式（优先级从高到低）：

1. `--flutter=fvm` / `--flutter=fvmx` / `--flutter=flutter` 参数
2. `FLUTTER_CMD` 环境变量
3. 自动检测 `fvm` / `fvmx` / `flutter` (PATH)

## 使用说明

### build.dart — 本地构建

```bash
# 默认：analyze + test + build --debug
dart run tool/build.dart

# 指定子命令
dart run tool/build.dart analyze
dart run tool/build.dart test
dart run tool/build.dart build [--release]

# 组合使用
dart run tool/build.dart analyze test build

# 指定 flutter 命令
dart run tool/build.dart --flutter=fvmx analyze test build --release
```

### release_zip.dart — 压缩包发布

构建 `--release` 并打包为 zip/tar.gz，输出到 `release/`。

```bash
# 当前平台
dart run tool/release_zip.dart

# 全部三平台（用于 CI）
dart run tool/release_zip.dart --all
```

产出：

| 平台 | 文件 |
|------|------|
| Windows | `release/md_tools-windows-x64.zip` |
| macOS | `release/md_tools-macos-x64.tar.gz` |
| Linux | `release/md_tools-linux-x64.tar.gz` |

### release_installer.dart — 安装包发布

构建 `--release` 并制作安装包。

```bash
dart run tool/release_installer.dart
```

| 平台 | 产出 | 依赖 |
|------|------|------|
| Windows | `release/md_tools-windows-x64-setup.exe` | [Inno Setup](https://jrsoftware.org/isdl.php) `iscc.exe` |
| macOS | `release/md_tools-macos-x64.dmg` | `hdiutil`（系统内置） |
| Linux | 不提供安装包 | — |

#### Inno Setup （Windows 安装包）

**安装**：从 [jrsoftware.org](https://jrsoftware.org/isdl.php) 下载并安装，主程序为 `ISCC.exe`（命令行编译器）。

**脚本配置**（`tool/md_tools.iss`）概要：

| 配置项 | 说明 |
|--------|------|
| `OutputDir` | 输出目录，指向 `release/` |
| `OutputBaseFilename` | 安装包文件名 |
| `SourceDir` | Flutter build 产物路径，由 `release_installer.dart` 传入绝对路径 |
| `SetupIconFile` | 安装包图标，指向项目中的 `app_icon.ico` |
| `Compression=lzma` | LZMA 压缩，减小安装包体积 |
| `PrivilegesRequired` | 已移除（默认 `none`），如需管理员权限可手动加回 `PrivilegesRequired=admin` |
| `[Files]` | 递归包含 `SourceDir` 下所有文件 |
| `[Icons]` | 开始菜单和桌面快捷方式 |
| `[Run]` | 安装完成后可选启动程序 |

脚本通过 `release_installer.dart` 调用：
```
iscc /dAppVersion=1.0.0 /dMySourcePath=<绝对路径> /dProjectRoot=<项目根目录> tool\md_tools.iss
```

> 若 Inno Setup 安装在非默认路径，脚本会自动搜索常见位置。也可将 `ISCC.exe` 所在目录加入系统 PATH。或加到 `releasee_installer.dart` 脚本的 `_findIscc`。

## GitHub Actions

- **CI** (`.github/workflows/ci.yml`): push/PR 触发的三平台 analyze + test + build
- **Release** (`.github/workflows/release.yml`): 打 `v*` tag 自动构建三平台压缩包并上传至 GitHub Release
