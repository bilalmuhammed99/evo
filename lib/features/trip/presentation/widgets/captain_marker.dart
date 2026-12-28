import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show degToRadian;

import '../../domain/services/route_geometry.dart';

class CaptainMarker extends StatelessWidget {
  const CaptainMarker({
    super.key,
    required this.geometry,
    required this.travelled,
    required this.isConnected,
  });

  static const _moveDuration = Duration(seconds: 1);
  static const _fadeDuration = Duration(milliseconds: 300);

  final RouteGeometry geometry;
  final double travelled;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: travelled),
      duration: _moveDuration,
      child: AnimatedOpacity(
        opacity: isConnected ? 1 : 0.5,
        duration: _fadeDuration,
        child: const CustomPaint(painter: _CarPainter()),
      ),
      builder: (_, distance, car) => MarkerLayer(
        markers: [
          Marker(
            point: geometry.positionAt(distance),
            width: 24,
            height: 44,
            child: Transform.rotate(
              angle: degToRadian(geometry.bearingAt(distance)),
              child: car,
            ),
          ),
        ],
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  const _CarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.35),
    );
    final glass = Paint()..color = Colors.lightBlue.shade100;
    final lights = Paint()..color = Colors.amber;

    RRect part(double left, double top, double width, double height) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * left,
            size.height * top,
            size.width * width,
            size.height * height,
          ),
          const Radius.circular(2),
        );

    canvas
      ..drawShadow(Path()..addRRect(body), Colors.black, 4, false)
      ..drawRRect(body, Paint()..color = Colors.black87)
      ..drawRRect(part(0.18, 0.24, 0.64, 0.16), glass)
      ..drawRRect(part(0.22, 0.74, 0.56, 0.1), glass)
      ..drawRRect(part(0.14, 0.04, 0.2, 0.06), lights)
      ..drawRRect(part(0.66, 0.04, 0.2, 0.06), lights);
  }

  @override
  bool shouldRepaint(_CarPainter oldDelegate) => false;
}
