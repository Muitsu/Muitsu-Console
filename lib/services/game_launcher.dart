import 'dart:io';

class GameLauncher {
  static Future<bool> launch(String executablePath) async {
    try {
      final file = File(executablePath);
      if (!await file.exists()) return false;

      if (Platform.isWindows) {
        await Process.start(
          executablePath,
          [],
          mode: ProcessStartMode.detached,
        );
      } else if (Platform.isLinux) {
        await Process.start(
          executablePath,
          [],
          mode: ProcessStartMode.detached,
        );
      } else if (Platform.isMacOS) {
        if (executablePath.endsWith('.app')) {
          await Process.start('open', [
            executablePath,
          ], mode: ProcessStartMode.detached);
        } else {
          await Process.start(
            executablePath,
            [],
            mode: ProcessStartMode.detached,
          );
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
