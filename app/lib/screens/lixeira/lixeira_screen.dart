import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/formatters.dart';
import '../../models/lixeira.dart';
import '../../state/lixeira_state.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/estado_lista.dart';
import '../../widgets/feedback.dart';

/// Lixeira: restaurar, excluir de vez ou esvaziar. Itens somem sozinhos após 30 dias (RN12).
class LixeiraScreen extends StatefulWidget {
  const LixeiraScreen({super.key});

  @override
  State<LixeiraScreen> createState() => _LixeiraScreenState();
}

class _LixeiraScreenState extends State<LixeiraScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<LixeiraState>().carregar());
  }

  Future<void> _restaurar(ItemLixeira item) async {
    try {
      final nome = await context.read<LixeiraState>().restaurar(item);
      if (!mounted) return;
      // RN13: pasta com nome repetido volta como "Nome (restaurada)"
      context.mostrarMensagem(nome == item.nome ? '"$nome" restaurada' : 'Restaurada como "$nome"');
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    }
  }

  Future<void> _excluirDeVez(ItemLixeira item) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir definitivamente',
      mensagem: '"${item.nome}" será apagada para sempre. Não dá para desfazer.',
      acao: 'Excluir',
      destrutiva: true,
    );
    if (!ok || !mounted) return;
    try {
      await context.read<LixeiraState>().excluirDeVez(item);
      if (mounted) context.mostrarMensagem('Excluída definitivamente');
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    }
  }

  Future<void> _esvaziar() async {
    final ok = await confirmar(
      context,
      titulo: 'Esvaziar lixeira',
      mensagem: 'Tudo o que está na lixeira será apagado para sempre.',
      acao: 'Esvaziar',
      destrutiva: true,
    );
    if (!ok || !mounted) return;
    try {
      await context.read<LixeiraState>().esvaziar();
      if (mounted) context.mostrarMensagem('Lixeira esvaziada');
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<LixeiraState>();
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Lixeira'),
        actions: [
          if (!estado.conteudo.vazia)
            TextButton.icon(onPressed: _esvaziar, icon: const Icon(Icons.delete_sweep), label: const Text('Esvaziar')),
        ],
      ),
      body: Column(
        children: [
          if (estado.carregando) const LinearProgressIndicator(),
          Expanded(child: _corpo(estado)),
        ],
      ),
    );
  }

  Widget _corpo(LixeiraState estado) {
    if (estado.erro != null && estado.conteudo.vazia) {
      return ErroCarregamento(mensagem: estado.erro!, onTentarDeNovo: estado.carregar);
    }
    if (!estado.carregou) return const SizedBox.shrink();
    final itens = estado.conteudo.itens;
    if (itens.isEmpty) {
      return EstadoVazio(
        icone: Icons.delete_outline,
        titulo: 'Lixeira vazia',
        mensagem: 'Itens excluídos ficam aqui por ${estado.conteudo.diasParaExpirar} dias.',
      );
    }
    return RefreshIndicator(
      onRefresh: estado.carregar,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Itens são apagados automaticamente ${estado.conteudo.diasParaExpirar} dias após a exclusão.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          for (final item in itens) _ItemLixeiraCard(item: item, onRestaurar: _restaurar, onExcluir: _excluirDeVez),
        ],
      ),
    );
  }
}

class _ItemLixeiraCard extends StatelessWidget {
  const _ItemLixeiraCard({required this.item, required this.onRestaurar, required this.onExcluir});

  final ItemLixeira item;
  final ValueChanged<ItemLixeira> onRestaurar;
  final ValueChanged<ItemLixeira> onExcluir;

  @override
  Widget build(BuildContext context) {
    // switch exaustivo sobre a classe selada
    final (icone, detalhe) = switch (item) {
      PastaExcluida(:final credenciais) => (
          Icons.folder_outlined,
          credenciais.isEmpty ? 'Pasta vazia' : 'Pasta com ${credenciais.length} senha(s)',
        ),
      CredencialExcluida(:final login, :final nomePasta) => (
          Icons.key_outlined,
          [login, if (nomePasta != null) 'em $nomePasta'].whereType<String>().join(' · '),
        ),
    };
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(icone),
            title: Text(item.nome),
            subtitle: Text([
              if (detalhe.isNotEmpty) detalhe,
              Formatters.diasRestantes(item.expiraEm),
            ].join('\n')),
            isThreeLine: detalhe.isNotEmpty,
          ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () => onExcluir(item), child: const Text('Excluir agora')),
              TextButton.icon(
                onPressed: () => onRestaurar(item),
                icon: const Icon(Icons.restore),
                label: const Text('Restaurar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
