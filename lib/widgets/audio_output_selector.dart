import 'dart:io';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class AudioOutputSelector extends StatefulWidget {
  const AudioOutputSelector({super.key});

  @override
  State<AudioOutputSelector> createState() => _AudioOutputSelectorState();
}

class _AudioOutputSelectorState extends State<AudioOutputSelector> {
  bool _isVirtualCableActive = false;

  Future<void> _setDefaultAudioDevice(bool useVirtualCable) async {
    try {
      if (useVirtualCable) {
        // Set CABLE Input as default
        await Process.run(
          'powershell',
          [
            '-Command',
            r'(Get-AudioDevice -List | Where-Object {$_.Name -like "*CABLE Input*"}).Index | ForEach-Object { Set-AudioDevice -Index $_ }'
          ],
        );
      } else {
        // Revert to first physical device (usually speakers)
        await Process.run(
          'powershell',
          [
            '-Command',
            r'(Get-AudioDevice -List | Where-Object {$_.Type -eq "Playback" -and $_.Name -notlike "*CABLE*"} | Select-Object -First 1).Index | ForEach-Object { Set-AudioDevice -Index $_ }'
          ],
        );
      }

      setState(() {
        _isVirtualCableActive = useVirtualCable;
      });
    } catch (e) {
      print('Failed to change audio device: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _isVirtualCableActive
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _isVirtualCableActive ? Colors.green : Colors.red,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _isVirtualCableActive ? Icons.mic : Icons.headphones,
            color: _isVirtualCableActive ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isVirtualCableActive ? 'Discord Mode ON' : 'Normal Mode',
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _isVirtualCableActive
                      ? 'Sounds play in Discord'
                      : 'Sounds play on speakers',
                  style: TextStyle(
                    color: AppTheme.primaryColor.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isVirtualCableActive,
            onChanged: (value) => _setDefaultAudioDevice(value),
            activeColor: Colors.green,
          ),
        ],
      ),
    );
  }
}
