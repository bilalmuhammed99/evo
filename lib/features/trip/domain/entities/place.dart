import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class Place extends Equatable {
  const Place({required this.location, this.name});

  final LatLng location;
  final String? name;

  @override
  List<Object?> get props => [location, name];
}
