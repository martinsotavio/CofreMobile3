import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'state/preferencias_state.dart';
import 'state/sessao_state.dart';

class CofreApp extends StatefulWidget {
  const CofreApp({super.key, required this.sessao});
  final SessaoState sessao;

  @override
  State<CofreApp> createState() => _CofreAppState();
}

class _CofreAppState extends State<CofreApp> {
  late final GoRouter _router = criarRouter(widget.sessao);
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    // Ao mandar o app para segundo plano, bloqueia: na volta pede a biometria de novo
    _ciclo = AppLifecycleListener(onHide: widget.sessao.bloquear);
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<PreferenciasState>().tema;
    return MaterialApp.router(
      title: 'Cofre de Senhas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro(),
      darkTheme: AppTheme.escuro(),
      themeMode: tema,
      routerConfig: _router,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
