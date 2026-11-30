import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../services/gerador_service.dart';
import '../../widgets/feedback.dart';

/// Bottom sheet do gerador de senha (RN14: 8 a 128 caracteres).
/// Devolve a senha escolhida ou `null` se fechar.
Future<String?> abrirGeradorSenha(BuildContext context) => showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _GeradorSenhaSheet(),
    );

class _GeradorSenhaSheet extends StatefulWidget {
  const _GeradorSenhaSheet();

  @override
  State<_GeradorSenhaSheet> createState() => _GeradorSenhaSheetState();
}

class _GeradorSenhaSheetState extends State<_GeradorSenhaSheet> {
  OpcoesGerador _op = opcoesGeradorPadrao;
  String? _senha;
  bool _gerando = false;

  @override
  void initState() {
    super.initState();
    _gerar();
  }

  Future<void> _gerar() async {
    setState(() => _gerando = true);
    try {
      final senha = await context.read<GeradorService>().gerar(_op);
      if (mounted) setState(() => _senha = senha);
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    } finally {
      if (mounted) setState(() => _gerando = false);
    }
  }

  void _mudar(OpcoesGerador op) {
    setState(() => _op = op);
    _gerar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final (:tamanho, :maiusculas, :numeros, :simbolos) = _op;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Gerar senha', style: tema.textTheme.titleLarge),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tema.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      _senha ?? '…',
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Gerar outra',
                    onPressed: _gerando ? null : _gerar,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Tamanho: $tamanho'),
            Slider(
              value: tamanho.toDouble(),
              min: 8,
              max: 64,
              divisions: 56,
              label: '$tamanho',
              onChanged: (v) => setState(() => _op = (tamanho: v.round(), maiusculas: maiusculas, numeros: numeros, simbolos: simbolos)),
              onChangeEnd: (_) => _gerar(),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Letras maiúsculas (A-Z)'),
              value: maiusculas,
              onChanged: (v) => _mudar((tamanho: tamanho, maiusculas: v, numeros: numeros, simbolos: simbolos)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Números (0-9)'),
              value: numeros,
              onChanged: (v) => _mudar((tamanho: tamanho, maiusculas: maiusculas, numeros: v, simbolos: simbolos)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Símbolos (!@#…)'),
              value: simbolos,
              onChanged: (v) => _mudar((tamanho: tamanho, maiusculas: maiusculas, numeros: numeros, simbolos: v)),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _senha == null || _gerando ? null : () => Navigator.pop(context, _senha),
              icon: const Icon(Icons.check),
              label: const Text('Usar esta senha'),
            ),
          ],
        ),
      ),
    );
  }
}
