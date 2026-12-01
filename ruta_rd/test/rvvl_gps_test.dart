import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_rd/core/models/models.dart';
import 'package:ruta_rd/features/location/location_service.dart';
import 'package:ruta_rd/features/navigation/navigation_controller.dart';

import 'navigation_test.dart' show MovingGps, a, c, route;

void main() {
  test(
    'traza real RVVL 7 quieto no desplaza la flecha tras confirmar reposo',
    () async {
      final gps = MovingGps();
      final nav = NavigationController(
        route: route,
        destination: c,
        location: gps,
      )..start();
      final data = jsonDecode(
        File('test/fixtures/rvvl7_stationary_relative.json').readAsStringSync(),
      ) as Map;
      final samples = data['samples'] as List;
      final anchor = Coordinate(lat: a.lat + .00045, lon: a.lon);
      Coordinate? held;
      double? remaining;
      for (var i = 0; i < samples.length; i++) {
        final s = samples[i] as Map;
        nav.accept(
          LocationReading(
            Coordinate(
              lat: anchor.lat + (s['northMeters'] as num) / 111320,
              lon:
                  anchor.lon +
                  (s['eastMeters'] as num) /
                      (111320 * math.cos(anchor.lat * math.pi / 180)),
            ),
            (s['accuracy'] as num).toDouble(),
            speed: (s['speed'] as num).toDouble(),
            speedAccuracy: (s['speedAccuracy'] as num).toDouble(),
          ),
        );
        if (i == 2) {
          held = nav.position;
          remaining = nav.remainingMeters;
        }
        if (i > 2) {
          expect(nav.position, held, reason: 'Quieto, lectura real $i');
          expect(nav.remainingMeters, remaining);
        }
      }
      nav.accept(
        LocationReading(
          Coordinate(lat: anchor.lat + .00015, lon: anchor.lon),
          10,
          speed: .4,
          speedAccuracy: .9,
        ),
      );
      expect(
        nav.remainingMeters,
        lessThan(remaining! - 10),
        reason: 'Caminar despacio debe liberar el reposo',
      );
      nav.dispose();
      await gps.fixes.close();
    },
  );
}
