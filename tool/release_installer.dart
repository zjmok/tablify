// ignore_for_file: avoid_print

import 'dart:io';

/// Release 安装包发布脚本。
///
/// 用法:
///   dart run tool/release_installer.dart              # 当前平台安装包
///   dart run tool/release_installer.dart --flutter=fvm
///
/// Windows (需安装 Inno Setup):
///   → release/tablify-windows-x64-setup.exe
///
/// macOS:
///   → release/tablify-macos-x64.dmg
///
/// Linux:
///   不提供安装包，提示使用 release_zip.dart
Future<void> main(List<String> args) async {
  // 自动识别当前平台，dispatch 到对应的安装包构建流程
  final platform = _detectPlatform();
  final version = _resolveVersion(args);

  await Directory('release').create();

  switch (platform) {
    case 'windows':
      await _buildWindowsInstaller(args, version: version);
    case 'macos':
      await _buildMacOSDmg(args, version: version);
    case 'linux':
      print(
        'Linux does not support installer packaging.\n'
        'Use "dart run tool/release_zip.dart" instead.',
      );
  }

  _generateChangelog();
}

/// 自动识别当前操作系统对应的 Flutter 构建目标。
String _detectPlatform() {
  if (Platform.isWindows) return 'windows';
  if (Platform.isMacOS) return 'macos';
  if (Platform.isLinux) return 'linux';
  throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
}

/// 按优先级获取 flutter 命令。
String _resolveFlutterCmd(List<String> args) {
  for (final arg in args) {
    if (arg.startsWith('--flutter=')) return arg.split('=')[1];
  }
  final envCmd = Platform.environment['FLUTTER_CMD'];
  if (envCmd != null && envCmd.isNotEmpty) return envCmd;
  if (_which('fvm')) return 'fvm flutter';
  if (_which('fvmx')) return 'fvmx flutter';
  return 'flutter';
}

/// 从命令行参数中解析 --version= 的值，未指定时返回 null。
String? _resolveVersion(List<String> args) {
  for (final arg in args) {
    if (arg.startsWith('--version=')) return arg.split('=')[1];
  }
  return null;
}

/// 获取从 HEAD 父节点可达的上一个 v* tag，用于 changelog。
String? _resolvePrevTag() {
  final result = Process.runSync(
    'git',
    ['describe', '--tags', '--abbrev=0', 'HEAD^'],
  );
  if (result.exitCode != 0) return null;
  return (result.stdout as String).trim();
}

/// 基于 git log 生成 changelog，写入 release/CHANGELOG.md。
void _generateChangelog() {
  final prev = _resolvePrevTag();
  final buffer = StringBuffer('# Changelog\n\n');

  if (prev != null) {
    final result = Process.runSync(
      'git',
      ['log', '$prev..HEAD', '--pretty=format:- %s (%h)', '--no-merges'],
    );
    if (result.exitCode == 0 && (result.stdout as String).trim().isNotEmpty) {
      buffer.writeln('Changes since $prev:\n');
      buffer.write(result.stdout);
    } else {
      buffer.writeln('No changes since last release.');
    }
  } else {
    buffer.writeln('Initial release.');
  }

  File('release/CHANGELOG.md').writeAsStringSync(buffer.toString());
  print('Created: release/CHANGELOG.md');
}

/// 检查命令行工具是否存在（PATH 中）。
bool _which(String cmd) {
  final runner = Platform.isWindows ? 'where' : 'which';
  return Process.runSync(runner, [cmd]).exitCode == 0;
}

/// 执行外部命令，实时输出 stdout/stderr。
Future<void> _exec(String cmd, List<String> args) async {
  final parts = cmd.split(' ');
  final executable = parts.first;
  final extraArgs = parts.skip(1).toList();
  final allArgs = [...extraArgs, ...args];

  print('> $cmd ${args.join(' ')}');
  final result = await Process.run(executable, allArgs);
  stdout.write(result.stdout);
  stderr.write(result.stderr);
  if (result.exitCode != 0) {
    throw Exception('Command failed with exit code ${result.exitCode}');
  }
}

// ====================================================================
// Windows — Inno Setup
// ====================================================================

