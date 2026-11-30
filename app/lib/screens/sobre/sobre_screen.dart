import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';

class SobreScreen extends StatelessWidget {
  const SobreScreen({super.key});

  static const _recursos = [
    (Icons.lock, 'Senhas cifradas com AES-256-GCM no servidor'),
    (Icons.verified_user, 'Verificação em duas etapas (TOTP)'),
    (Icons.fingerprint, 'Desbloqueio por biometria'),
    (Icons.content_paste_off, 'Área de transferência limpa 30s após copiar'),
    (Icons.history, 'Histórico de acesso de cada senha'),
    (Icons.delete_outline, 'Lixeira com 30 dias para restaurar'),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.shield_outlined, size: 72, color: tema.colorScheme.primary),
          const SizedBox(height: 12),
          Text('Cofre de Senhas', style: tema.textTheme.headlineSmall, textAlign: TextAlign.center),
          const Text('Versão 1.0.0', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          const Text(
            'Gerenciador de senhas mobile feito em Flutter para a disciplina Desenvolvimento Mobile III '
            '(UPF — Análise e Desenvolvimento de Sistemas). É o cliente mobile da API do Cofre de Senhas '
            'desenvolvida em Tópicos de Desenvolvimento 2.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                for (final (icone, texto) in _recursos) ListTile(leading: Icon(icone), title: Text(texto)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('API: ${AppConfig.apiUrl}', style: tema.textTheme.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('Autor: Otávio Martins', style: tema.textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
