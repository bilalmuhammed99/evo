import 'package:equatable/equatable.dart';

sealed class TrackingEvent extends Equatable {
  const TrackingEvent();

  @override
  List<Object?> get props => [];
}

final class PositionUpdated extends TrackingEvent {
  const PositionUpdated(this.travelled);

  final double travelled;

  @override
  List<Object?> get props => [travelled];
}

final class ConnectionLost extends TrackingEvent {
  const ConnectionLost();
}

final class ConnectionRestored extends TrackingEvent {
  const ConnectionRestored();
}
