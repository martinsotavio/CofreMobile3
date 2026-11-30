import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';
import '../../state/sessao_state.dart';
import '../../widgets/campo_senha.dart';
import '../../widgets/conteudo_centralizado.dart';
import '../../widgets/feedback.dart';
import '../../widgets/logo_cabecalho.dart';

/// Login em duas etapas: e-mail e senha; se a conta tiver 2FA, aparece o campo do código (RN04).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _codigo = TextEditingController();
  bool _pedirCodigo = false;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    // mostra "sessão expirada" etc. depois do primeiro frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final aviso = context.read<SessaoState>().consumirAviso();
      if (aviso != null && mounted) context.mostrarMensagem(aviso);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      final resultado = await context.read<SessaoState>().login(
            _email.text,
            _senha.text,
            codigo: _pedirCodigo ? _codigo.text.trim() : null,
          );
      if (resultado is Precisa2fa && mounted) {
        setState(() => _pedirCodigo = true);
        context.mostrarMensagem('Digite o código do seu app autenticador');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.codigo == 'TOTP_INVALID') _codigo.clear();
      context.mostrarErro(e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _voltarEtapa() => setState(() {
        _pedirCodigo = false;
        _codigo.clear();
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConteudoCentralizado(
            larguraMaxima: 420,
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    const LogoCabecalho(subtitulo: 'Suas senhas cifradas, no seu bolso'),
                    TextFormField(
                      key: const Key('login_email'),
                      controller: _email,
                      enabled: !_pedirCodigo,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.mail_outline)),
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 16),
                    if (!_pedirCodigo)
                      CampoSenha(
                        key: const Key('login_senha'),
                        controller: _senha,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _entrar(),
                        validator: (v) => Validators.obrigatorio(v, 'Senha'),
                      ),
                    if (_pedirCodigo) ...[
                      TextFormField(
                        key: const Key('login_codigo'),
                        controller: _codigo,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _entrar(),
                        decoration: const InputDecoration(
                          labelText: 'Código de verificação',
                          helperText: '6 dígitos do app autenticador',
                          prefixIcon: Icon(Icons.pin_outlined),
                        ),
                        validator: Validators.codigo2fa,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _enviando ? null : _voltarEtapa,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Usar outra conta'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const Key('login_entrar'),
                      onPressed: _enviando ? null : _entrar,
                      child: _enviando
                          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(_pedirCodigo ? 'Verificar' : 'Entrar'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _enviando ? null : () => context.go('/registro'),
                      child: const Text('Não tem conta? Cadastre-se'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
