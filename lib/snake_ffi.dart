import 'dart:ffi' as ffi;
import 'dart:io';
import 'game_state.dart';

typedef FfiInitGameNative = ffi.Void Function();
typedef FfiUpdateGameNative = ffi.Void Function(ffi.Int32 direction);
typedef FfiGetGameStateNative = ffi.Pointer<GameState> Function();
typedef FfiGetScoreNative = ffi.Int32 Function();


class SnakeFFI {
  late ffi.DynamicLibrary lib;
  late void Function() initGame;
  late void Function(int) updateGame;
  late ffi.Pointer<GameState> Function() getGameState;
  late int Function() getScore;

  SnakeFFI() {
    if (Platform.isAndroid) {
      lib = ffi.DynamicLibrary.open("libsnake_engine.so");
    } else {
      lib = ffi.DynamicLibrary.process();
    }

   initGame = lib
      .lookup<ffi.NativeFunction<FfiInitGameNative>>("ffi_init_game")
      .asFunction();

   updateGame = lib
      .lookup<ffi.NativeFunction<FfiUpdateGameNative>> ("ffi_update_game")
      .asFunction();

   getGameState = lib
      .lookup<ffi.NativeFunction<FfiGetGameStateNative>>("ffi_get_game_state")
      .asFunction();

   getScore = lib
      .lookup<ffi.NativeFunction<FfiGetScoreNative>>("ffi_get_score")
      .asFunction();
  }
}