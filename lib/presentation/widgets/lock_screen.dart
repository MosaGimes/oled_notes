import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../controllers/settings_controller.dart';

/// Optional App Lock screen supporting SHA-256 PIN verification and Biometrics.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.settingsController});

  final SettingsController settingsController;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  Future<void> _tryBiometric() async {
    if (!widget.settingsController.settings.biometricsEnabled) return;
    final l10n = AppLocalizations.of(context);
    await widget.settingsController.unlockWithBiometrics(l10n.tr('unlock'));
  }

  void _submit() {
    final ok = widget.settingsController.unlockWithPin(_pinController.text);
    if (!ok) {
      setState(() => _hasError = true);
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.oledBlack,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 44,
                  color: AppColors.illustrationPencilCyan,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.tr('enter_pin'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: '••••',
                    errorText: _hasError ? l10n.tr('wrong_pin') : null,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: Text(l10n.tr('unlock')),
                  ),
                ),
                if (widget.settingsController.settings.biometricsEnabled) ...<Widget>[
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: _tryBiometric,
                    icon: const Icon(Icons.fingerprint_rounded),
                    label: Text(l10n.tr('biometrics')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
