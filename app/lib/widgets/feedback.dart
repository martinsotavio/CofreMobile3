import 'package:material_ui/material_ui.dart';

import '../core/api_exception.dart';

/// Atalhos de SnackBar usados em todas as telas.
extension Feedback on BuildContext {
  void mostrarMensagem(String texto) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  void mostrarErro(Object erro) {
    final texto = erro is ApiException ? erro.mensagemCompleta : 'Algo deu errado. Tente de novo.';
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(texto),
        backgroundColor: Theme.of(this).colorScheme.error,
      ));
  }
}
