import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

InternetConnection createInternetConnection() {
  const urls = [
    'https://one.one.one.one',
    'https://www.google.com/generate_204',
    'https://captive.apple.com/internet-check',
  ];

  return InternetConnection.createInstance(
    checkInterval: const Duration(seconds: 5),
    triggerStream: Connectivity().onConnectivityChanged,
    useDefaultOptions: false,
    customCheckOptions: [
      for (final url in urls)
        InternetCheckOption(
          uri: Uri.parse(url),
          timeout: const Duration(seconds: 5),
          headers: const {'Connection': 'close'},
          responseStatusFn: (response) => response.statusCode < 400,
        ),
    ],
  );
}
