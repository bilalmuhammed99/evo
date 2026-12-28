import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/place.dart';
import '../../domain/entities/trip_route.dart';
import '../../domain/repositories/trip_repository.dart';
import '../datasources/geocoding_remote_data_source.dart';
import '../datasources/routing_remote_data_source.dart';

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl({required this._routing, required this._geocoding});

  static const _noRouteCodes = {'NoRoute', 'NoSegment'};

  final RoutingRemoteDataSource _routing;
  final GeocodingRemoteDataSource _geocoding;
  CancelToken? _routeToken;

  @override
  Future<Place> getPlace(LatLng location) => _guard(() async {
    final model = await _geocoding.fetchPlace(location);
    return model.toEntity(location);
  });

  @override
  Future<TripRoute> getRoute({required LatLng from, required LatLng to}) {
    _routeToken?.cancel();
    final token = _routeToken = CancelToken();

    return _guard(() async {
      final model = await _routing.fetchRoute(
        from: from,
        to: to,
        cancelToken: token,
      );
      return model.toEntity();
    });
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw _mapError(error);
    } catch (_) {
      throw const ServerFailure();
    }
  }

  Failure _mapError(DioException error) => switch (error.type) {
    DioExceptionType.cancel => const CancelledFailure(),
    DioExceptionType.badResponse => _mapResponse(error.response?.data),
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const NetworkFailure(),
    _ => const ServerFailure(),
  };

  Failure _mapResponse(Object? data) => switch (data) {
    {'code': final String code} when _noRouteCodes.contains(code) =>
      const NoRouteFailure(),
    _ => const ServerFailure(),
  };
}
