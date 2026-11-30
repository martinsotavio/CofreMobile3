class Usuario {
  const Usuario({required this.id, required this.nome, required this.email, required this.totpAtivo, this.criadoEm});

  final int id;
  final String nome;
  final String email;

  /// Verificação em duas etapas ligada. Sem ela não dá para adicionar senhas (RN07).
  final bool totpAtivo;
  final DateTime? criadoEm;

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        id: json['id'] as int,
        nome: json['nome'] as String,
        email: json['email'] as String,
        totpAtivo: json['totpAtivo'] as bool? ?? false,
        criadoEm: json['criadoEm'] == null ? null : DateTime.parse(json['criadoEm'] as String),
      );

  Usuario copyWith({String? nome, String? email, bool? totpAtivo}) => Usuario(
        id: id,
        nome: nome ?? this.nome,
        email: email ?? this.email,
        totpAtivo: totpAtivo ?? this.totpAtivo,
        criadoEm: criadoEm,
      );

  /// Iniciais para o avatar ("Otávio Martins" -> "OM").
  String get iniciais {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    final ultima = partes.length > 1 ? partes.last[0] : '';
    return (partes.first[0] + ultima).toUpperCase();
  }
}
