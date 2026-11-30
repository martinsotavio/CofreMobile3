import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';
import '../models/usuario.dart';
import '../services/auth_service.dart';
import '../services/biometria_service.dart';
import '../services/token_storage.dart';
import '../services/usuario_service.dart';
import 'preferencias_state.dart';

enum StatusSessao { iniciando, deslogado, bloqueado, logado }

/// Estado global de autenticação. O roteador escuta este objeto e redireciona
/// para login / desbloqueio / cofre conforme o [status].
class SessaoState extends ChangeNotifier {
  SessaoState({
    required this._auth,
    required this._usuarios,
    required this._tokens,
    required this._biometria,
    required PreferenciasState preferencias,
  }) : _prefs = preferencias;

  final AuthService _auth;
  final UsuarioService _usuarios;
  final TokenStorage _tokens;
  final BiometriaService _biometria;
  final PreferenciasState _prefs;

  StatusSessao _status = StatusSessao.iniciando;
  Usuario? _usuario;
  String? _aviso;

  StatusSessao get status => _status;
  Usuario? get usuario => _usuario;
  bool get totpAtivo => _usuario?.totpAtivo ?? false;

  /// Mensagem para mostrar uma vez na tela de login (ex.: "sessão expirada").
  String? consumirAviso() {
    final a = _aviso;
    _aviso = null;
    return a;
  }

  /// Ao abrir o app: se há token salvo e ele ainda vale, entra direto (ou pede a biometria).
  Future<void> iniciar() async {
    final token = await _tokens.ler();
    if (token == null) return _mudar(StatusSessao.deslogado);
    try {
      _usuario = await _usuarios.me();
      _mudar(_prefs.biometriaAtiva ? StatusSessao.bloqueado : StatusSessao.logado);
    } on ApiException catch (e) {
      if (e.semConexao) _aviso = e.mensagem;
      if (!e.semConexao) await _tokens.apagar();
      _mudar(StatusSessao.deslogado);
    }
  }

  Future<ResultadoLogin> login(String email, String senha, {String? codigo}) async {
    final resultado = await _auth.login(email: email.trim(), senha: senha, codigo: codigo);
    if (resultado case LoginOk(:final token, :final usuario)) {
      await _tokens.salvar(token);
      _usuario = usuario;
      _mudar(StatusSessao.logado);
    }
    return resultado;
  }

  /// Cria a conta e já entra (conta nova nunca tem 2FA).
  Future<void> registrar(String nome, String email, String senha) async {
    await _auth.registrar(nome: nome.trim(), email: email.trim(), senha: senha);
    await login(email, senha);
  }

  Future<bool> desbloquear() async {
    final ok = await _biometria.autenticar('Desbloqueie o Cofre de Senhas');
    if (ok) _mudar(StatusSessao.logado);
    return ok;
  }

  /// Chamado quando o app volta do segundo plano.
  void bloquear() {
    if (_status == StatusSessao.logado && _prefs.biometriaAtiva) _mudar(StatusSessao.bloqueado);
  }

  Future<void> recarregarUsuario() async {
    _usuario = await _usuarios.me();
    notifyListeners();
  }

  void atualizarUsuario(Usuario u) {
    _usuario = u;
    notifyListeners();
  }

  Future<void> sair() async {
    await _tokens.apagar();
    _usuario = null;
    _mudar(StatusSessao.deslogado);
  }

  /// A API recusou o token (expirou depois de 1h ou a conta foi excluída).
  Future<void> sessaoExpirada() async {
    if (_status == StatusSessao.deslogado) return;
    _aviso = 'Sua sessão expirou. Entre novamente.';
    await sair();
  }

  void _mudar(StatusSessao s) {
    _status = s;
    notifyListeners();
  }
}
