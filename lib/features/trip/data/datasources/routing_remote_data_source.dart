import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import '../models/route_model.dart';

class RoutingRemoteDataSource {
  const RoutingRemoteDataSource(this._dio);

  static const _baseUrl = 'https://router.project-osrm.org/route/v1/driving';

  final Dio _dio;

  Future<RouteModel> fetchRoute({
    required LatLng from,
    required LatLng to,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$_baseUrl/${_format(from)};${_format(to)}',
      queryParameters: {'overview': 'full', 'geometries': 'geojson'},
      cancelToken: cancelToken,
    );
    return RouteModel.fromJson(response.data!);
  }

  String _format(LatLng point) => '${point.longitude},${point.latitude}';
}
