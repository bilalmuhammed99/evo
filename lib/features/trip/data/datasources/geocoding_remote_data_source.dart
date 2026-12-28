import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import '../models/place_model.dart';

class GeocodingRemoteDataSource {
  const GeocodingRemoteDataSource(this._dio);

  static const _url = 'https://nominatim.openstreetmap.org/reverse';

  final Dio _dio;

  Future<PlaceModel> fetchPlace(LatLng location) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _url,
      queryParameters: {
        'lat': location.latitude,
        'lon': location.longitude,
        'format': 'jsonv2',
        'accept-language': 'ar',
      },
    );
    return PlaceModel.fromJson(response.data!);
  }
}
