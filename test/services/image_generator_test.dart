import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gimelstudio/services/image_generator.dart';

void main() {
  test('requires an absolute script path', () async {
    await expectLater(runGenerator('relative.py'), throwsFormatException);
  });

  test('accepts a sibling bitmap, cancellation and rejects unrelated paths',
      () async {
    final folder = await Directory.systemTemp.createTemp('generator test ');
    addTearDown(() => folder.delete(recursive: true));
    final script = File('${folder.path}/local script.py');
    await script.writeAsString('pass');
    expect(await runGenerator(script.path), isNull);
    await script.writeAsString('print("other.png")');
    await expectLater(runGenerator(script.path), throwsFormatException);
    await script.writeAsString('raise SystemExit(1)');
    await expectLater(
        runGenerator(script.path), throwsA(isA<ProcessException>()));
    await script.writeAsString(
        'from pathlib import Path\np = Path.cwd() / "result.png"\np.touch()\nprint(p)');
    final result = await runGenerator(script.path);
    expect(File(result!).parent.path, await folder.resolveSymbolicLinks());
  });
}
