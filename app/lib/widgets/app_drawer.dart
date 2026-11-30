import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/home/home_shell.dart';
import '../state/sessao_state.dart';
import 'dialogos.dart';

/// Menu lateral: dados da conta, atalhos e sair.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<SessaoState>().usuario;
    void ir(String rota) {
      // recarrega antes de fechar o drawer (depois o context dele está saindo da árvore)
      HomeShell.recarregarAba(context, HomeShell.rotas.indexOf(rota));
      Navigator.pop(context);
      context.go(rota);
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(usuario?.nome ?? ''),
            accountEmail: Text(usuario?.email ?? ''),
            currentAccountPicture: CircleAvatar(child: Text(usuario?.iniciais ?? '?')),
          ),
          ListTile(leading: const Icon(Icons.lock_outline), title: const Text('Cofre'), onTap: () => ir('/cofre')),
          ListTile(leading: const Icon(Icons.folder_outlined), title: const Text('Pastas'), onTap: () => ir('/pastas')),
          ListTile(leading: const Icon(Icons.delete_outline), title: const Text('Lixeira'), onTap: () => ir('/lixeira')),
          ListTile(leading: const Icon(Icons.person_outline), title: const Text('Conta'), onTap: () => ir('/conta')),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Sobre'),
            onTap: () {
              Navigator.pop(context);
              context.push('/sobre');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sair'),
            onTap: () async {
              final sessao = context.read<SessaoState>();
              Navigator.pop(context);
              if (await confirmar(context, titulo: 'Sair', mensagem: 'Deseja sair da sua conta?', acao: 'Sair')) {
                await sessao.sair();
              }
            },
          ),
        ],
      ),
    );
  }
}
