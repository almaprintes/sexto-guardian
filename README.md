# El sexto guardián 0.18.37
Modo foto: toca la cámara bajo el engranaje (P en ordenador). La imagen se captura sin HUD; encuadra, acerca, desplaza, activa o desactiva personaje, guía y firma. Guarda el PNG localmente o usa Compartir si el navegador lo permite. Salir recupera la cámara y la partida.
Selección de los cinco guardianes antes de iniciar la partida. Se recuerda la última elección.
Apertura horizontal inmediata con animación de Godot, icono de Aetheria y progreso de descarga.
Luz volumétrica bajo el follaje y cuatro variantes articuladas con texturas de las vistas originales.
Árboles con fustes curvos, raíces ensanchadas, ramas cónicas y follaje anclado.
Pradera densa, corteza estriada y claros de sol en las sombras del bosque.
Bosque mixto, sotobosque y pradera con detalle local reutilizable.
Prioridad táctil de las acciones y liberación segura del zoom en Safari.
Compañeros ocultos con vínculo y viaje activos. Hierba curva de punta fina. Botones de acción de cristal translúcido.
Pinza web con lectura directa y marcador de aumento. Detalle fino de pradera, piedra y corteza.
Pinza en la vista de juego, enfoque adaptado a todas las distancias y paisaje de tonos más suaves.
Retratos, controles e iluminación ambiental. Desenfoque progresivo desde 48 m de distancia de visión.
Escalada de arcos · Apoyos en las dovelas, cadera adaptada a la pendiente y transición a pie.
Hugo · Flexión centrada en los codos y balanceo de carrera ajustado.
Hugo · Nueva geometría trazada desde las tres vistas, atlas de vestuario, guantes y botas propios.
Hugo · Malla con 13 huesos y pesos de deformación en hugo.scn. El equipo conserva sus anclajes.
Hugo · Rostro continuo, luz diferenciada por material, rizos y pliegues suavizados.
Hugo · Piernas articuladas más largas, hombros más estrechos, rostro y rizos revisados. Faldones independientes y faja con inercia.
Hugo · Versión tridimensional con rizos trazados por mechones, chaqueta con capucha, bandolera, faja, pantalones plegados y sable. Conserva los anclajes del equipo y las expresiones.
En Gráficos, toca Personaje para alternar entre el guardián original y los cinco aspectos familiares. La elección se guarda con los ajustes.
Separa dos dedos en la vista para acercar la cámara y júntalos para alejarla.
Desde la cara exterior del capitel, pulsa Agarrar y sube por el arco. En vuelo mantén Subir o Bajar para cambiar de altura. Brisa suave en las copas.
Escalada de fachadas y salto de alcance. Saltar busca una presa superior, Soltar deja caer al guardián. El toldo y el tejado sirven de apoyo.
Árboles del Alba. Los racimos de hojas se recortan en tres superficies curvadas por grupo. El viento recorre la pradera y agita las puntas con una segunda oscilación. Se comparte una textura de 256 px con mipmaps.
Pradera con textura compartida, vetas de madera, juntas erosionadas y copas simplificadas. En reposo el guardián respira y desplaza el peso sin mover las botas.
Carrera con impulso de rodilla, recogida del talón y rotación de hombros. En Auto, la distancia solo aumenta con siete segundos a 59 FPS o más.
Silueta de carrera y vestuario revisados. La resolución 3D baja en pasos del 6 % tras dos segundos por debajo de 57 FPS, hasta un 18 %. Recupera un paso tras diez segundos a 59 FPS o más. Los controles conservan su resolución.
Retrato animado, proporciones revisadas y contornos de tinta. Las sombras direccionales se activan desde 56 m. Bajo conserva la sombra de contacto.
Guardián del Alba. Chaqueta con faldones, rosa astral, cuero, galones y bufanda de dos puntas. El vestuario sigue el esqueleto original y conserva los anclajes del equipo.
El compañero evoluciona cada 250 metros recorridos fuera de combate y guarda el progreso cada 25 m. Desde el halcón usa Volar o Aterrizar para desplazarte a baja altura. La proximidad de rivales desactiva los beneficios de viaje.
La alforja solo muestra objetos obtenidos, en bolsillos de seis. Toca una pieza para inspeccionarla y equiparla. En tierra puedes golpear, dar patadas y defenderte sin objetivo. El alcance se comprueba al impactar.
Gráficos → Ultra (120 m manual) activa un ciclo de 24 minutos de juego. El reloj se pausa en los menús. Auto mantiene luz diurna con nubes suaves.
Pradera del Alba. Demo 3D de exploración individual en Godot 4.8 estable, GDScript y Compatibility. El personaje articulado es provisional. Entrenamiento de combate local, sin conexión multijugador.
En la pradera puedes atacar libremente. Los enemigos reaccionan al acercarte. Puedes retirarte con el botón o alejándote del puesto. Al retirarte o perder, sal a más de 5,2 m del puesto para reactivar el encuentro. Los duelos de entrenamiento siguen siendo voluntarios.
La marcha y la carrera usan fases de apoyo y recuperación según la distancia. La cabeza compensa el giro del pecho, los mechones reaccionan a la aceleración y la bufanda cuelga de una cadena de diez tramos con gravedad y resistencia del aire.
Los pies se apoyan en las caras de las piedras y la sombra se dibuja sobre el escenario. Las bases cuadradas de las columnas bloquean también las esquinas. Puedes saltar por encima, aterrizar en la parte superior y volver a saltar desde ella. Los troncos y pilares siguen bloqueando el paso.
Puedes subir andando por el lado bajo de una roca si el desnivel es pequeño o la pendiente es suave. Pulsa Salto y, en el aire, Impulso para ganar hasta 49 cm adicionales. El segundo impulso se recupera con el siguiente salto desde el suelo. El anillo turquesa muestra la recarga de la esquiva y se ilumina en dorado al estar lista. Solo se puede esquivar con apoyo.

