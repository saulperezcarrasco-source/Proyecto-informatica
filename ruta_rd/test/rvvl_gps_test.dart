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
    'pérdida de precisión y salto GPS sin velocidad no descuentan distancia',
    () async {
      final gps = MovingGps();
      final nav = NavigationController(
        route: route,
        destination: c,
        location: gps,
      )..start();
      final anchor = Coordinate(lat: a.lat + .0003, lon: a.lon);
      for (var i = 0; i < 4; i++) {
        nav.accept(LocationReading(anchor, 12, speed: 0, speedAccuracy: .85));
      }
      final held = nav.position;
      final remaining = nav.remainingMeters;
      final jump = Coordinate(lat: anchor.lat + 43 / 111320, lon: anchor.lon);
      nav.accept(LocationReading(jump, 45, speed: 0, speedAccuracy: .85));
      expect(
        nav.displayPosition,
        held,
        reason: 'No mostrar ruido como ubicación nueva si ya estaba detenido',
      );
      nav.accept(LocationReading(jump, 24, speed: 0, speedAccuracy: .55));
      expect(nav.position, held);
      expect(
        nav.remainingMeters,
        remaining,
        reason: 'El ajuste de GPS no es un avance físico de 43 m',
      );
      expect(
        nav.hasReliablePosition,
        isFalse,
        reason: 'La incertidumbre del punto retenido debe reflejar el salto',
      );
      expect(nav.accuracy, greaterThan(40));
      nav.accept(
        LocationReading(
          Coordinate(lat: jump.lat + .00002, lon: jump.lon),
          12,
          speed: .4,
          speedAccuracy: .9,
        ),
      );
      expect(
        nav.position,
        isNot(held),
        reason: 'El movimiento medido libera el punto',
      );
      expect(nav.remainingMeters, lessThan(remaining - 20));
      nav.dispose();
      await gps.fixes.close();
    },
  );
  test(
    'GPS que deriva al destino estando detenido no confirma llegada',
    () async {
      final gps = MovingGps();
      final nav = NavigationController(
        route: route,
        destination: c,
        location: gps,
      )..start();
      final anchor = Coordinate(lat: c.lat, lon: c.lon - .00018);
      for (var i = 0; i < 4; i++) {
        nav.accept(LocationReading(anchor, 5, speed: 0, speedAccuracy: .2));
      }
      final remaining = nav.remainingMeters;
      nav.accept(const LocationReading(c, 5, speed: 0, speedAccuracy: .2));
      expect(nav.arrived, isFalse);
      expect(nav.remainingMeters, remaining);
      nav.dispose();
      await gps.fixes.close();
    },
  );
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
