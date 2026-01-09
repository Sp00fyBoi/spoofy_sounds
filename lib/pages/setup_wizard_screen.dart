import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/setup_manager.dart';
import 'home.dart';

class SetupWizardScreen extends StatefulWidget {
  const SetupWizardScreen({super.key});

  @override
  State<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends State<SetupWizardScreen> {
  final SetupManager _setupManager = SetupManager();

  int _currentStep = 0;
  bool _isInstalling = false;
  bool _installationComplete = false;
  String _statusMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.blackColor,
      appBar: AppBar(
        title: const Text(
          'Setup Wizard',
          style: TextStyle(color: AppTheme.primaryColor),
        ),
        backgroundColor: AppTheme.darkPrimaryColor,
        automaticallyImplyLeading: false,
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: _onStepContinue,
        onStepCancel: _currentStep > 0 ? () => setState(() => _currentStep--) : null,
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: _isInstalling ? null : details.onStepContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  child: Text(_getButtonText()),
                ),
                if (details.onStepCancel != null) ...[
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: _isInstalling ? null : details.onStepCancel,
                    child: const Text('Back'),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          // Step 1: Welcome
          Step(
            title: const Text('Welcome', style: TextStyle(color: AppTheme.primaryColor)),
            content: _buildWelcomeStep(),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
          ),

          // Step 2: Install Virtual Cable
          Step(
            title: const Text('Install Virtual Cable', style: TextStyle(color: AppTheme.primaryColor)),
            content: _buildInstallStep(),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
          ),

          // Step 3: Discord Setup
          Step(
            title: const Text('Configure Discord', style: TextStyle(color: AppTheme.primaryColor)),
            content: _buildDiscordStep(),
            isActive: _currentStep >= 2,
            state: _currentStep > 2 ? StepState.complete : StepState.indexed,
          ),

          // Step 4: Complete
          Step(
            title: const Text('Setup Complete', style: TextStyle(color: AppTheme.primaryColor)),
            content: _buildCompleteStep(),
            isActive: _currentStep >= 3,
            state: StepState.indexed,
          ),
        ],
      ),
    );
  }

  String _getButtonText() {
    if (_isInstalling) return 'Installing...';
    if (_currentStep == 1 && !_installationComplete) return 'Install';
    if (_currentStep == 3) return 'Start Using App';
    return 'Continue';
  }

  Future<void> _onStepContinue() async {
    if (_currentStep == 1 && !_installationComplete) {
      await _installVirtualCable();
    } else if (_currentStep == 3) {
      await _setupManager.markSetupComplete();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      setState(() => _currentStep++);
    }
  }

  Widget _buildWelcomeStep() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkPrimaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.waving_hand, color: AppTheme.primaryColor, size: 48),
          const SizedBox(height: 16),
          const Text(
            'Welcome to Spoofy Sounds!',
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'To use sounds in Discord voice channels, we need to install a virtual audio cable. This is a one-time setup that takes about 30 seconds.',
            style: TextStyle(
              color: AppTheme.primaryColor.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(Icons.check_circle, 'Play sounds through Discord mic'),
          _buildFeatureItem(Icons.check_circle, 'Works with any voice chat app'),
          _buildFeatureItem(Icons.check_circle, 'One-time setup'),
          _buildFeatureItem(Icons.check_circle, 'Free and safe'),
        ],
      ),
    );
  }

  Widget _buildInstallStep() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkPrimaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isInstalling) ...[
            const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                _statusMessage,
                style: const TextStyle(color: AppTheme.primaryColor),
                textAlign: TextAlign.center,
              ),
            ),
          ] else if (_installationComplete) ...[
            const Icon(Icons.check_circle, color: Colors.green, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Virtual Cable Installed Successfully!',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _statusMessage,
              style: TextStyle(
                color: AppTheme.primaryColor.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ] else ...[
            const Icon(Icons.download, color: AppTheme.primaryColor, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Install VB-Audio Virtual Cable',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Click "Install" to begin. You may see a Windows UAC prompt - click "Yes" to allow the installation.',
              style: TextStyle(
                color: AppTheme.primaryColor.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.amber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This installs a free, safe audio driver from VB-Audio Software.',
                      style: TextStyle(
                        color: AppTheme.primaryColor.withOpacity(0.9),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDiscordStep() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkPrimaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.discord, color: Color(0xFF5865F2), size: 48),
          const SizedBox(height: 16),
          const Text(
            'Configure Discord',
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Follow these steps to use sounds in Discord:',
            style: TextStyle(
              color: AppTheme.primaryColor.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          _buildInstructionStep('1', 'Open Discord'),
          _buildInstructionStep('2', 'Go to Settings (gear icon)'),
          _buildInstructionStep('3', 'Click "Voice & Video"'),
          _buildInstructionStep('4', 'Under "Input Device", select "CABLE Output (VB-Audio Virtual Cable)"'),
          _buildInstructionStep('5', 'Close settings'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Now when you play sounds, everyone in the voice channel will hear them!',
                    style: TextStyle(
                      color: AppTheme.primaryColor.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteStep() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkPrimaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.celebration, color: AppTheme.primaryColor, size: 48),
          const SizedBox(height: 16),
          const Text(
            'You\'re All Set!',
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your soundboard is ready to use. Click "Start Using App" to begin playing sounds!',
            style: TextStyle(
              color: AppTheme.primaryColor.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(Icons.music_note, 'Upload your favorite sounds'),
          _buildFeatureItem(Icons.category, 'Organize with categories'),
          _buildFeatureItem(Icons.star, 'Mark favorites'),
          _buildFeatureItem(Icons.volume_up, 'Play in Discord voice channels'),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: AppTheme.primaryColor.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionStep(String number, String instruction) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                instruction,
                style: TextStyle(
                  color: AppTheme.primaryColor.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _installVirtualCable() async {
    setState(() {
      _isInstalling = true;
      _statusMessage = 'Starting installation...';
    });

    try {
      // Step 1: Install VB-Cable
      setState(() {
        _statusMessage = 'Installing Virtual Audio Cable...';
      });

      final vbSuccess = await _setupManager.installVirtualCable();

      if (!vbSuccess) {
        setState(() {
          _isInstalling = false;
          _statusMessage = 'VB-Cable installation failed. Please try again or install manually.';
        });
        return;
      }

      // Wait a moment for VB-Cable to register
      await Future.delayed(const Duration(seconds: 2));

      // Step 2: Install Audio Control Module
      setState(() {
        _statusMessage = 'Installing audio control module (this may take a minute)...';
      });

      final moduleSuccess = await _setupManager.ensureAudioModuleInstalled();

      if (!moduleSuccess) {
        print('Warning: Audio module installation failed, but VB-Cable is installed');
        setState(() {
          _statusMessage = 'VB-Cable installed, but audio module setup failed.\nYou can still use manual audio switching.';
        });
      }

      // Mark as complete
      setState(() {
        _installationComplete = true;
        _statusMessage = moduleSuccess
            ? 'Installation completed! Auto-switching enabled.'
            : 'Installation completed! Manual switching required.';
        _currentStep++;
      });

    } catch (e) {
      setState(() {
        _statusMessage = 'Installation error: $e';
      });
    } finally {
      setState(() {
        _isInstalling = false;
      });
    }
  }


}
