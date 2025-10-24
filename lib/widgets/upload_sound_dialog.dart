import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../core/utils/sounds_manager.dart';

class UploadSoundDialog extends StatefulWidget {
  final Function(SoundItem) onSoundAdded;

  const UploadSoundDialog({super.key, required this.onSoundAdded});

  @override
  State<UploadSoundDialog> createState() => _UploadSoundDialogState();
}

class _UploadSoundDialogState extends State<UploadSoundDialog> {
  String? _filePath;
  final TextEditingController _nameController = TextEditingController();
  bool _isPicking = false;

  Future<void> _pickFile() async {
    setState(() {
      _isPicking = true;
    });
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    setState(() {
      _isPicking = false;
    });
    if (result != null && result.files.single.path != null) {
      setState(() {
        _filePath = result.files.single.path;
      });
    }
  }

  void _submit() {
    if (_filePath == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select an audio file')));
      return;
    }
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please enter a sound name')));
      return;
    }

    final sound = SoundItem(name: _nameController.text, filePath: _filePath!);
    widget.onSoundAdded(sound);
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Upload Sound'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Sound Name'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isPicking ? null : _pickFile,
            child: Text(_filePath == null ? 'Pick Audio File' : 'File Selected'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _submit, child: const Text('Upload')),
      ],
    );
  }
}
