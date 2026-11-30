/// Validações de formulário, iguais às regras do schema zod da API.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _codigo = RegExp(r'^\d{6}$');

  static String? obrigatorio(String? v, [String campo = 'Campo']) =>
      (v == null || v.trim().isEmpty) ? '$campo é obrigatório' : null;

  static String? nome(String? v) {
    final t = v?.trim() ?? '';
    if (t.length < 2) return 'Nome deve ter ao menos 2 caracteres';
    if (t.length > 100) return 'Nome deve ter no máximo 100 caracteres';
    return null;
  }

  static String? email(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'E-mail é obrigatório';
    return _email.hasMatch(t) ? null : 'E-mail inválido';
  }

  /// Senha da conta (RN01): 8 a 128 caracteres.
  static String? senhaConta(String? v) {
    final t = v ?? '';
    if (t.length < 8) return 'Senha deve ter ao menos 8 caracteres';
    if (t.length > 128) return 'Senha deve ter no máximo 128 caracteres';
    return null;
  }

  static String? codigo2fa(String? v) =>
      _codigo.hasMatch(v?.trim() ?? '') ? null : 'Código deve ter 6 dígitos';

  /// URL é opcional, mas se informada precisa ser http(s).
  static String? urlOpcional(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    final uri = Uri.tryParse(t);
    final ok = uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
    return ok ? null : 'URL inválida (use https://...)';
  }
}
