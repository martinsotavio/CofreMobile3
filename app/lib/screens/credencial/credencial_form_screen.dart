import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/validators.dart';
import '../../models/credencial.dart';
import '../../models/pasta.dart';
import '../../services/credencial_service.dart';
import '../../services/pasta_service.dart';
import '../../widgets/campo_senha.dart';
import '../../widgets/conteudo_centralizado.dart';
import '../../widgets/estado_lista.dart';
import '../../widgets/feedback.dart';
import 'gerador_senha_sheet.dart';

/// Criar (sem [id]) ou editar (com [id]) uma credencial. Fecha devolvendo `true` se salvou.
class CredencialFormScreen extends StatefulWidget {
  const CredencialFormScreen({super.key, this.id});
  final int? id;

  bool get editando => id != null;

  @override
  State<CredencialFormScreen> createState() => _CredencialFormScreenState();
}

class _CredencialFormScreenState extends State<CredencialFormScreen> {
  final _form = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _url = TextEditingController();
  final _login = TextEditingController();
  final _senha = TextEditingController();
  final _notas = TextEditingController();
  int? _pastaId;
  List<Pasta> _pastas = [];
  bool _carregando = true;
  bool _salvando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    for (final c in [_titulo, _url, _login, _senha, _notas]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      _pastas = await context.read<PastaService>().listar();
      if (widget.editando && mounted) {
        final c = await context.read<CredencialService>().buscar(widget.id!);
        _titulo.text = c.titulo;
        _url.text = c.url ?? '';
        _login.text = c.login ?? '';
        _notas.text = c.notas ?? '';
        _pastaId = c.pastaId;
      }
    } on ApiException catch (e) {
      _erro = e.mensagemCompleta;
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _gerarSenha() async {
    final senha = await abrirGeradorSenha(context);
    if (senha != null) _senha.text = senha;
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _salvando = true);
    final dados = CredencialInput(
      titulo: _titulo.text,
      url: _url.text,
      login: _login.text,
      senha: _senha.text.isEmpty ? null : _senha.text,
      notas: _notas.text,
      pastaId: _pastaId,
    );
    final service = context.read<CredencialService>();
    try {
      widget.editando ? await service.atualizar(widget.id!, dados) : await service.criar(dados);
      if (!mounted) return;
      context.mostrarMensagem(widget.editando ? 'Credencial atualizada' : 'Senha guardada no cofre');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editando ? 'Editar credencial' : 'Nova senha'),
        actions: [
          TextButton(
            key: const Key('form_salvar'),
            onPressed: _carregando || _salvando ? null : _salvar,
            child: const Text('Salvar'),
          ),
        ],
      ),
      body: switch ((_carregando, _erro)) {
        (true, _) => const Center(child: CircularProgressIndicator()),
        (false, final String erro) => ErroCarregamento(mensagem: erro, onTentarDeNovo: _carregar),
        _ => _formulario(),
      },
    );
  }

  Widget _formulario() => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConteudoCentralizado(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                TextFormField(
                  key: const Key('form_titulo'),
                  controller: _titulo,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 100,
                  decoration: const InputDecoration(labelText: 'Título *', hintText: 'Ex.: E-mail pessoal'),
                  validator: (v) => Validators.obrigatorio(v, 'Título'),
                ),
                TextFormField(
                  key: const Key('form_url'),
                  controller: _url,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(labelText: 'Site', hintText: 'https://...', prefixIcon: Icon(Icons.link)),
                  validator: Validators.urlOpcional,
                ),
                TextFormField(
                  key: const Key('form_login'),
                  controller: _login,
                  decoration: const InputDecoration(labelText: 'Usuário ou e-mail', prefixIcon: Icon(Icons.person_outline)),
                ),
                CampoSenha(
                  key: const Key('form_senha'),
                  controller: _senha,
                  rotulo: widget.editando ? 'Nova senha' : 'Senha *',
                  helperText: widget.editando ? 'Deixe em branco para manter a senha atual' : null,
                  validator: (v) => !widget.editando ? Validators.obrigatorio(v, 'Senha') : null,
                  sufixoExtra: IconButton(
                    tooltip: 'Gerar senha',
                    icon: const Icon(Icons.auto_awesome),
                    onPressed: _gerarSenha,
                  ),
                ),
                DropdownButtonFormField<int?>(
                  initialValue: _pastaId,
                  decoration: const InputDecoration(labelText: 'Pasta', prefixIcon: Icon(Icons.folder_outlined)),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Sem pasta')),
                    for (final p in _pastas) DropdownMenuItem(value: p.id, child: Text(p.nome)),
                  ],
                  onChanged: (v) => setState(() => _pastaId = v),
                ),
                TextFormField(
                  controller: _notas,
                  maxLines: 4,
                  maxLength: 2000,
                  decoration: const InputDecoration(labelText: 'Notas', alignLabelWithHint: true),
                ),
              ],
            ),
          ),
        ),
      );
}
