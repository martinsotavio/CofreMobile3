import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'services/auth_service.dart';
import 'services/biometria_service.dart';
import 'services/clipboard_service.dart';
import 'services/credencial_service.dart';
import 'services/gerador_service.dart';
import 'services/lixeira_service.dart';
import 'services/pasta_service.dart';
import 'services/preferencias_service.dart';
import 'services/token_storage.dart';
import 'services/usuario_service.dart';
import 'state/cofre_state.dart';
import 'state/lixeira_state.dart';
import 'state/pastas_state.dart';
import 'state/preferencias_state.dart';
import 'state/sessao_state.dart';

/// Ponto de entrada: monta as dependências (injeção manual) e entrega para o Provider.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokens = TokenStorage();
  final api = ApiClient(tokenStorage: tokens);
  final preferencias = PreferenciasState(PreferenciasService(SharedPreferencesAsync()));
  await preferencias.carregar();

  final authService = AuthService(api);
  final usuarioService = UsuarioService(api);
  final credencialService = CredencialService(api);
  final pastaService = PastaService(api);
  final biometria = BiometriaService();
  final sessao = SessaoState(
    auth: authService,
    usuarios: usuarioService,
    tokens: tokens,
    biometria: biometria,
    preferencias: preferencias,
  );
  api.onSessaoInvalida = sessao.sessaoExpirada;

  runApp(MultiProvider(
    providers: [
      // serviços (sem estado de tela)
      Provider.value(value: authService),
      Provider.value(value: usuarioService),
      Provider.value(value: credencialService),
      Provider.value(value: pastaService),
      Provider.value(value: GeradorService(api)),
      Provider.value(value: biometria),
      Provider.value(value: ClipboardService()),
      // estados observáveis
      ChangeNotifierProvider.value(value: preferencias),
      ChangeNotifierProvider.value(value: sessao),
      ChangeNotifierProvider(create: (_) => CofreState(credencialService, pastaService)),
      ChangeNotifierProvider(create: (_) => PastasState(pastaService)),
      ChangeNotifierProvider(create: (_) => LixeiraState(LixeiraService(api))),
    ],
    child: CofreApp(sessao: sessao),
  ));

  await sessao.iniciar();
}
