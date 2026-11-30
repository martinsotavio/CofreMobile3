import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/cofre_state.dart';
import '../../state/lixeira_state.dart';
import '../../state/pastas_state.dart';
import '../../state/sessao_state.dart';

/// Esqueleto das abas principais. Layout responsivo:
/// celular em pé -> BottomNavigationBar; tela larga (tablet/paisagem) -> NavigationRail.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const _destinos = [
    (icone: Icons.lock_outline, selecionado: Icons.lock, rotulo: 'Cofre'),
    (icone: Icons.folder_outlined, selecionado: Icons.folder, rotulo: 'Pastas'),
    (icone: Icons.delete_outline, selecionado: Icons.delete, rotulo: 'Lixeira'),
    (icone: Icons.person_outline, selecionado: Icons.person, rotulo: 'Conta'),
  ];

  void _irPara(BuildContext context, int indice) {
    shell.goBranch(indice, initialLocation: indice == shell.currentIndex);
    recarregarAba(context, indice);
  }

  /// Rotas das abas, na ordem dos destinos (o menu lateral usa para achar o índice).
  static const rotas = ['/cofre', '/pastas', '/lixeira', '/conta'];

  /// Recarrega a aba ao entrar: outra aba pode ter mudado os dados (ex.: restaurar da lixeira).
  /// As abas ficam vivas no IndexedStack, então sem isso mostrariam dados antigos.
  static void recarregarAba(BuildContext context, int indice) {
    switch (indice) {
      case 0:
        context.read<CofreState>().carregar();
      case 1:
        context.read<PastasState>().carregar();
      case 2:
        context.read<LixeiraState>().carregar();
      case 3:
        context.read<SessaoState>().recarregarUsuario().ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 640) {
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: (i) => _irPara(context, i),
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Icon(Icons.shield_outlined, color: Theme.of(context).colorScheme.primary, size: 32),
                ),
                destinations: [
                  for (final d in _destinos)
                    NavigationRailDestination(
                      icon: Icon(d.icone),
                      selectedIcon: Icon(d.selecionado),
                      label: Text(d.rotulo),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: shell),
            ],
          ),
        );
      }
      return Scaffold(
        body: shell,
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: shell.currentIndex,
          onTap: (i) => _irPara(context, i),
          items: [
            for (final d in _destinos)
              BottomNavigationBarItem(icon: Icon(d.icone), activeIcon: Icon(d.selecionado), label: d.rotulo),
          ],
        ),
      );
    });
  }
}
