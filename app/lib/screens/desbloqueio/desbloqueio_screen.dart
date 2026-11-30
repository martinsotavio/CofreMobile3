import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/sessao_state.dart';

/// Tela de bloqueio: pede digital/rosto (ou PIN do aparelho) antes de mostrar o cofre.
class DesbloqueioScreen extends StatefulWidget {
  const DesbloqueioScreen({super.key});

  @override
  State<DesbloqueioScreen> createState() => _DesbloqueioScreenState();
}

class _DesbloqueioScreenState extends State<DesbloqueioScreen> {
  bool _autenticando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _desbloquear());
  }

  Future<void> _desbloquear() async {
    if (_autenticando) return;
    setState(() => _autenticando = true);
    await context.read<SessaoState>().desbloquear();
    if (mounted) setState(() => _autenticando = false);
  }

  @override
  Widget build(BuildContext context) {
    final sessao = context.read<SessaoState>();
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.fingerprint, size: 96, color: tema.colorScheme.primary),
                const SizedBox(height: 16),
                Text('Cofre bloqueado', style: tema.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('Olá, ${sessao.usuario?.nome.split(' ').first ?? ''}. Confirme sua identidade para continuar.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: _autenticando ? null : _desbloquear,
                  icon: const Icon(Icons.lock_open),
                  label: const Text('Desbloquear'),
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: sessao.sair, child: const Text('Entrar com outra conta')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
