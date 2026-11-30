import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';
import '../../services/biometria_service.dart';
import '../../services/usuario_service.dart';
import '../../state/preferencias_state.dart';
import '../../state/sessao_state.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/campo_senha.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/feedback.dart';
import 'editar_perfil_sheet.dart';

/// Conta: perfil, 2FA, preferências do aparelho (biometria, tema) e exclusão da conta.
class ContaScreen extends StatelessWidget {
  const ContaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sessao = context.watch<SessaoState>();
    final prefs = context.watch<PreferenciasState>();
    final usuario = sessao.usuario;
    if (usuario == null) return const SizedBox.shrink();
    final tema = Theme.of(context);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Conta')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(radius: 28, child: Text(usuario.iniciais)),
              title: Text(usuario.nome, style: tema.textTheme.titleMedium),
              subtitle: Text(usuario.email),
              trailing: IconButton(
                tooltip: 'Editar perfil',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => abrirEditarPerfil(context),
              ),
            ),
          ),
          const _Secao('Segurança'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    usuario.totpAtivo ? Icons.verified_user : Icons.shield_outlined,
                    color: usuario.totpAtivo ? Colors.green : tema.colorScheme.error,
                  ),
                  title: const Text('Verificação em duas etapas'),
                  subtitle: Text(usuario.totpAtivo ? 'Ativa' : 'Desativada: ative para guardar senhas'),
                  trailing: usuario.totpAtivo
                      ? TextButton(onPressed: () => _desativar2fa(context), child: const Text('Desativar'))
                      : FilledButton(onPressed: () => context.push('/2fa'), child: const Text('Ativar')),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint),
                  title: const Text('Desbloquear com biometria'),
                  subtitle: const Text('Pede digital ou rosto ao abrir o app'),
                  value: prefs.biometriaAtiva,
                  onChanged: (v) => _alternarBiometria(context, v),
                ),
              ],
            ),
          ),
          const _Secao('Aparência'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Claro')),
                  ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('Sistema')),
                  ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Escuro')),
                ],
                selected: {prefs.tema},
                onSelectionChanged: (s) => prefs.definirTema(s.first),
              ),
            ),
          ),
          const _Secao('Sessão'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Sair'),
                  onTap: () async {
                    if (await confirmar(context, titulo: 'Sair', mensagem: 'Deseja sair da sua conta?', acao: 'Sair')) {
                      await sessao.sair();
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete_forever, color: tema.colorScheme.error),
                  title: Text('Excluir conta', style: TextStyle(color: tema.colorScheme.error)),
                  onTap: () => _excluirConta(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _alternarBiometria(BuildContext context, bool ativar) async {
    final prefs = context.read<PreferenciasState>();
    if (!ativar) return prefs.definirBiometria(false);
    final biometria = context.read<BiometriaService>();
    if (!await biometria.disponivel()) {
      if (context.mounted) context.mostrarMensagem('Configure uma digital, rosto ou PIN no aparelho primeiro.');
      return;
    }
    // confirma que funciona antes de ligar, senão o usuário ficaria trancado
    if (await biometria.autenticar('Confirme para ativar o desbloqueio por biometria')) {
      await prefs.definirBiometria(true);
      if (context.mounted) context.mostrarMensagem('Desbloqueio por biometria ativado');
    }
  }

  Future<void> _desativar2fa(BuildContext context) async {
    final dados = await showDialog<({String senha, String codigo})>(
      context: context,
      builder: (_) => const _Desativar2faDialog(),
    );
    if (dados == null || !context.mounted) return;
    try {
      await context.read<AuthService>().desativar2fa(senha: dados.senha, codigo: dados.codigo);
      if (!context.mounted) return;
      await context.read<SessaoState>().recarregarUsuario();
      if (context.mounted) context.mostrarMensagem('Verificação em duas etapas desativada');
    } on ApiException catch (e) {
      if (context.mounted) context.mostrarErro(e);
    }
  }

  Future<void> _excluirConta(BuildContext context) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir conta',
      mensagem: 'Sua conta, pastas e senhas serão apagadas para sempre. Esta ação não pode ser desfeita.',
      acao: 'Excluir conta',
      destrutiva: true,
    );
    if (!ok || !context.mounted) return;
    final sessao = context.read<SessaoState>();
    try {
      await context.read<UsuarioService>().excluirConta();
      await sessao.sair();
    } on ApiException catch (e) {
      if (context.mounted) context.mostrarErro(e);
    }
  }
}

class _Secao extends StatelessWidget {
  const _Secao(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(titulo, style: Theme.of(context).textTheme.titleSmall),
      );
}

/// RN06: desativar 2FA exige a senha e um código válido.
class _Desativar2faDialog extends StatefulWidget {
  const _Desativar2faDialog();

  @override
  State<_Desativar2faDialog> createState() => _Desativar2faDialogState();
}

class _Desativar2faDialogState extends State<_Desativar2faDialog> {
  final _form = GlobalKey<FormState>();
  final _senha = TextEditingController();
  final _codigo = TextEditingController();

  @override
  void dispose() {
    _senha.dispose();
    _codigo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Desativar 2FA'),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Sem a verificação em duas etapas você não poderá adicionar novas senhas.'),
              const SizedBox(height: 16),
              CampoSenha(controller: _senha, validator: (v) => Validators.obrigatorio(v, 'Senha')),
              const SizedBox(height: 12),
              TextFormField(
                controller: _codigo,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                decoration: const InputDecoration(labelText: 'Código do autenticador'),
                validator: Validators.codigo2fa,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (_form.currentState!.validate()) {
                Navigator.pop(context, (senha: _senha.text, codigo: _codigo.text.trim()));
              }
            },
            child: const Text('Desativar'),
          ),
        ],
      );
}
