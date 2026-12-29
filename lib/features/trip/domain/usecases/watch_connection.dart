import '../repositories/connection_repository.dart';

class WatchConnection {
  const WatchConnection(this._repository);

  final ConnectionRepository _repository;

  Stream<bool> call() => _repository.watch();
}
