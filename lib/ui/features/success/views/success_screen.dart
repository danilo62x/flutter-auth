import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:auth/ui/core/widgets/app_widgets.dart';

/// Terminal confirmation screen. [type] switches the copy between the two
/// journeys: `account` (created) and `password` (changed).
class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, this.type = 'account'});

  final String type;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isPassword = type == 'password';

    final title = isPassword ? 'Senha alterada!' : 'Conta criada!';
    final subtitle = isPassword
        ? 'Sua senha foi redefinida com sucesso. Já pode entrar com a nova senha.'
        : 'Tudo pronto. Sua conta está ativa e pronta para uso.';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 148,
                      height: 148,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primary.withValues(alpha: 0.08),
                      ),
                      child: Center(
                        child: Container(
                          width: 108,
                          height: 108,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.primary.withValues(alpha: 0.14),
                          ),
                          child: const Center(
                            child: BrandMark(size: 84, icon: Icons.check_rounded),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge
                        ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shield_outlined, color: scheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isPassword
                                ? 'Encerramos as outras sessões por segurança.'
                                : 'Enviamos um e-mail de boas-vindas para você.',
                            style: text.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Continuar'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Ir para o login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
