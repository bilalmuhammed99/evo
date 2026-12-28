import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riyadh_tracking/core/error/failures.dart';
import 'package:riyadh_tracking/features/trip/data/datasources/geocoding_remote_data_source.dart';
import 'package:riyadh_tracking/features/trip/data/datasources/routing_remote_data_source.dart';
import 'package:riyadh_tracking/features/trip/data/repositories/trip_repository_impl.dart';

class MockAdapter extends Mock implements HttpClientAdapter {}

void main() {
  const from = LatLng(24.70, 46.60);
  const to = LatLng(24.71, 46.60);
  late MockAdapter adapter;
  late TripRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(RequestOptions()));

  setUp(() {
    adapter = MockAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    repository = TripRepositoryImpl(
      routing: RoutingRemoteDataSource(dio),
      geocoding: GeocodingRemoteDataSource(dio),
    );
  });

  void respond(String body, {int status = 200}) {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer(
      (_) async => ResponseBody.fromString(
        body,
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      ),
    );
  }

  Future<void> expectRouteFailure<T extends Failure>() =>
      expectLater(repository.getRoute(from: from, to: to), throwsA(isA<T>()));

  test('parses a route', () async {
    respond(
      '{"code":"Ok","routes":[{"duration":61.4,"geometry":'
      '{"coordinates":[[46.60,24.70],[46.60,24.71]]}}]}',
    );
    final route = await repository.getRoute(from: from, to: to);
    expect(route.points, [from, to]);
    expect(route.duration, const Duration(seconds: 61));
  });

  test('maps a missing route', () async {
    respond('{"code":"NoRoute"}', status: 400);
    await expectRouteFailure<NoRouteFailure>();
  });

  test('maps server errors and malformed responses', () async {
    respond('{}', status: 500);
    await expectRouteFailure<ServerFailure>();
    respond('{}');
    await expectRouteFailure<ServerFailure>();
  });

  test('maps a lost internet connection', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer(
      (call) async => throw DioException.connectionError(
        requestOptions: call.positionalArguments.first as RequestOptions,
        reason: 'offline',
      ),
    );
    await expectRouteFailure<NetworkFailure>();
  });

  test('cancels the previous route request', () async {
    when(() => adapter.fetch(any(), any(), any()))
        .thenAnswer((_) => Completer<ResponseBody>().future);
    final first = expectRouteFailure<CancelledFailure>();
    unawaited(repository.getRoute(from: from, to: to).then((_) {}));
    await first;
  });

  test('combines the landmark and road names', () async {
    respond('{"name":"برج المملكة","address":{"road":"طريق الملك فهد"}}');
    final place = await repository.getPlace(from);
    expect(place.name, 'برج المملكة، طريق الملك فهد');
  });

  test('leaves the name empty when nothing is found', () async {
    respond('{"error":"Unable to geocode"}');
    expect((await repository.getPlace(from)).name, isNull);
  });
}
