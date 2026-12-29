import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app.dart';
import 'core/constants/map_constants.dart';
import 'features/trip/data/datasources/captain_simulator.dart';
import 'features/trip/data/datasources/geocoding_remote_data_source.dart';
import 'features/trip/data/datasources/internet_connection_factory.dart';
import 'features/trip/data/datasources/routing_remote_data_source.dart';
import 'features/trip/data/repositories/connection_repository_impl.dart';
import 'features/trip/data/repositories/tracking_repository_impl.dart';
import 'features/trip/data/repositories/trip_repository_impl.dart';
import 'features/trip/domain/usecases/get_place.dart';
import 'features/trip/domain/usecases/get_route.dart';
import 'features/trip/domain/usecases/set_connection.dart';
import 'features/trip/domain/usecases/track_captain.dart';
import 'features/trip/domain/usecases/watch_connection.dart';
import 'features/trip/presentation/bloc/trip_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'User-Agent': MapConstants.userAgent},
    ),
  );
  final tripRepository = TripRepositoryImpl(
    routing: RoutingRemoteDataSource(dio),
    geocoding: GeocodingRemoteDataSource(
      dio,
      apiKey: dotenv.get('GEOCODING_API_KEY'),
    ),
  );
  final connectionRepository = ConnectionRepositoryImpl(
    createInternetConnection(),
  );
  final trackingRepository = TrackingRepositoryImpl(CaptainSimulator());

  runApp(
    App(
      createTripBloc: () => TripBloc(
        getPlace: GetPlace(tripRepository),
        getRoute: GetRoute(tripRepository),
        trackCaptain: TrackCaptain(trackingRepository),
        setConnection: SetConnection(trackingRepository),
        watchConnection: WatchConnection(connectionRepository),
      ),
    ),
  );
}
