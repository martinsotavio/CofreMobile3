import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/validators.dart';
import '../../services/usuario_service.dart';
import '../../state/sessao_state.dart';
import '../../widgets/campo_senha.dart';
import '../../widgets/feedback.dart';

Future<void> abrirEditarPerfil(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _EditarPerfilSheet(),
    );

/// Editar nome, e-mail e senha. Trocar e-mail ou senha pede a senha atual.
class _EditarPerfilSheet extends StatefulWidget {
  const _EditarPerfilSheet();

  @override
  State<_EditarPerfilSheet> createState() => _EditarPerfilSheetState();
}

class _EditarPerfilSheetState extends State<_EditarPerfilSheet> {
  final _form = GlobalKey<FormState>();
  late final _usuario = context.read<SessaoState>().usuario!;
  late final _nome = TextEditingController(text: _usuario.nome);
  late final _email = TextEditingController(text: _usuario.email);
  final _novaSenha = TextEditingController();
  final _senhaAtual = TextEditingController();
  bool _salvando = false;

  bool get _exigeSenhaAtual => _novaSenha.text.isNotEmpty || _email.text.trim() != _usuario.email;

  @override
  void initState() {
    super.initState();
    for (final c in [_email, _novaSenha]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_nome, _email, _novaSenha, _senhaAtual]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    final nome = _nome.text.trim();
    final email = _email.text.trim();
    if (nome == _usuario.nome && email == _usuario.email && _novaSenha.text.isEmpty) {
      return Navigator.pop(context);
    }
    setState(() => _salvando = true);
    final sessao = context.read<SessaoState>();
    try {
      final atualizado = await context.read<UsuarioService>().atualizar(
            nome: nome != _usuario.nome ? nome : null,
            email: email != _usuario.email ? email : null,
            senha: _novaSenha.text.isEmpty ? null : _novaSenha.text,
            senhaAtual: _exigeSenhaAtual ? _senhaAtual.text : null,
          );
      sessao.atualizarUsuario(atualizado);
      if (!mounted) return;
      context.mostrarMensagem('Perfil atualizado');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // sobe junto com o teclado
      padding: EdgeInsets.fromLTRB(24, 0, 24, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text('Editar perfil', style: Theme.of(context).textTheme.titleLarge),
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: Validators.nome,
              ),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'E-mail'),
                validator: Validators.email,
              ),
              CampoSenha(
                controller: _novaSenha,
                rotulo: 'Nova senha (opcional)',
                validator: (v) => (v == null || v.isEmpty) ? null : Validators.senhaConta(v),
              ),
              if (_exigeSenhaAtual)
                CampoSenha(
                  controller: _senhaAtual,
                  rotulo: 'Senha atual',
                  helperText: 'Necessária para trocar e-mail ou senha',
                  validator: (v) => Validators.obrigatorio(v, 'Senha atual'),
                ),
              FilledButton(onPressed: _salvando ? null : _salvar, child: const Text('Salvar')),
            ],
          ),
        ),
      ),
    );
  }
}
