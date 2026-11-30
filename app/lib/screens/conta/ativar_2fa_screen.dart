import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api_exception.dart';
import '../../core/validators.dart';
import '../../models/ativacao_2fa.dart';
import '../../services/auth_service.dart';
import '../../services/clipboard_service.dart';
import '../../state/sessao_state.dart';
import '../../widgets/conteudo_centralizado.dart';
import '../../widgets/estado_lista.dart';
import '../../widgets/feedback.dart';

/// Ativar 2FA (RN05). No celular não dá para escanear o QR da própria tela,
/// então também oferece abrir o app autenticador direto e copiar o segredo.
class Ativar2faScreen extends StatefulWidget {
  const Ativar2faScreen({super.key});

  @override
  State<Ativar2faScreen> createState() => _Ativar2faScreenState();
}

class _Ativar2faScreenState extends State<Ativar2faScreen> {
  final _form = GlobalKey<FormState>();
  final _codigo = TextEditingController();
  Ativacao2fa? _ativacao;
  String? _erro;
  bool _confirmando = false;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _iniciar() async {
    setState(() => _erro = null);
    try {
      final a = await context.read<AuthService>().iniciarAtivacao2fa();
      if (mounted) setState(() => _ativacao = a);
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagemCompleta);
    }
  }

  Future<void> _abrirAutenticador() async {
    final ok = await launchUrl(Uri.parse(_ativacao!.otpauthUrl), mode: LaunchMode.externalApplication)
        .catchError((_) => false);
    if (!ok && mounted) {
      context.mostrarMensagem('Nenhum app autenticador encontrado. Instale o Google Authenticator ou similar.');
    }
  }

  Future<void> _confirmar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _confirmando = true);
    final sessao = context.read<SessaoState>();
    try {
      await context.read<AuthService>().confirmar2fa(_codigo.text.trim());
      await sessao.recarregarUsuario();
      if (!mounted) return;
      context.mostrarMensagem('Verificação em duas etapas ativada!');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      _codigo.clear();
      if (mounted) context.mostrarErro(e);
    } finally {
      if (mounted) setState(() => _confirmando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verificação em duas etapas')),
      body: switch ((_ativacao, _erro)) {
        (_, final String erro) => ErroCarregamento(mensagem: erro, onTentarDeNovo: _iniciar),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (final Ativacao2fa a, _) => _conteudo(a),
      },
    );
  }

  Widget _conteudo(Ativacao2fa a) {
    final tema = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ConteudoCentralizado(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('1. Adicione a conta no app autenticador', style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              const Text('Use o Google Authenticator, Microsoft Authenticator, Aegis ou similar.'),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: _abrirAutenticador,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Abrir app autenticador'),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  title: const Text('Ou digite a chave'),
                  subtitle: SelectableText(a.segredoFormatado, style: const TextStyle(fontFamily: 'monospace')),
                  trailing: IconButton(
                    tooltip: 'Copiar chave',
                    icon: const Icon(Icons.copy),
                    onPressed: () async {
                      await context.read<ClipboardService>().copiar(a.segredo, sensivel: true);
                      if (mounted) context.mostrarMensagem('Chave copiada');
                    },
                  ),
                ),
              ),
              ExpansionTile(
                title: const Text('Mostrar QR code'),
                subtitle: const Text('Para escanear com outro aparelho'),
                children: [
                  Center(
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(8),
                      child: Image.memory(a.qrCodePng, width: 200, height: 200, gaplessPlayback: true),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
              const SizedBox(height: 24),
              Text('2. Digite o código gerado', style: tema.textTheme.titleMedium),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('2fa_codigo'),
                controller: _codigo,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                decoration: const InputDecoration(labelText: 'Código de 6 dígitos', prefixIcon: Icon(Icons.pin_outlined)),
                validator: Validators.codigo2fa,
                onFieldSubmitted: (_) => _confirmar(),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('2fa_confirmar'),
                onPressed: _confirmando ? null : _confirmar,
                child: const Text('Ativar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
