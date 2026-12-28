sealed class Failure implements Exception {
  const Failure();
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class NoRouteFailure extends Failure {
  const NoRouteFailure();
}

final class ServerFailure extends Failure {
  const ServerFailure();
}

final class CancelledFailure extends Failure {
  const CancelledFailure();
}
