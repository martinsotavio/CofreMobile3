import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';

/// Base dos estados de tela que carregam dados da API: controla `carregando` e `erro`.
abstract class Carregavel extends ChangeNotifier {
  bool _carregando = false;
  String? _erro;
  bool _carregou = false;

  bool get carregando => _carregando;
  String? get erro => _erro;

  /// Já houve ao menos um carregamento com sucesso (para não piscar a tela de "vazio").
  bool get carregou => _carregou;

  @protected
  Future<void> executarCarregamento(Future<void> Function() acao) async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      await acao();
      _carregou = true;
    } on ApiException catch (e) {
      _erro = e.mensagemCompleta;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
