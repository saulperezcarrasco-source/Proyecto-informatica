# Estabilidad GPS medida en RVVL 7 — 1.6.2-demo+14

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

## Alcance

El usuario confirmó teléfono quieto y posteriormente junto a una ventana. No
puede caminar con el USB conectado; una caminata física completa no se presenta
como verificada. Los archivos originales y capturas que podrían revelar el lugar
del usuario permanecen en una carpeta local ignorada, sin subirlos a GitHub.
