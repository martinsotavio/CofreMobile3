import 'package:material_ui/material_ui.dart';

/// Limita a largura em telas grandes (tablet/paisagem) para formulários não ficarem esticados.
class ConteudoCentralizado extends StatelessWidget {
  const ConteudoCentralizado({super.key, required this.child, this.larguraMaxima = 560});

  final Widget child;
  final double larguraMaxima;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: larguraMaxima), child: child),
      );
}
