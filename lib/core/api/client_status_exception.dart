part of 'api_exception.dart';

final class ClientStatusException extends ApiException {
  const ClientStatusException(this.status);
  final int status;
}
