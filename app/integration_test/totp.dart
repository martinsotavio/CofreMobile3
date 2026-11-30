import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Gera o código TOTP (RFC 6238) como o Google Authenticator faria — usado só no teste E2E.
String gerarTotp(String segredoBase32, {DateTime? agora}) {
  final chave = _base32(segredoBase32.replaceAll(' ', '').toUpperCase());
  final contador = (agora ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000 ~/ 30;
  final msg = ByteData(8)..setInt64(0, contador);
  final hash = Hmac(sha1, chave).convert(msg.buffer.asUint8List()).bytes;
  final offset = hash.last & 0x0f;
  final binario = ((hash[offset] & 0x7f) << 24) |
      ((hash[offset + 1] & 0xff) << 16) |
      ((hash[offset + 2] & 0xff) << 8) |
      (hash[offset + 3] & 0xff);
  return (binario % 1000000).toString().padLeft(6, '0');
}

List<int> _base32(String s) {
  const alfabeto = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  var buffer = 0, bits = 0;
  final saida = <int>[];
  for (final c in s.replaceAll('=', '').split('')) {
    buffer = (buffer << 5) | alfabeto.indexOf(c);
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      saida.add((buffer >> bits) & 0xff);
    }
  }
  return saida;
}
