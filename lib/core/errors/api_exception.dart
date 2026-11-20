abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'An internal server error occurred.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Session expired. Please log in again.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Failed to access local storage.']);
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  Failure toFailure() {
    if (statusCode == 401) {
      return AuthFailure(message);
    } else if (statusCode == 400 || statusCode == 422) {
      return ValidationFailure(message);
    } else if (statusCode >= 500) {
      return ServerFailure(message);
    }
    return ServerFailure(message);
  }

  @override
  String toString() => 'ApiException [$statusCode]: $message';
}
