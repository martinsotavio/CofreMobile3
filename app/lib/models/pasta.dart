class Pasta {
  const Pasta({required this.id, required this.nome, this.totalCredenciais = 0});

  final int id;
  final String nome;
  final int totalCredenciais;

  factory Pasta.fromJson(Map<String, dynamic> json) => Pasta(
        id: json['id'] as int,
        nome: json['nome'] as String,
        totalCredenciais: json['totalCredenciais'] as int? ?? 0,
      );

  @override
  bool operator ==(Object other) => other is Pasta && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
