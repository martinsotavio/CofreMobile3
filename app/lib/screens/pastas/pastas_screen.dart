import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/pasta.dart';
import '../../state/cofre_state.dart';
import '../../state/pastas_state.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/estado_lista.dart';
import '../../widgets/feedback.dart';

enum _AcaoPasta { renomear, excluir }

class PastasScreen extends StatefulWidget {
  const PastasScreen({super.key});

  @override
  State<PastasScreen> createState() => _PastasScreenState();
}

class _PastasScreenState extends State<PastasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<PastasState>().carregar());
  }

  /// Executa a ação e mostra o erro da API (ex.: nome repetido, RN10) num SnackBar.
  Future<void> _tentar(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      if (!mounted) return;
      context.mostrarMensagem(sucesso);
      context.read<CofreState>().carregar(); // filtros do cofre usam as pastas
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    }
  }

  Future<void> _criar() async {
    final nome = await pedirTexto(context, titulo: 'Nova pasta', rotulo: 'Nome', acao: 'Criar');
    if (nome == null || !mounted) return;
    await _tentar(() => context.read<PastasState>().criar(nome), 'Pasta "$nome" criada');
  }

  Future<void> _renomear(Pasta pasta) async {
    final nome = await pedirTexto(context, titulo: 'Renomear pasta', rotulo: 'Nome', inicial: pasta.nome);
    if (nome == null || nome == pasta.nome || !mounted) return;
    await _tentar(() => context.read<PastasState>().renomear(pasta, nome), 'Pasta renomeada');
  }

  Future<void> _excluir(Pasta pasta) async {
    final qtd = pasta.totalCredenciais;
    final ok = await confirmar(
      context,
      titulo: 'Excluir pasta',
      mensagem: qtd == 0
          ? 'A pasta "${pasta.nome}" vai para a lixeira.'
          : 'A pasta "${pasta.nome}" e as $qtd senha(s) dentro dela vão para a lixeira. '
              'Você pode restaurar tudo em até 30 dias.',
      acao: 'Excluir',
      destrutiva: true,
    );
    if (!ok || !mounted) return;
    await _tentar(() => context.read<PastasState>().excluir(pasta), 'Pasta enviada para a lixeira');
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<PastasState>();
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Pastas')),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_pastas', // abas vivas ao mesmo tempo: a tag padrão repetida quebra a animação
        key: const Key('pastas_nova'),
        tooltip: 'Nova pasta',
        onPressed: _criar,
        child: const Icon(Icons.create_new_folder_outlined),
      ),
      body: Column(
        children: [
          if (estado.carregando) const LinearProgressIndicator(),
          Expanded(child: _corpo(estado)),
        ],
      ),
    );
  }

  Widget _corpo(PastasState estado) {
    if (estado.erro != null && estado.itens.isEmpty) {
      return ErroCarregamento(mensagem: estado.erro!, onTentarDeNovo: estado.carregar);
    }
    if (!estado.carregou) return const SizedBox.shrink();
    if (estado.itens.isEmpty) {
      return const EstadoVazio(
        icone: Icons.folder_open,
        titulo: 'Nenhuma pasta',
        mensagem: 'Organize suas senhas em pastas como "Trabalho" ou "Bancos".',
      );
    }
    return RefreshIndicator(
      onRefresh: estado.carregar,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 96),
        itemCount: estado.itens.length,
        itemBuilder: (_, i) {
          final p = estado.itens[i];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(p.nome),
              subtitle: Text(p.totalCredenciais == 1 ? '1 senha' : '${p.totalCredenciais} senhas'),
              trailing: PopupMenuButton<_AcaoPasta>(
                onSelected: (a) => switch (a) {
                  _AcaoPasta.renomear => _renomear(p),
                  _AcaoPasta.excluir => _excluir(p),
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: _AcaoPasta.renomear, child: Text('Renomear')),
                  PopupMenuItem(value: _AcaoPasta.excluir, child: Text('Excluir')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
