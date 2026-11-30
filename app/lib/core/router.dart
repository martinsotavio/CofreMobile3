import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/cofre/cofre_screen.dart';
import '../screens/conta/ativar_2fa_screen.dart';
import '../screens/conta/conta_screen.dart';
import '../screens/credencial/credencial_detalhe_screen.dart';
import '../screens/credencial/credencial_form_screen.dart';
import '../screens/desbloqueio/desbloqueio_screen.dart';
import '../screens/home/home_shell.dart';
import '../screens/lixeira/lixeira_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/pastas/pastas_screen.dart';
import '../screens/registro/registro_screen.dart';
import '../screens/sobre/sobre_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../state/sessao_state.dart';

/// Rotas do app. O `redirect` protege as telas: sem sessão vai para o login,
/// com sessão bloqueada vai para a biometria.
GoRouter criarRouter(SessaoState sessao) {
  final raiz = GlobalKey<NavigatorState>();
  const publicas = {'/login', '/registro'};

  return GoRouter(
    navigatorKey: raiz,
    initialLocation: '/splash',
    refreshListenable: _MudancaDeStatus(sessao),
    redirect: (context, state) {
      final local = state.matchedLocation;
      return switch (sessao.status) {
        StatusSessao.iniciando => local == '/splash' ? null : '/splash',
        StatusSessao.deslogado => publicas.contains(local) ? null : '/login',
        StatusSessao.bloqueado => local == '/desbloqueio' ? null : '/desbloqueio',
        StatusSessao.logado =>
          (publicas.contains(local) || local == '/splash' || local == '/desbloqueio') ? '/cofre' : null,
      };
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/registro', builder: (_, _) => const RegistroScreen()),
      GoRoute(path: '/desbloqueio', builder: (_, _) => const DesbloqueioScreen()),

      // Abas principais: cada uma mantém sua própria pilha e estado (IndexedStack)
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/cofre', builder: (_, _) => const CofreScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/pastas', builder: (_, _) => const PastasScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/lixeira', builder: (_, _) => const LixeiraScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/conta', builder: (_, _) => const ContaScreen())]),
        ],
      ),

      // Telas empilhadas por cima das abas
      GoRoute(
        parentNavigatorKey: raiz,
        path: '/credencial/nova',
        builder: (_, _) => const CredencialFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: raiz,
        path: '/credencial/:id',
        builder: (_, state) => CredencialDetalheScreen(id: int.parse(state.pathParameters['id']!)),
        routes: [
          GoRoute(
            parentNavigatorKey: raiz,
            path: 'editar',
            builder: (_, state) => CredencialFormScreen(id: int.parse(state.pathParameters['id']!)),
          ),
        ],
      ),
      GoRoute(parentNavigatorKey: raiz, path: '/2fa', builder: (_, _) => const Ativar2faScreen()),
      GoRoute(parentNavigatorKey: raiz, path: '/sobre', builder: (_, _) => const SobreScreen()),
    ],
  );
}

/// Avisa o roteador só quando o *status* da sessão muda (logado, deslogado, bloqueado).
/// Usar o próprio [SessaoState] faria qualquer atualização do usuário (ex.: ativar 2FA)
/// reconstruir a pilha de rotas no meio de um `pop`, recriando a tela que estava saindo.
class _MudancaDeStatus extends ChangeNotifier {
  _MudancaDeStatus(this._sessao) : _ultimo = _sessao.status {
    _sessao.addListener(_aoMudar);
  }

  final SessaoState _sessao;
  StatusSessao _ultimo;

  void _aoMudar() {
    if (_sessao.status == _ultimo) return;
    _ultimo = _sessao.status;
    notifyListeners();
  }

  @override
  void dispose() {
    _sessao.removeListener(_aoMudar);
    super.dispose();
  }
}