En vertical se pausa el juego. La web solicita orientación horizontal al instalarse y reserva los márgenes de seguridad para los controles.

En horizontal, mantén pulsado y arrastra en la izquierda para caminar. Arrastra en la derecha para girar la cámara. El recorrido del joystick regula la marcha y la carrera. Pulsa Salto o Esquiva (recarga de un segundo, en la dirección del movimiento o hacia delante). En ordenador usa espacio para saltar, Mayús para esquivar, WASD y arrastra con el ratón. Toca Gráficos para cambiar la distancia. Volver al inicio te sitúa en el centro.

El modo automático arranca en 64 m y ajusta en pasos de 8 m entre 24 y 120 según los FPS observados. Tres muestras por debajo de 29 reducen la carga. Siete de 53 o más aumentan el detalle. El terreno y los hitos se conservan. Se activan grupos de objetos en celdas de 16 m con margen de 11 m, y la hierba usa el 42 % del radio. Los perfiles manuales son 32, 64 y 112 m. Se guarda la selección en user://vista.cfg.

Para validar y exportar con las plantillas oficiales:
```
godot --headless --import
godot --headless -s test.gd
mkdir -p ../web
godot --headless --export-release Web ../web/index.html
python3 mobile.py ../web/index.html
python3 -m http.server 8080 --directory ../web
```
Abrir http://localhost:8080. Para publicar, GitHub Pages debe estar configurado con GitHub Actions en el repositorio de este proyecto. La rama de publicación es main.

El cielo es una ilustración panorámica original. El entorno, la ciudad y el avatar son geometría procedural. Godot Engine se distribuye bajo licencia MIT. https://godotengine.org/license/

## Escalada

Desde el inicio, avanza hacia el muro a la izquierda del camino. Busca pequeñas grietas en el muro y las juntas entre los bloques de las seis columnas. Un rastro tenue de magnesio señala los apoyos. El personaje alterna las extremidades y ajusta la cadera al alcance de las manos y los pies. La vía del muro serpentea por la cara marcada. En las columnas puedes agarrarte por las cuatro caras y las aristas. Mantén el joystick a izquierda o derecha para rodearlas. Cada paso lateral termina con los cuatro apoyos colocados. Acércate desde el suelo o durante un salto y pulsa Agarrar (E). Lleva la palanca al borde superior o inferior para subir o bajar. El arco dorado cambia a turquesa cuando el recorrido vertical alcanza el 94 %. Desplaza el peso a los lados sin resbalar sobre la presa y suelta el joystick para quedarte colgado. Mantén arriba para superar el borde. Saltar (espacio) impulsa hacia atrás y Soltar (Mayús) deja caer al personaje. Al llegar arriba vuelven los controles normales.

## El pacto de las cinco estrellas

