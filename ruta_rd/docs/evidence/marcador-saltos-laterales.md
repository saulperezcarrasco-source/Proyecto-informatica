# Saltos laterales del marcador — 1.6.4-demo+16

1/12/2026. El usuario confirma que la distancia se calcula y el problema
visible es que el punto salta de un lado a otro.

## Hallazgo reproducido

En 1.6.3 una sola comparación `away <= 12` alternaba entre posición proyectada
sobre la ruta y posición GPS bruta. En una regresión de caminata, variar el
desplazamiento lateral de 11,8 a 12,2 m (además de avanzar 1,2 m) desplazó el
marcador **12,245 m**. La prueba exige que ese movimiento pequeño no produzca
un salto lateral grande y falló antes de la corrección.

Ahora se conserva estado de ajuste a la vía. El umbral de entrada está entre
6 y 12 m, y el de salida entre 18 y 30 m según la precisión informada. Salir
realmente del margen o confirmarse un desvío libera el marcador. Volver a
entrar requiere el margen menor; no alterna en cada oscilación. No se cambia
la geometría del cálculo ni se inventan coordenadas o precisión física.

## Prueba física de esta sesión y alcance

Se conectó el RVVL 7/TMRV075G Android 16 con 1.6.3. Se registraron GPS y
distancia en archivos locales privados. El usuario aclaró que caminó **1 m**,
no los 15–20 m propuestos. Durante el intervalo posterior a la instrucción
hubo 61 posiciones, incertidumbre horizontal informada 10,22–12,58 m y una
lectura con velocidad 0,46 m/s. La distancia visible permaneció en 357 m.
Un desplazamiento de 1 m es menor que la incertidumbre GPS de esa medición;
no se interpreta como aprobación o fallo de avance en una caminata larga.

El primer intervalo rotulado caminando fue espera: el usuario aclaró que no
había comenzado. Se conserva esa corrección de fase en el registro privado;
no se presenta como caminata. La conexión USB sufrió cortes. No se publican
el recorrido, coordenadas, capturas ni número de serie del usuario.

La corrección del salto lateral está reproducida de forma determinista en
`test/navigation_marker_snap_test.dart`. Las comprobaciones físicas previas de
reposo sin red de 1.6.3 siguen documentadas en rvvl7-estabilidad-gps.md y no
sustituyen una caminata completa en esta versión.
Validación local: 94 pruebas aprobadas y análisis sin incidencias.
