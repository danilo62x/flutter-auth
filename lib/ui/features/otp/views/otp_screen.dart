import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:auth/ui/core/widgets/app_widgets.dart';
import 'package:auth/ui/features/otp/view_models/otp_view_model.dart';

/// Step 2: enter the code sent by e-mail. Shared by both journeys; [flow]
/// decides where a valid code leads (`signup` -> profile, else -> new password).
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, this.flow = 'reset'});

  final String flow;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _length = 5;
  // Pre-filled so the code boxes render content in screenshots.
  static const List<String> _seed = ['1', '2', '3', '4', '5'];

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _nodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      _length,
      (i) => TextEditingController(text: _seed[i]),
    );
    _nodes = List.generate(_length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _onChanged(int index, String value) {
    if (value.isNotEmpty && index < _length - 1) {
      _nodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _nodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OtpViewModel>();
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
                  icon: Icons.mark_email_read_outlined,
                  title: 'Verifique seu e-mail',
                  subtitle:
                      'Enviamos um código de 5 dígitos para ana.souza@email.com.',
                ),
                const SizedBox(height: 36),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List<Widget>.generate(_length, (i) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i == _length - 1 ? 0 : 10),
                        child: _OtpBox(
                          controller: _controllers[i],
                          focusNode: _nodes[i],
                          onChanged: (v) => _onChanged(i, v),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Não recebeu? ',
                      style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    if (vm.canResend)
                      GestureDetector(
                        onTap: vm.resend,
                        child: Text(
                          'Reenviar código',
                          style: text.bodyMedium?.copyWith(
                              color: scheme.primary, fontWeight: FontWeight.w800),
                        ),
                      )
                    else
                      Text(
                        'Reenviar em ${vm.formatted}',
                        style: text.bodyMedium?.copyWith(
                            color: scheme.onSurface, fontWeight: FontWeight.w700),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: vm.isVerifying
                      ? null
                      : () async {
                          final ok = await vm.verify(_code);
                          if (!ok || !context.mounted) return;
                          if (widget.flow == 'signup') {
                            context.push('/complete-profile');
                          } else {
                            context.push('/reset-password');
                          }
                        },
                  child: vm.isVerifying
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Text('Confirmar'),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Verificação em duas etapas ativada',
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final filled = controller.text.isNotEmpty;
    return AspectRatio(
      aspectRatio: 0.82,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: filled ? scheme.primary : scheme.outlineVariant,
            width: filled ? 2 : 1,
          ),
        ),
        child: Center(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            decoration: const InputDecoration(
              counterText: '',
              border: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ),
    );
  }
}