Reto opcional de la Pradera del Alba. Recoge las estrellas en cualquier orden pasando a su lado. Hay una sobre el camino, otra sobre el muro y una en lo alto de una columna de cada arco. La flecha apunta hacia la estrella pendiente más cercana en relación con la cámara. La distancia incluye la altura. La brújula cede el sitio a los controles mientras escalas.

Al completar el pacto, las esquivas dejan una estela de estrellas doradas. La velocidad y el tiempo de recarga se mantienen. El progreso se guarda en user://pacto.cfg, independiente de los gráficos. Volver al inicio conserva las estrellas. El almacenamiento es local a la instalación o al navegador.

## Entrenamiento de combate

Desde el inicio sigue el camino. El muñeco con sombrero de paja está a la derecha, justo después de la estrella del camino. Los botones aparecen a menos de 6 m. Fijar (Q) orienta al guardián y la cámara hacia el muñeco. Puedes mover la cámara manualmente y liberar el objetivo con el mismo botón. La fijación se cancela al alejarse o al escalar.

Acércate hasta que aparezca «¡En alcance!» y pulsa Golpe (F) tres veces. Se pueden anticipar las siguientes pulsaciones. Cada impacto comprueba el alcance y la dirección. El combo de puños suma 60 puntos (12, 16 y 32). Pulsa Patada (G) tres veces para golpear con la izquierda, luego con la derecha y rematar con una patada de media vuelta (14, 18 y 36). Cambiar de botón inicia la otra secuencia. Cada remate provoca un destello circular y un retroceso mayor del muñeco. El muñeco recupera sus 100 puntos tras caer. Saltar o esquivar interrumpe el ataque. El entrenamiento es independiente del pacto.

Al reunir las cinco estrellas, cada esquiva despliega cinco cintas de luz desde la espalda y una lluvia de estrellas que se apaga al terminar. Las partidas de la versión anterior conservan la recompensa.

## Animación de combate y primera revisión visual

Los puños describen un gancho con el codo flexionado y la mano contraria junto a la cara. La patada se prepara por fuera y barre hacia el muñeco mientras pivota el pie de apoyo. En el remate, el talón izquierdo barre de izquierda a derecha. Los hombros, la cadera y el pie derecho acompañan el giro sin detenerse en el impacto. El movimiento de la cámara es independiente. Se conservan el daño y el ritmo de los combos.

El guardián lleva chaqueta entallada, hombreras y protecciones articuladas. La pradera incorpora variación de luz en la vegetación y estrellas doradas en la clave de los arcos.

## Duelos en la pradera

Pulsa Duelos en la parte superior izquierda mientras estés en el suelo. El Centinela del Alba abre el combate. Tras vencerlo recuperas la vida y entra Colmillo de Ónice, que esquiva hacia atrás y prepara los ataques más rápido. Los combates son locales contra la IA. La cámara fija al rival al entrar. Puedes liberarla con Fijar/Liberar (Q). El muñeco sigue disponible fuera del duelo.

El aviso de ataque se llena hasta el impacto. Mantén Guardia (B) frente al rival para bloquear o levántala en los últimos 0,22 segundos para dejarlo aturdido durante 1,3 segundos. Durante un golpe propio hay que esperar a que termine para cubrirse. También puedes salir de la trayectoria, saltar o esquivar. El rival quita 14 puntos con un ataque normal y 24 con el fuerte. Al terminar o tocar Salir del duelo se recupera la posición de exploración y se conserva el progreso del pacto.

## Daño flotante

Cada impacto confirmado muestra su propia cifra con contorno oscuro. Los puños usan amarillo y las patadas turquesa. Los remates tienen mayor tamaño y duran 1,25 segundos. El resto dura un segundo. Las cifras se alternan a ambos lados del impacto y siguen visibles aunque termine el duelo.

## Progreso del guardián

Toca el nivel en la esquina superior izquierda fuera del combate para asignar puntos o recuperarlos gratis. Ganar al Centinela concede 40 XP, a Colmillo 60 XP y a la patrulla 50 XP. Cada rival derrotado cuenta una sola vez por encuentro, incluso si sales antes de la siguiente ronda. El muñeco, las retiradas y las derrotas no dan XP.

El primer nivel cuesta 100 XP y cada siguiente, 20 más. El excedente se conserva. Cada nivel concede un punto. Puños y Patadas suman 1 de daño a cada impacto de su tipo por punto. Vitalidad añade 5 de vida inicial por punto en cada combate. El juego guarda las victorias y las mejoras en el almacenamiento local de la aplicación, por separado del pacto y de los gráficos. No hay sincronización entre dispositivos.

