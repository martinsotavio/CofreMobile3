import 'dart:convert';
import 'dart:typed_data';

/// Resposta de `POST /auth/2fa/ativar`.
class Ativacao2fa {
  const Ativacao2fa({required this.segredo, required this.otpauthUrl, required this.qrCodeDataUrl});

  /// Segredo em base32, para digitar no app autenticador.
  final String segredo;

  /// Link `otpauth://` — no celular abre o app autenticador direto.
  final String otpauthUrl;

  /// QR code em `data:image/png;base64,...`.
  final String qrCodeDataUrl;

  factory Ativacao2fa.fromJson(Map<String, dynamic> json) => Ativacao2fa(
        segredo: json['segredo'] as String,
        otpauthUrl: json['otpauthUrl'] as String,
        qrCodeDataUrl: json['qrCode'] as String,
      );

  /// Bytes do PNG do QR code, para `Image.memory`.
  Uint8List get qrCodePng => base64Decode(qrCodeDataUrl.substring(qrCodeDataUrl.indexOf(',') + 1));

  /// Segredo em grupos de 4 para facilitar a digitação.
  String get segredoFormatado =>
      RegExp('.{1,4}').allMatches(segredo).map((m) => m.group(0)).join(' ');
}
