import 'package:material_ui/material_ui.dart';

/// Mensagem centralizada para lista vazia.
class EstadoVazio extends StatelessWidget {
  const EstadoVazio({super.key, required this.icone, required this.titulo, this.mensagem, this.acao});

  final IconData icone;
  final String titulo;
  final String? mensagem;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: tema.colorScheme.outline),
            const SizedBox(height: 16),
            Text(titulo, style: tema.textTheme.titleMedium, textAlign: TextAlign.center),
            if (mensagem != null) ...[
              const SizedBox(height: 8),
              Text(mensagem!, style: tema.textTheme.bodyMedium, textAlign: TextAlign.center),
            ],
            if (acao != null) ...[const SizedBox(height: 16), acao!],
          ],
        ),
      ),
    );
  }
}

/// Erro de carregamento com botão de tentar de novo.
class ErroCarregamento extends StatelessWidget {
  const ErroCarregamento({super.key, required this.mensagem, required this.onTentarDeNovo});

  final String mensagem;
  final VoidCallback onTentarDeNovo;

  @override
  Widget build(BuildContext context) => EstadoVazio(
        icone: Icons.cloud_off,
        titulo: 'Não foi possível carregar',
        mensagem: mensagem,
        acao: OutlinedButton.icon(
          onPressed: onTentarDeNovo,
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar de novo'),
        ),
      );
}
