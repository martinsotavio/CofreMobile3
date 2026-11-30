/// Itens da lixeira. `sealed` deixa o `switch` da tela exaustivo: o compilador
/// avisa se um tipo novo de item for criado e não for tratado.
sealed class ItemLixeira {
  const ItemLixeira({required this.id, required this.nome, required this.excluidoEm, required this.expiraEm});

  final int id;
  final String nome;
  final DateTime excluidoEm;
  final DateTime expiraEm;
}

/// Pasta excluída: leva junto as senhas que estavam nela (RN11).
final class PastaExcluida extends ItemLixeira {
  const PastaExcluida({
    required super.id,
    required super.nome,
    required super.excluidoEm,
    required super.expiraEm,
    this.credenciais = const [],
  });

  final List<({int id, String titulo, String? login})> credenciais;

  factory PastaExcluida.fromJson(Map<String, dynamic> json) => PastaExcluida(
        id: json['id'] as int,
        nome: json['nome'] as String,
        excluidoEm: DateTime.parse(json['excluidoEm'] as String),
        expiraEm: DateTime.parse(json['expiraEm'] as String),
        credenciais: (json['credenciais'] as List? ?? const [])
            .cast<Map<String, dynamic>>()
            .map((c) => (id: c['id'] as int, titulo: c['titulo'] as String, login: c['login'] as String?))
            .toList(),
      );
}

/// Senha excluída sozinha.
final class CredencialExcluida extends ItemLixeira {
  const CredencialExcluida({
    required super.id,
    required super.nome,
    required super.excluidoEm,
    required super.expiraEm,
    this.login,
    this.nomePasta,
  });

  final String? login;
  final String? nomePasta;

  factory CredencialExcluida.fromJson(Map<String, dynamic> json) => CredencialExcluida(
        id: json['id'] as int,
        nome: json['titulo'] as String,
        excluidoEm: DateTime.parse(json['excluidoEm'] as String),
        expiraEm: DateTime.parse(json['expiraEm'] as String),
        login: json['login'] as String?,
        nomePasta: (json['pasta'] as Map<String, dynamic>?)?['nome'] as String?,
      );
}

class ConteudoLixeira {
  const ConteudoLixeira({this.diasParaExpirar = 30, this.pastas = const [], this.credenciais = const []});

  final int diasParaExpirar;
  final List<PastaExcluida> pastas;
  final List<CredencialExcluida> credenciais;

  bool get vazia => pastas.isEmpty && credenciais.isEmpty;
  List<ItemLixeira> get itens => [...pastas, ...credenciais];

  factory ConteudoLixeira.fromJson(Map<String, dynamic> json) => ConteudoLixeira(
        diasParaExpirar: json['diasParaExpirar'] as int? ?? 30,
        pastas: (json['pastas'] as List).cast<Map<String, dynamic>>().map(PastaExcluida.fromJson).toList(),
        credenciais:
            (json['credenciais'] as List).cast<Map<String, dynamic>>().map(CredencialExcluida.fromJson).toList(),
      );
}
