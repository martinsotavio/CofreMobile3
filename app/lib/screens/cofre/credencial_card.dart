import 'package:material_ui/material_ui.dart';

import '../../models/credencial.dart';

class CredencialCard extends StatelessWidget {
  const CredencialCard({super.key, required this.credencial, required this.onTap});
  final Credencial credencial;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final letra = credencial.titulo.isEmpty ? '?' : credencial.titulo[0].toUpperCase();
    final subtitulo = [credencial.login, Uri.tryParse(credencial.url ?? '')?.host]
        .where((s) => s != null && s.isNotEmpty)
        .join(' · ');
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: cores.primaryContainer,
          foregroundColor: cores.onPrimaryContainer,
          child: Text(letra),
        ),
        title: Text(credencial.titulo, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: subtitulo.isEmpty ? null : Text(subtitulo, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: credencial.pasta == null
            ? const Icon(Icons.chevron_right)
            : Chip(
                label: Text(credencial.pasta!.nome),
                visualDensity: VisualDensity.compact,
                avatar: const Icon(Icons.folder_outlined, size: 16),
              ),
      ),
    );
  }
}
