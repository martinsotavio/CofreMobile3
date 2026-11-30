import 'package:material_ui/material_ui.dart';

class LogoCabecalho extends StatelessWidget {
  const LogoCabecalho({super.key, required this.subtitulo});
  final String subtitulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      children: [
        Icon(Icons.shield_outlined, size: 64, color: tema.colorScheme.primary),
        const SizedBox(height: 12),
        Text('Cofre de Senhas', style: tema.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(subtitulo, style: tema.textTheme.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: 32),
      ],
    );
  }
}
