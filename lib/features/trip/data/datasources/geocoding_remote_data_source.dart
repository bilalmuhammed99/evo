import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import '../models/place_model.dart';

class GeocodingRemoteDataSource {
  const GeocodingRemoteDataSource(this._dio, {required this.apiKey});

  static const _url = 'https://maps.googleapis.com/maps/api/geocode/json';

  final Dio _dio;
  final String apiKey;

  Future<PlaceModel> fetchPlace(LatLng location) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _url,
      queryParameters: {
        'latlng': '${location.latitude},${location.longitude}',
        'language': 'ar',
        'key': apiKey,
      },
    );
    return PlaceModel.fromJson(response.data!);
  }
}
