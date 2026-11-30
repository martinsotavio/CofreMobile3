import 'package:dio/dio.dart';

import '../services/token_storage.dart';
import 'api_exception.dart';
import 'config.dart';

/// Cliente HTTP único do app (dio).
///
/// - Coloca o JWT no header `Authorization` de toda requisição.
/// - Converte qualquer falha em [ApiException].
/// - Avisa [onSessaoInvalida] quando a API recusa o token (expirado/inválido).
class ApiClient {
  ApiClient({required TokenStorage tokenStorage, Dio? dio, String baseUrl = AppConfig.apiUrl})
      : _tokens = tokenStorage,
        dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 15),
              contentType: Headers.jsonContentType,
            )) {
    this.dio.interceptors.add(InterceptorsWrapper(
          onRequest: (options, handler) async {
            final token = await _tokens.ler();
            if (token != null) options.headers['Authorization'] = 'Bearer $token';
            handler.next(options);
          },
          onError: (e, handler) {
            final erro = ApiException.fromDio(e);
            final tinhaToken = e.requestOptions.headers.containsKey('Authorization');
            if (tinhaToken && erro.sessaoInvalida) onSessaoInvalida?.call();
            handler.next(e);
          },
        ));
  }

  final Dio dio;
  final TokenStorage _tokens;

  /// Chamado quando o token expira ou deixa de valer. Definido pela sessão.
  void Function()? onSessaoInvalida;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _executar(() => dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, [Object? body]) => _executar(() => dio.post(path, data: body));

  Future<dynamic> put(String path, Object body) => _executar(() => dio.put(path, data: body));

  Future<dynamic> delete(String path) => _executar(() => dio.delete(path));

  Future<dynamic> _executar(Future<Response<dynamic>> Function() chamada) async {
    try {
      return (await chamada()).data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
