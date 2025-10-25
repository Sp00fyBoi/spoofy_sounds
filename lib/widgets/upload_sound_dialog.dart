import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import '../core/theme/app_sizes.dart';
import '../core/theme/app_theme.dart';
import '../domain/providers/sound_provider.dart';

class UploadSoundDialog extends ConsumerStatefulWidget {
  final VoidCallback onSoundsAdded;

  const UploadSoundDialog({
    super.key,
    required this.onSoundsAdded,
  });

  @override
  ConsumerState<UploadSoundDialog> createState() => _UploadSoundDialogState();
}

class _UploadSoundDialogState extends ConsumerState<UploadSoundDialog> {
  List<PlatformFile> _selectedFiles = [];
  String _selectedCategory = 'Uncategorized';
  bool _isUploading = false;

  final List<String> _categories = [
    'Uncategorized',
    'Music',
    'Effects',
    'Voice',
    'Notifications',
  ];

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: true, // Enable multiple file selection
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedFiles = result.files;
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedFiles.isEmpty) {
      _showError('Please select at least one audio file');
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final filePaths = _selectedFiles
          .where((file) => file.path != null)
          .map((file) => file.path!)
          .toList();

      final names = _selectedFiles
          .map((file) => path.basenameWithoutExtension(file.name))
          .toList();

      // FIXED: Using the simplified method signature
      await ref.read(soundsProvider.notifier).addMultipleSounds(
        filePaths,
        names,
        _selectedCategory,
      );

      if (mounted) {
        Navigator.of(context).pop();
        widget.onSoundsAdded();
      }
    } catch (e) {
      _showError('Failed to upload sounds: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.darkPrimaryColor,
      title: const Text(
        'Upload Sounds',
        style: TextStyle(color: AppTheme.primaryColor),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Select Category", style: TextStyle(color: AppTheme.whiteColor),),
              AppSize.gapXS,
              // Category Selector
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                dropdownColor: AppTheme.primaryColor,
                style: const TextStyle(color: AppTheme.darkPrimaryColor),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppTheme.primaryColor),
                    borderRadius: BorderRadius.circular(AppSize.radiusM),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppTheme.primaryColor),
                    borderRadius: BorderRadius.circular(AppSize.radiusM),
                  ),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
              ),
              AppSize.gapM,

              // File Picker Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _isUploading ? null : _pickFiles,
                  icon: const Icon(Icons.upload_file),
                  label: Text(
                    _selectedFiles.isEmpty
                        ? 'Select Audio Files'
                        : '${_selectedFiles.length} file(s) selected',
                  ),
                ),
              ),
              AppSize.gapM,

              // Selected Files List
              if (_selectedFiles.isNotEmpty) ...[
                const Text(
                  'Selected Files:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 250),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppTheme.primaryColor,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _selectedFiles.length,
                    itemBuilder: (context, index) {
                      final file = _selectedFiles[index];
                      return Card(
                        color: AppTheme.blackColor,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.audio_file,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                          title: Text(
                            path.basenameWithoutExtension(file.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.primaryColor,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Text(
                            '${(file.size / 1024).toStringAsFixed(1)} KB',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryColor.withOpacity(0.7),
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.red,
                            ),
                            onPressed: () => _removeFile(index),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.white),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
          ),
          onPressed: _isUploading ? null : _submit,
          child: _isUploading
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
              : const Text('Upload'),
        ),
      ],
    );
  }
}