/// 构建 Windows Inno Setup 安装包。
/// 1. 编译 Flutter windows --release
/// 2. 调用 iscc.exe 编译 .iss 脚本
Future<void> _buildWindowsInstaller(List<String> args, {String? version}) async {
  // 检测 Inno Setup 是否可用
  final isccPath = _findIscc();
  if (isccPath == null) {
    print(
      'Inno Setup not found.\n'
      '  Download: https://jrsoftware.org/isdl.php\n'
      '  Ensure iscc.exe is in PATH or installed at:\n'
      '    C:\\Program Files (x86)\\Inno Setup 6\\iscc.exe',
    );
    exit(1);
  }

  final flutterCmd = _resolveFlutterCmd(args);

  print('\n=== Building windows --release ===');
  final buildArgs = <String>['build', 'windows', '--release'];
  if (version != null) {
    buildArgs.addAll(['--build-name=$version', '--build-number=1']);
  }
  await _exec(flutterCmd, buildArgs);

  print('\n=== Compiling Inno Setup installer ===');
  final projectRoot = Directory.current.path;
  final sourceDir = '$projectRoot\\build\\windows\\x64\\runner\\Release';
  if (!await Directory(sourceDir).exists()) {
    throw Exception('Build output not found: $sourceDir');
  }

  final appVersion = version ?? '1.0.0';
  final result = await Process.run(
    isccPath,
    [
      '/dAppVersion=$appVersion',
      '/dMySourcePath=$sourceDir',
      '/dProjectRoot=$projectRoot',
      'tool${Platform.pathSeparator}tablify.iss',
    ],
  );
  stdout.write(result.stdout);
  stderr.write(result.stderr);
  if (result.exitCode != 0) {
    throw Exception('Inno Setup compilation failed (exit ${result.exitCode})');
  }
  print('Installer created in release/');
}

/// 查找 iscc.exe 路径，先查 PATH，再查常见安装目录。
String? _findIscc() {
  if (_which('iscc.exe')) return 'iscc.exe';

  const candidates = [
    r'D:\Programs\Inno Setup 6\ISCC.exe',
    r'C:\Program Files (x86)\Inno Setup 7\iscc.exe',
    r'C:\Program Files\Inno Setup 7\iscc.exe',
    r'C:\Program Files (x86)\Inno Setup 6\iscc.exe',
    r'C:\Program Files\Inno Setup 6\iscc.exe',
    r'C:\Program Files (x86)\Inno Setup 5\iscc.exe',
    r'C:\Program Files\Inno Setup 5\iscc.exe',
  ];
  for (final path in candidates) {
    if (File(path).existsSync()) return path;
  }
  return null;
}

// ====================================================================
// macOS — DMG
// ====================================================================

/// 构建 macOS DMG 磁盘映像。
/// 1. 编译 Flutter macos --release
/// 2. 使用 hdiutil 创建 UDZO 格式 DMG
Future<void> _buildMacOSDmg(List<String> args, {String? version}) async {
  final flutterCmd = _resolveFlutterCmd(args);

  print('\n=== Building macos --release ===');
  final buildArgs = <String>['build', 'macos', '--release'];
  if (version != null) {
    buildArgs.addAll(['--build-name=$version', '--build-number=1']);
  }
  await _exec(flutterCmd, buildArgs);

  const sourceDir = 'build/macos/Build/Products/Release';
  const appName = 'tablify.app';
  const dmgName = 'release/tablify-macos-x64.dmg';
  const appPath = '$sourceDir/$appName';

  if (!await Directory(appPath).exists()) {
    throw Exception('Build output not found: $appPath');
  }

  print('\n=== Creating DMG ===');

  // 创建临时目录，拷贝 .app bundle
  const stagingDir = 'release/.dmg_staging';
  await Directory(stagingDir).create();
  await _exec('cp', ['-R', appPath, stagingDir]);

  // 创建 /Applications 软链接，方便用户拖拽安装
  await _exec('ln', ['-s', '/Applications', stagingDir]);

  // hdiutil 生成压缩 DMG
  await _exec('hdiutil', [
    'create',
    '-volname', 'tablify',
    '-srcfolder', stagingDir,
    '-ov',
    '-format', 'UDZO',
    dmgName,
  ]);

  // 清理临时目录
  await Directory(stagingDir).delete(recursive: true);
  print('Created: $dmgName');
}
