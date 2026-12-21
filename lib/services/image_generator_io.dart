import 'dart:convert';
import 'dart:io';

String? get generatorScript {
  if (!Platform.isLinux && !Platform.isMacOS && !Platform.isWindows) {
    return null;
  }
  final value = Platform.environment['GIMELSTUDIO_IMAGE_GENERATOR'];
  return value == null || value.isEmpty ? null : value;
}

/// Run a trusted, explicitly configured script without passing document data.
/// An empty result cancels. Only accept one bitmap beside the script.
Future<String?> runGenerator(String script) async {
  final source = File(script);
  if (!source.isAbsolute || !await source.exists()) {
    throw const FormatException('Expected an absolute script path');
  }
  final result = await Process.run(
    Platform.isWindows ? 'python' : 'python3',
    ['-I', '-X', 'utf8', script],
    workingDirectory: source.parent.path,
    stdoutEncoding: utf8,
    stderrEncoding: null,
  );
  if (result.exitCode != 0) {
    throw const ProcessException('generator', [], 'Generation failed');
  }
  final path = (result.stdout as String).trim();
  if (path.isEmpty) return null;
  final image = File(path);
  if (!image.isAbsolute ||
      !await FileSystemEntity.identical(
          image.parent.path, source.parent.path) ||
      !RegExp(r'\.(png|jpe?g|webp)$', caseSensitive: false).hasMatch(path) ||
      await FileSystemEntity.type(path, followLinks: false) !=
          FileSystemEntityType.file) {
    throw const FormatException('Invalid generator result');
  }
  return path;
}
