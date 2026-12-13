sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([
    super.message = 'No internet connection or request timed out. Check your network and try again.',
  ]);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([
    super.message = 'Session expired (HTTP 401). Please sign in again.',
  ]);
}

final class NotFoundException extends ApiException {
  const NotFoundException([
    super.message = 'The requested resource was not found (HTTP 404).',
  ]);
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode)
    : super('Server returned an error (HTTP $statusCode). Please try again.');

  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}

final class CancelledException extends ApiException {
  const CancelledException([super.message = 'Request cancelled.']);
}
