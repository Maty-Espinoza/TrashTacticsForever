# Trash Tactics Forever

Addon para **WoW Forever** (cliente 1.60.1, `Interface: 16001`) pensado para tanques:

- **Mapa de la mazmorra** con cada pack de trash y cada jefe, en el orden de la ruta.
- **Tácticas por pack:** qué hace cada mob, a quién matar primero y qué se viene si cargas.
- **Loot que te sirve:** compara el loot de cada jefe con tu equipo y tus bolsas, según el perfil que elijas
  (raza, clase y rol). Los nodos con alguna mejora se marcan en verde.
- **Rango de aggro antes del pull:** un indicador bajo tu personaje y un brillo en los nameplates de los
  enemigos que te atacarían (rojo) o que están al borde (amarillo).

Primera mazmorra: **Sima Ígnea (Ragefire Chasm)**.

## Instalación

Descarga el zip del [último release](https://github.com/Maty-Espinoza/TrashTacticsForever/releases/latest) y descomprímelo en la carpeta `Interface/AddOns` de tu instalación de WoW Forever. Debe quedar `Interface/AddOns/TrashTacticsForever/TrashTacticsForever.toc`.
Cada commit en `main` publica un release nuevo de forma automática.

## Uso

- `/ttf` abre la ventana.
- `/ttf aggro` activa o desactiva el rango de aggro.

## Addons opcionales

- **AtlasLoot (Forever):** si está instalado, el loot de los jefes se lee desde sus tablas en el juego.
  No copiamos sus datos (son GPL). Sin AtlasLoot se usa una lista mínima propia.
- **Pawn (+ Pawn Forever):** si está instalado y el perfil está en "Automático", también se usa su veredicto de mejora.

## Límites de la API de Forever

Forever usa la API moderna (Midnight), que restringe a los addons:

- No se puede dibujar en el mundo 3D ni resaltar siluetas: el "área" es un indicador en pantalla y el resaltado va en los nameplates.
- Los addons no saben dónde están los enemigos, solo si están dentro de ciertos tramos de distancia
  (unas 10, 25 con Carga y 28 yardas). Por eso el rango es aproximado.
- En combate esas mediciones están bloqueadas, así que el indicador se oculta al entrar en combate.
- No se puede calcular qué mobs están cerca de otro mob. Lo que se viene al cargar está escrito a mano en los datos de cada pack.
- Dentro de las mazmorras el juego esconde a los addons el nombre de los enemigos, así que el pack se elige en el mapa.

## Datos por verificar

Las tácticas, niveles y habilidades del trash de Ragefire Chasm en `Data/RagefireChasm.lua` son un borrador.
Hay que confirmarlos en el juego y corregirlos ahí. El radio de aggro usa la regla clásica:
unas 20 yardas a igual nivel, una yarda más o menos por nivel de diferencia.

## Pruebas

`lua5.1 tests/run.lua` prueba la lógica (radio de aggro, perfil, lectura de AtlasLoot, datos) con una API simulada.
Lo visual hay que probarlo en el juego.
