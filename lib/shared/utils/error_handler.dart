import 'package:dio/dio.dart';

class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Timeout de conexão. Verifique sua internet.';
        case DioExceptionType.sendTimeout:
          return 'Timeout ao enviar dados. Tente novamente.';
        case DioExceptionType.receiveTimeout:
          return 'Timeout ao receber dados. Tente novamente.';
        case DioExceptionType.badResponse:
          return _handleBadResponse(error);
        case DioExceptionType.cancel:
          return 'Requisição cancelada.';
        case DioExceptionType.connectionError:
          return 'Erro de conexão. Verifique sua internet.';
        case DioExceptionType.badCertificate:
          return 'Erro de certificado SSL.';
        case DioExceptionType.unknown:
          return 'Erro desconhecido. Tente novamente.';
      }
    }
    return error.toString();
  }

  static String _handleBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    // Try to extract error message from response
    String? message;
    if (data is Map && data.containsKey('message')) {
      message = data['message'].toString();
    } else if (data is Map && data.containsKey('error')) {
      message = data['error'].toString();
    }

    switch (statusCode) {
      case 400:
        return message ?? 'Requisição inválida.';
      case 401:
        return message ?? 'Não autorizado. Faça login novamente.';
      case 403:
        return message ?? 'Acesso negado.';
      case 404:
        return message ?? 'Recurso não encontrado.';
      case 409:
        return message ?? 'Conflito. O recurso já existe.';
      case 422:
        return message ?? 'Dados inválidos.';
      case 500:
        return message ?? 'Erro no servidor. Tente novamente mais tarde.';
      case 503:
        return message ?? 'Serviço indisponível. Tente novamente mais tarde.';
      default:
        return message ?? 'Erro ao processar requisição (código: $statusCode).';
    }
  }
}
