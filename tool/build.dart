// ignore_for_file: avoid_print

import 'dart:io';

/// 本地构建脚本，自动识别平台和 flutter 命令。
///
/// 用法:
///   dart run tool/build.dart
///   dart run tool/build.dart analyze
///   dart run tool/build.dart test
///   dart run tool/build.dart build [--release]
///   dart run tool/build.dart analyze test build --release
///
/// flutter 命令选择优先级:
///   1. --flutter=fvm | --flutter=fvmx | --flutter=flutter
///   2. 环境变量 FLUTTER_CMD
///   3. 自动检测 fvm / fvmx / flutter (PATH)
Future<void> main(List<String> args) async {
  // 解析用户指定的 flutter 命令（fvm / fvmx / flutter）
  final flutterCmd = _resolveFlutterCmd(args);
  final cleanArgs = args.where((a) => !a.startsWith('--flutter=')).toList();

  // 无参数时默认执行 analyze + test + build
  if (cleanArgs.isEmpty) {
    cleanArgs.addAll(['analyze', 'test', 'build']);
  }

  for (final arg in cleanArgs) {
    switch (arg) {
      case 'analyze':
        await _exec(flutterCmd, ['analyze']);
      case 'test':
        await _exec(flutterCmd, ['test']);
      case 'build':
        final isRelease = cleanArgs.contains('--release');
        await _exec(flutterCmd, ['build', _detectPlatform(), if (isRelease) '--release' else '--debug']);
    }
  }
}

/// 自动识别当前操作系统对应的 Flutter 构建目标。
String _detectPlatform() {
  if (Platform.isWindows) return 'windows';
  if (Platform.isMacOS) return 'macos';
  if (Platform.isLinux) return 'linux';
  throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
}

/// 按优先级获取 flutter 命令：
/// 1. --flutter=xxx 参数
/// 2. FLUTTER_CMD 环境变量
/// 3. PATH 中检测 fvm / fvmx / flutter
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

/// 检查命令行工具是否存在（PATH 中）。
bool _which(String cmd) {
  final runner = Platform.isWindows ? 'where' : 'which';
  return Process.runSync(runner, [cmd]).exitCode == 0;
}

/// 执行外部命令，实时输出 stdout/stderr，非零退出码时抛异常中止。
Future<void> _exec(String cmd, List<String> args) async {
  final parts = cmd.split(' ');
  final executable = parts.first;
  final extraArgs = parts.skip(1).toList();
  final allArgs = [...extraArgs, ...args];

  print('\n=== $cmd ${args.join(' ')} ===');
  final result = await Process.run(executable, allArgs);
  stdout.write(result.stdout);
  stderr.write(result.stderr);
  if (result.exitCode != 0) {
    throw Exception('Command failed with exit code ${result.exitCode}');
  }
}
