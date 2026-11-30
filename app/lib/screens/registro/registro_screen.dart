import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/validators.dart';
import '../../state/sessao_state.dart';
import '../../widgets/campo_senha.dart';
import '../../widgets/conteudo_centralizado.dart';
import '../../widgets/feedback.dart';
import '../../widgets/logo_cabecalho.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    for (final c in [_nome, _email, _senha, _confirmacao]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await context.read<SessaoState>().registrar(_nome.text, _email.text, _senha.text);
      // o roteador leva para o cofre sozinho quando a sessão fica "logado"
    } on ApiException catch (e) {
      if (mounted) context.mostrarErro(e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar conta'),
        leading: BackButton(onPressed: () => context.go('/login')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConteudoCentralizado(
          larguraMaxima: 420,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LogoCabecalho(subtitulo: 'Depois do cadastro, ative a verificação em duas etapas para guardar senhas'),
                TextFormField(
                  key: const Key('registro_nome'),
                  controller: _nome,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Nome', prefixIcon: Icon(Icons.person_outline)),
                  validator: Validators.nome,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('registro_email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.mail_outline)),
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                CampoSenha(
                  key: const Key('registro_senha'),
                  controller: _senha,
                  helperText: 'Mínimo de 8 caracteres',
                  textInputAction: TextInputAction.next,
                  validator: Validators.senhaConta,
                ),
                const SizedBox(height: 16),
                CampoSenha(
                  key: const Key('registro_confirmacao'),
                  controller: _confirmacao,
                  rotulo: 'Confirme a senha',
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _cadastrar(),
                  validator: (v) => v != _senha.text ? 'As senhas não conferem' : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('registro_cadastrar'),
                  onPressed: _enviando ? null : _cadastrar,
                  child: _enviando
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Cadastrar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
