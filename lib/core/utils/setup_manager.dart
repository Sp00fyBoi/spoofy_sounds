import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'audio_router.dart'; // Add this import

class SetupManager {
  static const String _setupCompleteKey = 'virtual_cable_setup_complete';

  /// Check if setup is complete
  Future<bool> isSetupComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_setupCompleteKey) ?? false;
  }

  /// Mark setup as complete
  Future<void> markSetupComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_setupCompleteKey, true);
  }

  /// Check if VB-Cable is installed
  Future<bool> isVirtualCableInstalled() async {
    try {
      final result = await Process.run(
        'powershell',
        [
          '-Command',
          r'Get-WmiObject Win32_SoundDevice | Where-Object {$_.Name -like "*CABLE*"}'
        ],
      );
      return result.stdout.toString().contains('CABLE');
    } catch (e) {
      print('Error checking virtual cable: $e');
      return false;
    }
  }

  /// Install VB-Cable with all required files
  Future<bool> installVirtualCable() async {
    try {
      // Create a temporary directory for extraction
      final tempDir = await getTemporaryDirectory();
      final vbCableDir = Directory('${tempDir.path}\\vbaudio_cable');

      // Create directory if it doesn't exist
      if (await vbCableDir.exists()) {
        await vbCableDir.delete(recursive: true);
      }
      await vbCableDir.create(recursive: true);

      // List of all required files from the driver pack
      final requiredFiles = [
        'VBCABLE_Setup_x64.exe',
        'vbaudio_cable64_win10.sys',
        'vbaudio_cable64_win10.cat',
        'vbMmeCable64_win10.inf',
      ];

      // Copy all required files from assets
      for (final fileName in requiredFiles) {
        try {
          final ByteData data = await rootBundle.load('assets/installer/$fileName');
          final filePath = '${vbCableDir.path}\\$fileName';
          final file = File(filePath);
          await file.writeAsBytes(data.buffer.asUint8List());
          print('Copied: $fileName');
        } catch (e) {
          print('Warning: Could not copy $fileName: $e');
        }
      }

      // Path to the installer
      final installerPath = '${vbCableDir.path}\\VBCABLE_Setup_x64.exe';

      // Run installer with admin privileges
      final result = await Process.run(
        'powershell',
        [
          'Start-Process',
          '-FilePath',
          '"$installerPath"',
          '-Verb',
          'RunAs',
          '-Wait'
        ],
        runInShell: true,
      );

      // Clean up after a delay
      Future.delayed(const Duration(seconds: 5), () async {
        try {
          if (await vbCableDir.exists()) {
            await vbCableDir.delete(recursive: true);
          }
        } catch (e) {
          print('Could not delete temp directory: $e');
        }
      });

      return result.exitCode == 0;
    } catch (e) {
      print('Error installing virtual cable: $e');
      return false;
    }
  }

  // NEW: Check and install audio cmdlets if needed
  Future<bool> ensureAudioModuleInstalled() async {
    final isInstalled = await AudioRouter.isAudioModuleInstalled();

    if (!isInstalled) {
      print('Installing AudioDeviceCmdlets module...');
      return await AudioRouter.installAudioModule();
    }

    return true;
  }
}
