import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/pasta.dart';
import '../../state/cofre_state.dart';
import '../../state/sessao_state.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/estado_lista.dart';
import 'credencial_card.dart';

/// Aba principal: lista das senhas, com busca e filtro por pasta.
class CofreScreen extends StatefulWidget {
  const CofreScreen({super.key});

  @override
  State<CofreScreen> createState() => _CofreScreenState();
}

class _CofreScreenState extends State<CofreScreen> {
  final _busca = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<CofreState>().carregar());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _busca.dispose();
    super.dispose();
  }

  /// Espera o usuário parar de digitar (400 ms) antes de chamar a API.
  void _aoDigitar(String texto) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => context.read<CofreState>().buscar(texto));
  }

  Future<void> _novaSenha() async {
    // RN07: só adiciona senha com 2FA ativo
    if (!context.read<SessaoState>().totpAtivo) {
      final ativar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.security),
          title: const Text('Ative a verificação em duas etapas'),
          content: const Text(
            'Para proteger o seu cofre, só é possível adicionar senhas depois de ativar a '
            'verificação em duas etapas (2FA) com um app autenticador.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Agora não')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ativar 2FA')),
          ],
        ),
      );
      if ((ativar ?? false) && mounted) context.push('/2fa');
      return;
    }
    final criou = await context.push<bool>('/credencial/nova');
    if ((criou ?? false) && mounted) context.read<CofreState>().carregar();
  }

  @override
  Widget build(BuildContext context) {
    final cofre = context.watch<CofreState>();
    final semTotp = !context.select<SessaoState, bool>((s) => s.totpAtivo);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Cofre'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: SearchBar(
              controller: _busca,
              hintText: 'Buscar pelo título',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: _aoDigitar,
              trailing: [
                if (_busca.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Limpar',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _busca.clear();
                      context.read<CofreState>().buscar('');
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_cofre', // abas vivas ao mesmo tempo: a tag padrão repetida quebra a animação
        key: const Key('cofre_nova'),
        onPressed: _novaSenha,
        icon: Icon(semTotp ? Icons.lock_outline : Icons.add),
        label: const Text('Nova senha'),
      ),
      body: Column(
        children: [
          if (semTotp) const _AvisoSemTotp(),
          if (cofre.pastas.isNotEmpty) _FiltroPastas(pastas: cofre.pastas, selecionada: cofre.filtroPasta),
          if (cofre.carregando) const LinearProgressIndicator(),
          Expanded(child: _lista(cofre)),
        ],
      ),
    );
  }

  Widget _lista(CofreState cofre) {
    if (cofre.erro != null && cofre.itens.isEmpty) {
      return ErroCarregamento(mensagem: cofre.erro!, onTentarDeNovo: cofre.carregar);
    }
    if (!cofre.carregou) return const SizedBox.shrink();
    if (cofre.itens.isEmpty) {
      final filtrando = cofre.busca.isNotEmpty || cofre.filtroPasta != null;
      return RefreshIndicator(
        onRefresh: cofre.carregar,
        child: ListView(children: [
          const SizedBox(height: 80),
          EstadoVazio(
            icone: filtrando ? Icons.search_off : Icons.lock_outline,
            titulo: filtrando ? 'Nenhuma senha encontrada' : 'Seu cofre está vazio',
            mensagem: filtrando ? 'Tente outro termo ou pasta.' : 'Toque em "Nova senha" para guardar a primeira.',
          ),
        ]),
      );
    }
    return RefreshIndicator(
      onRefresh: cofre.carregar,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 96),
        itemCount: cofre.itens.length,
        itemBuilder: (context, i) => CredencialCard(
          credencial: cofre.itens[i],
          onTap: () async {
            await context.push('/credencial/${cofre.itens[i].id}');
            if (context.mounted) context.read<CofreState>().carregar();
          },
        ),
      ),
    );
  }
}

class _AvisoSemTotp extends StatelessWidget {
  const _AvisoSemTotp();

  @override
  Widget build(BuildContext context) => MaterialBanner(
        leading: const Icon(Icons.shield_outlined),
        content: const Text('Ative a verificação em duas etapas para começar a guardar senhas.'),
        actions: [TextButton(onPressed: () => context.push('/2fa'), child: const Text('Ativar'))],
      );
}

class _FiltroPastas extends StatelessWidget {
  const _FiltroPastas({required this.pastas, required this.selecionada});
  final List<Pasta> pastas;
  final Pasta? selecionada;

  @override
  Widget build(BuildContext context) {
    final cofre = context.read<CofreState>();
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          ChoiceChip(
            label: const Text('Todas'),
            selected: selecionada == null,
            onSelected: (_) => cofre.filtrarPorPasta(null),
          ),
          for (final p in pastas) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: const Icon(Icons.folder_outlined, size: 18),
              label: Text('${p.nome} (${p.totalCredenciais})'),
              selected: selecionada == p,
              onSelected: (_) => cofre.filtrarPorPasta(selecionada == p ? null : p),
            ),
          ],
        ],
      ),
    );
  }
}
