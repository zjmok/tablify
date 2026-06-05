// ignore_for_file: avoid_print

import 'dart:io';

/// Release 压缩包发布脚本。
///
/// 用法:
///   dart run tool/release_zip.dart            # 构建 + 打包当前平台
///   dart run tool/release_zip.dart --all      # 顺序构建全部三平台
///   dart run tool/release_zip.dart --flutter=fvm
///
/// 产出目录: release/ (gitignore 自动忽略)
///
/// Windows → release/tablify-windows-x64.zip
/// macOS   → release/tablify-macos-x64.tar.gz
/// Linux   → release/tablify-linux-x64.tar.gz
Future<void> main(List<String> args) async {
  final flutterCmd = _resolveFlutterCmd(args);
  final version = _resolveVersion(args);
  final buildAll = args.contains('--all');

  // --all 时顺序构建三平台，否则仅当前平台
  final platforms = buildAll ? ['windows', 'macos', 'linux'] : [_detectPlatform()];

  await Directory('release').create();

  for (final platform in platforms) {
    print('\n=== Building $platform --release ===');
    final buildArgs = <String>['build', platform, '--release'];
    if (version != null) {
      buildArgs.addAll(['--build-name=$version', '--build-number=1']);
    }
    await _exec(flutterCmd, buildArgs);

    print('=== Packaging $platform ===');
    await _package(platform);
  }

  _generateChangelog();

  print('\nDone. Artifacts in release/');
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

/// 根据平台路由到对应的打包函数。
Future<void> _package(String platform) async {
  switch (platform) {
    case 'windows':
      await _packageWindows();
    case 'macos':
      await _packageMacOS();
    case 'linux':
      await _packageLinux();
  }
}

/// 将 Windows Release 产物打包为 zip。
/// 使用系统内置的 PowerShell Compress-Archive，无需额外工具。
Future<void> _packageWindows() async {
  const sourceDir = r'build\windows\x64\runner\Release';
  const output = r'release\tablify-windows-x64.zip';

  if (!await Directory(sourceDir).exists()) {
    throw Exception('Build output not found: $sourceDir');
  }

  final result = await Process.run(
    'powershell',
    [
      '-NoLogo',
      '-NoProfile',
      '-Command',
      'Compress-Archive',
      '-Path',
      '$sourceDir\\*',
      '-DestinationPath',
      output,
      '-Force',
    ],
  );
  stdout.write(result.stdout);
  stderr.write(result.stderr);
  if (result.exitCode != 0) {
    throw Exception('Compress-Archive failed with exit code ${result.exitCode}');
  }
  print('Created: $output');
}

/// 将 macOS Release .app bundle 打包为 tar.gz。
Future<void> _packageMacOS() async {
  const sourceDir = 'build/macos/Build/Products/Release';
  const appName = 'tablify.app';
  const output = 'release/tablify-macos-x64.tar.gz';

  const appPath = '$sourceDir/$appName';
  if (!await Directory(appPath).exists()) {
    throw Exception('Build output not found: $appPath');
  }

  await _exec('tar', ['czf', output, '-C', sourceDir, appName]);
  print('Created: $output');
}

/// 将 Linux Release bundle 打包为 tar.gz。
Future<void> _packageLinux() async {
  const sourceDir = 'build/linux/x64/release/bundle';
  const output = 'release/tablify-linux-x64.tar.gz';

  if (!await Directory(sourceDir).exists()) {
    throw Exception('Build output not found: $sourceDir');
  }

  await _exec('tar', ['czf', output, '-C', sourceDir, '.']);
  print('Created: $output');
}
