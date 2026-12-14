import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_failures.dart';

void main() {
  test('each armed failure is consumed exactly once', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final debug = container.read(debugFailuresControllerProvider.notifier);

    expect(debug.consumeLoadFailure(), isFalse);

    debug.setFailNextLoad(enabled: true);
    debug.setFailNextSave(enabled: true);
    expect(debug.consumeLoadFailure(), isTrue);
    expect(debug.consumeLoadFailure(), isFalse);
    expect(debug.consumeSaveFailure(), isTrue);
    expect(debug.consumeSaveFailure(), isFalse);
    expect(
      container.read(debugFailuresControllerProvider),
      const DebugFailures(),
    );
  });
}
