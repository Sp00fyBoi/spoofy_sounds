import 'dart:io';

class AudioRouter {
  /// Set application audio output to CABLE Input
  static Future<bool> routeAppToCable() async {
    try {
      // PowerShell script to set this app's audio to CABLE Input
      final script = '''
\$processName = "spoofy_sounds"
\$cableDevice = Get-AudioDevice -List | Where-Object {
  \$_.Type -eq "Playback" -and \$_.Name -like "*CABLE Input*"
}

if (\$cableDevice) {
  # Set CABLE as default for new processes
  Set-AudioDevice -Index \$cableDevice.Index
  Write-Output "SUCCESS"
} else {
  Write-Output "CABLE_NOT_FOUND"
}
''';

      final result = await Process.run(
        'powershell',
        ['-Command', script],
      );

      return result.stdout.toString().contains('SUCCESS');
    } catch (e) {
      print('Failed to route audio: $e');
      return false;
    }
  }

  /// Restore default audio output
  static Future<bool> restoreDefaultAudio() async {
    try {
      final script = '''
\$defaultDevice = Get-AudioDevice -List | Where-Object {
  \$_.Type -eq "Playback" -and \$_.Name -notlike "*CABLE*" -and \$_.Default -eq \$true
}

if (\$defaultDevice) {
  Set-AudioDevice -Index \$defaultDevice.Index
  Write-Output "SUCCESS"
} else {
  # Fallback: use first non-CABLE device
  \$firstDevice = Get-AudioDevice -List | Where-Object {
    \$_.Type -eq "Playback" -and \$_.Name -notlike "*CABLE*"
  } | Select-Object -First 1
  
  if (\$firstDevice) {
    Set-AudioDevice -Index \$firstDevice.Index
    Write-Output "SUCCESS"
  }
}
''';

      final result = await Process.run(
        'powershell',
        ['-Command', script],
      );

      return result.stdout.toString().contains('SUCCESS');
    } catch (e) {
      print('Failed to restore audio: $e');
      return false;
    }
  }

  /// Check if AudioDeviceCmdlets module is installed
  static Future<bool> isAudioModuleInstalled() async {
    try {
      final result = await Process.run(
        'powershell',
        ['-Command', 'Get-Module -ListAvailable -Name AudioDeviceCmdlets'],
      );

      return result.stdout.toString().contains('AudioDeviceCmdlets');
    } catch (e) {
      return false;
    }
  }

  /// Install AudioDeviceCmdlets module (one-time)
  static Future<bool> installAudioModule() async {
    try {
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          'Install-Module -Name AudioDeviceCmdlets -Force -Scope CurrentUser'
        ],
      );

      return result.exitCode == 0;
    } catch (e) {
      print('Failed to install audio module: $e');
      return false;
    }
  }
}
