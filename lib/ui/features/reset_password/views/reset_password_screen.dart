import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:auth/ui/core/widgets/app_widgets.dart';
import 'package:auth/ui/features/reset_password/view_models/reset_password_view_model.dart';

/// Step 3 of the recovery journey: set and confirm a new password.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  // Pre-filled so the meter and rules render in screenshots.
  final _password = TextEditingController(text: 'Aurora#88');
  final _confirm = TextEditingController(text: 'Aurora#88');

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ResetPasswordViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: ResponsiveFormShell(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                const AuthHeader(
                  icon: Icons.password_rounded,
                  title: 'Criar nova senha',
                  subtitle:
                      'Sua nova senha precisa ser diferente das anteriores.',
                ),
                const SizedBox(height: 36),
                PasswordField(
                  controller: _password,
                  label: 'Nova senha',
                  onChanged: vm.updatePassword,
                ),
                const SizedBox(height: 16),
                PasswordStrengthMeter(strength: vm.strength),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _confirm,
                  label: 'Confirmar senha',
                  onChanged: vm.updateConfirm,
                ),
                const SizedBox(height: 8),
                if (_confirm.text.isNotEmpty && !vm.passwordsMatch)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'As senhas não coincidem.',
                      style: text.bodySmall?.copyWith(color: scheme.error),
                    ),
                  ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sua senha deve conter:',
                        style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      RuleTile(label: 'Pelo menos 8 caracteres', met: vm.hasMinLength),
                      RuleTile(label: 'Uma letra maiúscula', met: vm.hasUpper),
                      RuleTile(label: 'Um número', met: vm.hasNumber),
                      RuleTile(label: 'Um caractere especial', met: vm.hasSpecial),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: vm.canSubmit
                      ? () async {
                          final ok = await vm.submit();
                          if (ok && context.mounted) {
                            context.push('/success?type=password');
                          }
                        }
                      : null,
                  child: vm.isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Text('Redefinir senha'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
