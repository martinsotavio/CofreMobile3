import 'dart:async';

import 'package:flutter/services.dart';

import '../core/config.dart';

/// Copia texto para a área de transferência e, se for senha, limpa depois de um tempo.
class ClipboardService {
  Timer? _timer;

  Future<void> copiar(String texto, {bool sensivel = false}) async {
    await Clipboard.setData(ClipboardData(text: texto));
    _timer?.cancel();
    if (!sensivel) return;
    _timer = Timer(AppConfig.limparClipboardApos, () async {
      // Só limpa se ainda for a mesma senha (o usuário pode ter copiado outra coisa)
      final atual = await Clipboard.getData(Clipboard.kTextPlain);
      if (atual?.text == texto) await Clipboard.setData(const ClipboardData(text: ''));
    });
  }
}
