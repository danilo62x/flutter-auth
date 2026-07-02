import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:auth/ui/core/widgets/app_widgets.dart';
import 'package:auth/ui/features/forgot_password/view_models/forgot_password_view_model.dart';

/// Step 1 of the recovery journey: collect the account e-mail.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController(text: 'ana.souza@email.com');

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ForgotPasswordViewModel>();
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
                  icon: Icons.lock_reset_rounded,
                  title: 'Esqueceu a senha?',
                  subtitle:
                      'Sem problemas. Informe o e-mail da conta e enviaremos '
                      'um código de verificação.',
                ),
                const SizedBox(height: 36),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 20, color: scheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'O código expira em 10 minutos. Verifique também a '
                          'pasta de spam.',
                          style: text.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                if (vm.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      vm.error!,
                      style: text.bodySmall?.copyWith(color: scheme.error),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: vm.isLoading
                      ? null
                      : () async {
                          final ok = await vm.submit(_email.text);
                          if (ok && context.mounted) {
                            context.push('/otp?flow=reset');
                          }
                        },
                  icon: const Icon(Icons.send_rounded, size: 20),
                  label: const Text('Enviar código'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Voltar para o login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
