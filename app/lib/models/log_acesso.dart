/// Ações registradas no histórico de uma credencial (RN09).
enum AcaoLog {
  criar('Criada'),
  atualizar('Editada'),
  revelar('Senha revelada'),
  excluir('Enviada à lixeira'),
  restaurar('Restaurada'),
  desconhecida('Ação');

  const AcaoLog(this.descricao);
  final String descricao;

  static AcaoLog fromApi(String valor) =>
      AcaoLog.values.firstWhere((a) => a.name.toUpperCase() == valor, orElse: () => AcaoLog.desconhecida);
}

class LogAcesso {
  const LogAcesso({required this.id, required this.acao, required this.criadoEm});

  final int id;
  final AcaoLog acao;
  final DateTime criadoEm;

  factory LogAcesso.fromJson(Map<String, dynamic> json) => LogAcesso(
        id: json['id'] as int,
        acao: AcaoLog.fromApi(json['acao'] as String),
        criadoEm: DateTime.parse(json['criadoEm'] as String),
      );
}
