import 'pasta.dart';

/// Credencial como vem na listagem/detalhe. A senha nunca vem aqui (RN08): só em [SenhaRevelada].
class Credencial {
  const Credencial({
    required this.id,
    required this.titulo,
    this.url,
    this.login,
    this.notas,
    this.pasta,
    this.criadoEm,
    this.atualizadoEm,
  });

  final int id;
  final String titulo;
  final String? url;
  final String? login;
  final String? notas;
  final Pasta? pasta;
  final DateTime? criadoEm;
  final DateTime? atualizadoEm;

  int? get pastaId => pasta?.id;

  factory Credencial.fromJson(Map<String, dynamic> json) => Credencial(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        url: json['url'] as String?,
        login: json['login'] as String?,
        notas: json['notas'] as String?,
        pasta: json['pasta'] == null ? null : Pasta.fromJson(json['pasta'] as Map<String, dynamic>),
        criadoEm: _data(json['criadoEm']),
        atualizadoEm: _data(json['atualizadoEm']),
      );

  static DateTime? _data(Object? v) => v == null ? null : DateTime.parse(v as String);
}

/// Dados enviados ao criar/editar. Na edição, `senha` nula mantém a senha atual.
class CredencialInput {
  const CredencialInput({required this.titulo, this.url, this.login, this.senha, this.notas, this.pastaId});

  final String titulo;
  final String? url;
  final String? login;
  final String? senha;
  final String? notas;
  final int? pastaId;

  /// Campos vazios viram `null` (a API valida URL e não aceita string vazia).
  Map<String, dynamic> toJson() {
    String? limpo(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
    return {
      'titulo': titulo.trim(),
      'url': limpo(url),
      'login': limpo(login),
      if (senha != null && senha!.isNotEmpty) 'senha': senha,
      'notas': limpo(notas),
      'pastaId': pastaId,
    };
  }
}

/// Resposta de `GET /credenciais/:id/revelar`.
typedef SenhaRevelada = ({int id, String titulo, String? login, String senha});