## Encuentros de la pradera

Sigue el camino inicial hacia el norte. Tras el primer arco encontrarás al Centinela (nivel 1, 50 XP), después a Ala de niebla (nivel 3, 75 XP) y al fondo, tras el último arco, al Rey de brasa (nivel 7, 180 XP). Al sur, tras el arco del camino opuesto, se encuentra la Reina astral (nivel 5, 130 XP).

Los alados se desplazan rápido y retroceden antes de volver a atacar. Los jefes lanzan un golpe fuerte cada dos ataques y aceleran al perder la mitad de su vida. Los rivales comunes vuelven tras 30 segundos y los jefes tras 60. El tiempo cuenta mientras estás a más de 10 m del puesto.

## Vida, críticos y objetos

La vida se mantiene entre encuentros durante la partida. Se recupera 1 punto cada 3 segundos fuera de combate. Tras una derrota vuelves con el 25 %. Al iniciar la aplicación empiezas con la vida máxima.

Cada golpe acertado tiene un 10 % de probabilidad de infligir el doble de daño. Acércate a menos de tres metros y toca el cristal para recogerlo. Reúne los diez cristales azules del camino para sumar un punto porcentual permanente por cristal. Las bayas rojas se recogen automáticamente a 1,2 metros si falta vida, curan hasta 12 puntos si estás herido y reaparecen a los 90 segundos.

Al acercarte, una cartela con un emblema dorado y destellos señala cada cristal. Toca el cristal entre las dos marcas laterales.
El daño recibido aparece en rojo sobre el guardián y muestra la vida perdida tras cada impacto.

## Mochila y botín

Toca el cofre a menos de 6 m para guardar todo su contenido. Cada victoria deja mineral o pluma y un 35 % de probabilidad de guantes o botas. Los jefes garantizan equipo. En entrenamiento los cofres esperan al volver a la pradera. El botín sin recoger dura la sesión.
Los cofres muestran el icono del mineral solo si ya lo tienes.

Común, inusual, raro, épico y legendario tienen probabilidades del 49 %, 30 %, 15 %, 5 % y 1 %. En jefes, raro 55 %, épico 33 % y legendario 12 %. Cada cofre comparte una rareza. En Mochila, junto a Duelos, equipa guantes o botas para sumar de 1 a 5 puntos por puñetazo o patada antes del crítico. El inventario y la selección se guardan en local. Los materiales se acumulan para uso futuro.

## Aspecto del equipo

Al equipar una pieza en Mochila se sustituye el modelo de ambas manos o ambos pies. Las piezas comunes tienen refuerzos de acero, las inusuales añaden bandas verdes y las raras incorporan runas azules que brillan al atacar. Las épicas dejan chispas violetas y las legendarias combinan tres alas doradas con una estela de brasas más larga. Al quitar el equipo vuelve la ropa original.

## Arte de interfaz

Mochila, Guardián y Gráficos comparten el marco de las cinco estrellas. El [prompt para Dots](DOTS.md) describe la colección y sus identificadores.

En Mochila, toca los huecos de guantes y botas junto a la silueta para abrir el primer bolsillo con esa pieza. Los candados indican espacios futuros.

## Guantes de Dots v2

En Mochila → Guantes toca el icono para inspeccionar cada familia. Las miniaturas y los efectos proceden del lote v2. Las vistas ampliadas se derivan de los originales de 512 px. El modelo articulado interpreta las vistas de referencia con geometría propia. Se mantienen los identificadores 10–14 y los bonus de +1 a +5.

Los guantes equipados utilizan cinco mallas propias. El atlas de Forja procede de las vistas de dorso, palma y lateral del paquete Dots v2. Las hojas, filos y plumas tienen volumen y se reflejan entre ambas manos.

## Botas de Dots v2

En Mochila → Botas toca una familia para ver su ficha. Los IDs 15–19 conservan los bonus de +1 a +5 por patada. La caña sigue la rodilla y el pie sigue el tobillo. Las mallas utilizan las tres vistas del lote de botas y las piezas laterales se reflejan en la pierna opuesta. Las estelas épica y legendaria se mantienen.
La pradera alcanza 84 m de radio. La brújula señala la posada exterior al norte. Hay 16 farolas y hasta 14 hojas en vuelo o reposo.
