import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api_exception.dart';
import '../../core/config.dart';
import '../../core/formatters.dart';
import '../../models/credencial.dart';
import '../../models/log_acesso.dart';
import '../../services/clipboard_service.dart';
import '../../services/credencial_service.dart';
import '../../widgets/conteudo_centralizado.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/estado_lista.dart';
import '../../widgets/feedback.dart';

/// Detalhe: revelar e copiar a senha, abrir o site, histórico de acesso, editar e excluir.
class CredencialDetalheScreen extends StatefulWidget {
  const CredencialDetalheScreen({super.key, required this.id});
  final int id;

  @override
  State<CredencialDetalheScreen> createState() => _CredencialDetalheScreenState();
}

class _CredencialDetalheScreenState extends State<CredencialDetalheScreen> {
  Credencial? _credencial;
  List<LogAcesso> _historico = [];
  String? _senha;
  String? _erro;
  bool _revelando = false;

  CredencialService get _service => context.read<CredencialService>();

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _erro = null);
    try {
      final credencial = await _service.buscar(widget.id);
      final historico = await _service.historico(widget.id);
      if (!mounted) return;
      setState(() {
        _credencial = credencial;
        _historico = historico;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagemCompleta);
    }
  }

  Future<String?> _obterSenha() async {
    if (_senha != null) return _senha;
    setState(() => _revelando = true);
    try {
      final r = await _service.revelar(widget.id);
      _historico = await _service.historico(widget.id); // RN09: "revelar" entra no histórico
      if (mounted) setState(() => _senha = r.senha);
      return r.senha;
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
      return null;
    } finally {
      if (mounted) setState(() => _revelando = false);
    }
  }

  Future<void> _alternarSenha() async {
    if (_senha != null) return setState(() => _senha = null);
    await _obterSenha();
  }

  Future<void> _copiar(String texto, {bool sensivel = false, required String mensagem}) async {
    await context.read<ClipboardService>().copiar(texto, sensivel: sensivel);
    if (mounted) context.mostrarMensagem(mensagem);
  }

  Future<void> _copiarSenha() async {
    final senha = await _obterSenha();
    if (senha == null || !mounted) return;
    setState(() => _senha = null); // copia sem deixar a senha na tela
    await _copiar(senha,
        sensivel: true,
        mensagem: 'Senha copiada. A área de transferência será limpa em ${AppConfig.limparClipboardApos.inSeconds}s');
  }

  Future<void> _abrirSite(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) context.mostrarMensagem('Não foi possível abrir o site');
  }

  Future<void> _editar() async {
    final salvou = await context.push<bool>('/credencial/${widget.id}/editar');
    if (salvou ?? false) {
      _senha = null;
      await _carregar();
    }
  }

  Future<void> _excluir() async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir credencial',
      mensagem: '"${_credencial!.titulo}" vai para a lixeira e pode ser restaurada em até 30 dias.',
      acao: 'Excluir',
      destrutiva: true,
    );
    if (!ok || !mounted) return;
    try {
      await _service.excluir(widget.id);
      if (!mounted) return;
      context.mostrarMensagem('Enviada para a lixeira');
      context.pop(true);
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _credencial;
    return Scaffold(
      appBar: AppBar(
        title: Text(c?.titulo ?? 'Credencial'),
        actions: [
          if (c != null) ...[
            IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: _editar),
            IconButton(tooltip: 'Excluir', icon: const Icon(Icons.delete_outline), onPressed: _excluir),
          ],
        ],
      ),
      body: switch ((c, _erro)) {
        (_, final String erro) => ErroCarregamento(mensagem: erro, onTentarDeNovo: _carregar),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (final Credencial c, _) => RefreshIndicator(onRefresh: _carregar, child: _conteudo(c)),
      },
    );
  }

  Widget _conteudo(Credencial c) {
    final tema = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        ConteudoCentralizado(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Column(
                  children: [
                    if (c.login != null && c.login!.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.person_outline),
                        title: const Text('Usuário'),
                        subtitle: Text(c.login!),
                        trailing: IconButton(
                          tooltip: 'Copiar usuário',
                          icon: const Icon(Icons.copy),
                          onPressed: () => _copiar(c.login!, mensagem: 'Usuário copiado'),
                        ),
                      ),
                    ListTile(
                      leading: const Icon(Icons.key_outlined),
                      title: const Text('Senha'),
                      subtitle: Text(
                        _senha ?? '••••••••••',
                        key: const Key('detalhe_senha'),
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: const Key('detalhe_revelar'),
                            tooltip: _senha == null ? 'Revelar' : 'Ocultar',
                            onPressed: _revelando ? null : _alternarSenha,
                            icon: Icon(_senha == null ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          ),
                          IconButton(
                            tooltip: 'Copiar senha',
                            onPressed: _revelando ? null : _copiarSenha,
                            icon: const Icon(Icons.copy),
                          ),
                        ],
                      ),
                    ),
                    if (c.url != null)
                      ListTile(
                        leading: const Icon(Icons.link),
                        title: const Text('Site'),
                        subtitle: Text(c.url!, maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          tooltip: 'Abrir site',
                          icon: const Icon(Icons.open_in_new),
                          onPressed: () => _abrirSite(c.url!),
                        ),
                      ),
                    ListTile(
                      leading: const Icon(Icons.folder_outlined),
                      title: const Text('Pasta'),
                      subtitle: Text(c.pasta?.nome ?? 'Sem pasta'),
                    ),
                    if (c.notas != null && c.notas!.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.notes),
                        title: const Text('Notas'),
                        subtitle: Text(c.notas!),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text('Histórico de acesso', style: tema.textTheme.titleMedium),
              ),
              Card(
                child: Column(
                  children: [
                    if (_historico.isEmpty) const ListTile(title: Text('Sem registros')),
                    for (final log in _historico)
                      ListTile(
                        dense: true,
                        leading: Icon(_iconeAcao(log.acao)),
                        title: Text(log.acao.descricao),
                        trailing: Text(Formatters.dataHora(log.criadoEm)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _iconeAcao(AcaoLog acao) => switch (acao) {
        AcaoLog.criar => Icons.add_circle_outline,
        AcaoLog.atualizar => Icons.edit_outlined,
        AcaoLog.revelar => Icons.visibility_outlined,
        AcaoLog.excluir => Icons.delete_outline,
        AcaoLog.restaurar => Icons.restore,
        AcaoLog.desconhecida => Icons.history,
      };
}
