/// Configurações vindas do `--dart-define` na hora do build/run.
///
/// Exemplo: `flutter run --dart-define=API_URL=http://10.0.2.2:3000`
abstract final class AppConfig {
  /// Endereço da API. O padrão `10.0.2.2` é o localhost do PC visto de dentro do emulador Android.
  static const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');

  /// Tempo até a área de transferência ser limpa depois de copiar uma senha.
  static const limparClipboardApos = Duration(seconds: 30);
}
