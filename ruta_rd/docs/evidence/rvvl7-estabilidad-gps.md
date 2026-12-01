# Estabilidad GPS medida en RVVL 7 — 1.6.3-demo+15

1/12/2026. Se utilizó el teléfono real autorizado por el usuario, Wingtech
TMRV075G (RVVL 7), Android 16. No se inyectaron ubicaciones en él.

## Hallazgo físico y regresión

El teléfono tenía instalada 1.5.1-demo+11, anterior a las correcciones entregadas
en 1.6.1. Se actualizó sin desinstalar ni borrar datos y se concedió ubicación
precisa mientras se usa la app. Dentro de casa el receptor solicitó GPS durante
cerca de un minuto sin entregar posición. Tras acercarlo a la ventana y retomar
seguimiento, se observaron 23 satélites visibles y 10 utilizados en un snapshot.

El equipo quieto reportó velocidad cero con incertidumbre de aproximadamente
0,85 m/s: el límite anterior de 0,5 m/s liberaba el punto repetidamente. Una
captura posterior obtuvo 50 posiciones en 57 s, todas con velocidad cero:
desviación máxima respecto a la primera 1,77 m, precisión horizontal informada
10,34–12,33 m, incertidumbre de velocidad 0,187–0,696 m/s. Son medidas reales de
ruido con el teléfono quieto, no precisión absoluta frente a una referencia.

Se anonimizó la traza restando el origen y conservando únicamente desplazamientos
relativos en metros, precisión, velocidad e intervalos. No se publican coordenadas
ni número de serie. La prueba de regresión falló con 1.6.1 en la lectura real 7 y
pasó con la corrección. Conserva una prueba de liberación al caminar a 0,4 m/s.
La suite completa tiene 90 pruebas aprobadas y el análisis no detectó incidencias.

## Corrección

La incertidumbre moderada (hasta 1,5 m/s) permite confirmar reposo tras tres
lecturas consecutivas con velocidad <=0,2 m/s dentro del radio de ruido. Los
receptores con incertidumbre <=0,5 conservan respuesta inmediata. Velocidad de
movimiento o desplazamiento que supera el radio permiten volver a actualizar.
Se reinicia confirmación tras mala precisión o interrupción larga. El diagnóstico
muestra lecturas recientes, retenciones por reposo y cambios de posición fiable.

La incertidumbre es una estimación estadística del receptor, no un indicador
binario de que el GPS funcione o falle; consultar
[Location de Android](https://developer.android.com/reference/android/location/Location).
No se modifica ni promete mejorar la precisión física del receptor.

## Segundo caso encontrado en el teléfono

La comprobación intermedia de 1.6.2 mantuvo el punto al principio, pero luego
registró 352 → 309 m estando el teléfono quieto. No se declaró aprobada. Hubo
una actualización de posición frente a lecturas que seguían mostrando reposo.
Se añadieron regresiones de pérdida de precisión, salto de 43 m y falsa llegada;
ambas fallaron con 1.6.2 y pasan con 1.6.3. Suite final: 92 pruebas aprobadas,
análisis sin incidencias.

Ahora se conserva reposo confirmado mientras llegan lecturas recientes de
velocidad cero, aunque empeore la precisión de posición. Un salto geométrico
no representa avance. La incertidumbre del punto retenido incluye su separación
respecto a la lectura actual y, si supera 35 m, se indica última posición conocida.
La prueba incluye liberación del ancla al recibir velocidad de movimiento.

También se detectó que `svc data` no desactiva los datos en este Android 16:
la SIM de datos activa es otra suscripción. Se verificó el comando admitido
`cmd phone data disable`, obteniendo la suscripción activa deshabilitada y
`Active default network: none`, y se restauró con `enable`. La primera
comprobación intermedia fue con Wi-Fi apagado, sin afirmar desconexión total.

## Verificación final aprobada en el teléfono

**PASS con el APK normal 1.6.3-demo+15, en el RVVL 7 real quieto junto a una
ventana**, tras adquirir señal. Wi-Fi apagado, datos de la suscripción activa
apagados y Android confirmó `Active default network: none`. Durante la ventana
de medición las lecturas nativas aumentaron de 17 a 51 (+34), las retenidas por
reposo de 16 a 50 y las actualizaciones de posición fiable permanecieron en 1.
La distancia permaneció **352 → 352 m**. No era una pantalla detenida ni GPS
simulado: siguieron llegando posiciones físicas sin internet.

El diagnóstico final mostró velocidad cero, incertidumbre de velocidad 0,146
m/s y precisión horizontal informada de 3,79 m; la app mostraba ±8 m al incluir
la separación del punto retenido. Son estimaciones del receptor, no una medida
de error absoluto contra una referencia de terreno. Esta prueba valida reposo
con GPS ya adquirido; no acredita arranque en frío sin red en interiores.

El APK normal del emulador también pasó: 209 → 96 → 0 m con movimiento simulado,
209 m estables en reposo, llegada, diagnóstico, reanudación y pausa manual.
Ambos dispositivos tienen el mismo APK, comprobado por SHA256. 92 pruebas
locales y análisis sin incidencias. Sin cierres AndroidRuntime detectados en la
revisión del teléfono. Se restauraron Wi-Fi, datos activos y mantener pantalla
encendida por USB a los valores originales; quedó abierta la app normal con
la ruta, fuera del seguimiento GPS de prueba. Se conservaron datos y favoritos.

Código compilado: `746959f2e1fc4d0be890434981c6e02d80f1ef74`.
APK universal: 208.777.350 bytes; SHA256
`9e9c9e4e1185079d2ec4d4e323a44d3ee576871e18d68de0a77cfca22eb11be6`.
Firma, ARM32/ARM64/x64 y alineación ZIP/ELF de 16 KB aprobadas.

## Alcance

El usuario confirmó teléfono quieto y posteriormente junto a una ventana. No
puede caminar con el USB conectado; una caminata física completa no se presenta
como verificada. Los archivos originales y capturas que podrían revelar el lugar
del usuario permanecen en una carpeta local ignorada, sin subirlos a GitHub.
