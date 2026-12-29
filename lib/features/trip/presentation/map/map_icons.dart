import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/theme/app_theme.dart';

class MapIcons {
  const MapIcons._({
    required this.car,
    required this.pickup,
    required this.destination,
  });

  final BitmapDescriptor car;
  final BitmapDescriptor pickup;
  final BitmapDescriptor destination;

  static Future<MapIcons> load(double pixelRatio) async {
    final (car, pickup, destination) = await (
      _render(const Size(34, 56), pixelRatio, _paintCar),
      _render(const Size(28, 28), pixelRatio, _paintPickup),
      _render(const Size(40, 48), pixelRatio, _paintDestination),
    ).wait;

    return MapIcons._(car: car, pickup: pickup, destination: destination);
  }

  static Future<BitmapDescriptor> _render(
    Size size,
    double pixelRatio,
    void Function(Canvas canvas, Size size) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(pixelRatio), size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (size.width * pixelRatio).ceil(),
      (size.height * pixelRatio).ceil(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();

    return BitmapDescriptor.bytes(
      bytes!.buffer.asUint8List(),
      width: size.width,
      height: size.height,
    );
  }

  static void _paintCar(Canvas canvas, Size size) {
    const glass = Color(0xFFBFE3EE);
    const headlight = Color(0xFFFFD66B);
    const taillight = Color(0xFFFF5A4F);
    final body = Rect.fromLTRB(5, 4, size.width - 5, size.height - 4);
    final shape = RRect.fromRectAndRadius(body, const Radius.circular(9));

    void part(Rect rect, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(body.topLeft),
        const Radius.circular(2),
      ),
      Paint()..color = color,
    );

    canvas
      ..drawRRect(
        shape.shift(const Offset(0, 1.5)),
        Paint()
          ..color = Colors.black38
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawRRect(shape, Paint()..color = AppColors.ink)
      ..drawRRect(
        shape,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    part(const Rect.fromLTWH(4, 12, 16, 8), glass);
    part(const Rect.fromLTWH(5, 37, 14, 5), glass);
    part(const Rect.fromLTWH(3, 3, 5, 3), headlight);
    part(const Rect.fromLTWH(16, 3, 5, 3), headlight);
    part(const Rect.fromLTWH(3, 43.5, 5, 2.5), taillight);
    part(const Rect.fromLTWH(16, 43.5, 5, 2.5), taillight);
  }

  static void _paintPickup(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas
      ..drawCircle(center, 13, Paint()..color = Colors.white)
      ..drawCircle(center, 10, Paint()..color = AppColors.pickup)
      ..drawCircle(center, 4, Paint()..color = Colors.white);
  }

  static void _paintDestination(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 19);
    final tip = Path()
      ..moveTo(center.dx - 11, 30)
      ..lineTo(center.dx, size.height - 2)
      ..lineTo(center.dx + 11, 30)
      ..close();
    final pin = Path.combine(
      PathOperation.union,
      Path()..addOval(Rect.fromCircle(center: center, radius: 16)),
      tip,
    );
    canvas
      ..drawPath(
        pin,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(pin, Paint()..color = AppColors.destination)
      ..drawCircle(center, 6, Paint()..color = Colors.white);
  }
}
