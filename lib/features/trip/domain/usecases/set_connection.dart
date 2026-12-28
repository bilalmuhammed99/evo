import '../repositories/tracking_repository.dart';

class SetConnection {
  const SetConnection(this._repository);

  final TrackingRepository _repository;

  void call({required bool isConnected}) =>
      _repository.setConnected(isConnected);
}
