import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../domain/repositories/connection_repository.dart';

class ConnectionRepositoryImpl implements ConnectionRepository {
  const ConnectionRepositoryImpl(this._connection);

  final InternetConnection _connection;

  @override
  Stream<bool> watch() => _connection.onStatusChange.map(
    (status) => status == InternetStatus.connected,
  );
}
