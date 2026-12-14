import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_failures.freezed.dart';
part 'debug_failures.g.dart';

/// Debug switch from the brief: there are no random errors, but the next
/// load or the next save can be told to fail exactly once.
@freezed
abstract class DebugFailures with _$DebugFailures {
  const factory DebugFailures({
    @Default(false) bool failNextLoad,
    @Default(false) bool failNextSave,
  }) = _DebugFailures;
}

@Riverpod(keepAlive: true)
class DebugFailuresController extends _$DebugFailuresController {
  @override
  DebugFailures build() => const DebugFailures();

  void setFailNextLoad({required bool enabled}) =>
      state = state.copyWith(failNextLoad: enabled);

  void setFailNextSave({required bool enabled}) =>
      state = state.copyWith(failNextSave: enabled);

  /// True once if a load failure was armed, then the switch resets.
  bool consumeLoadFailure() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  /// True once if a save failure was armed, then the switch resets.
  bool consumeSaveFailure() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }
}
