import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_rd/core/models/models.dart';
import 'package:ruta_rd/features/location/location_service.dart';
import 'package:ruta_rd/features/navigation/navigation_controller.dart';
import 'package:ruta_rd/features/routing/routing_service.dart' show meters;

import 'dart:math' as math;

import 'navigation_test.dart' show MovingGps, a, c, route;

Coordinate sidePoint(double east, [double north = 50]) => Coordinate(
  lat: a.lat + north / 111320,
  lon: a.lon + east / (111320 * math.cos(a.lat * math.pi / 180)),
);

void main() {
  test(
    'caminar con ruido lateral alrededor de 12 m no hace saltar la flecha',
    () async {
      final gps = MovingGps();
      final nav = NavigationController(
        route: route,
        destination: c,
        location: gps,
      )..start();
      Coordinate? previous;
      double? initialRemaining;
      final offsets = [11.8, 12.2, 11.7, 12.4, 11.9];
      for (var i = 0; i < offsets.length; i++) {
        nav.accept(
          LocationReading(
            sidePoint(offsets[i], 50 + i * 1.2),
            10,
            speed: 1.2,
            speedAccuracy: .2,
          ),
        );
        initialRemaining ??= nav.remainingMeters;
        if (previous != null) {
          expect(
            meters(previous, nav.position!),
            lessThan(3),
            reason: 'El GPS varía menos de 2 m; la flecha no debe saltar 12 m al costado',
          );
        }
        expect(nav.position!.lon, closeTo(a.lon, .000001));
        previous = nav.position;
      }
      expect(nav.remainingMeters, lessThan(initialRemaining! - 3));
      nav.dispose();
      await gps.fixes.close();
    },
  );
  test(
    'alejarse de la ruta libera el ajuste; no vuelve a alternar en el borde',
    () async {
      final gps = MovingGps();
      final nav = NavigationController(
        route: route,
        destination: c,
        location: gps,
      )..start();
      void fix(double east) => nav.accept(
        LocationReading(sidePoint(east), 10, speed: 1.2, speedAccuracy: .2),
      );
      fix(8);
      expect(nav.position!.lon, closeTo(a.lon, .000001));
      fix(22);
      expect(meters(nav.position!, sidePoint(22)), lessThan(1));
      fix(16);
      expect(meters(nav.position!, sidePoint(16)), lessThan(1));
      fix(11);
      expect(nav.position!.lon, closeTo(a.lon, .000001));
      nav.dispose();
      await gps.fixes.close();
    },
  );
}
