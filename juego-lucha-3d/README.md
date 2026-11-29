# Lucha Bestial 3D 🐉

Prototipo de juego de lucha 3D inspirado en **Bloody Roar**: dos
luchadores, golpes y patadas, bloqueo, y una barra que al llenarse te deja
**transformarte en bestia** por unos segundos (más fuerza y velocidad).

## Por qué este alcance

Replicar Bloody Roar 4 tal cual (modelos 3D detallados, animaciones
esculpidas a mano, varios personajes y escenarios) es un proyecto de meses
para un equipo completo. Esto es un **prototipo jugable de verdad** con el
mismo esqueleto de juego (arena 3D, combate, transformación, cámara que
sigue la pelea, IA rival, controles táctiles para Android) pero con
luchadores hechos de formas simples (cajas y esferas) en vez de modelos
esculpidos. Es una base real sobre la que se puede seguir agregando
personajes, animaciones y arte.

## Cómo se juega

- **Objetivo:** bajar la vida del rival a 0, o tener más vida cuando se
  acaba el cronómetro (60 segundos).
- **Transformación:** la barra chica debajo de la vida se llena peleando
  (golpeando y recibiendo golpes). Al llenarse, el botón 🔥 te transforma
  en bestia por 8 segundos: más daño y más velocidad.
- **Bloqueo:** reduce el daño recibido en un 70% mientras lo mantenés
  apretado.

### Controles en PC (para probar en el editor de Godot)

| Acción | Tecla |
|---|---|
| Moverse | A/D o flechas ← → |
| Golpe | J |
| Patada | K |
| Bloquear (mantener) | L |
| Transformar | Espacio |

### Controles táctiles (cuando corre en el celular)

Botones en pantalla: ◀ ▶ para moverse, 👊 golpe, 🦵 patada, 🛡 bloquear
(mantener presionado), 🔥 transformar.

## Tecnología usada

- **Godot Engine 4.2** (motor de juegos gratuito y de código abierto, con
  buen soporte de exportación a Android).
- Todo el juego (arena, luchadores, cámara, interfaz, controles) se
  construye **por código** (GDScript) en vez de armar las escenas a mano
  en el editor. Esto lo hace más fácil de leer, versionar y seguir
  modificando con texto, sin depender de archivos binarios de assets.

## Estructura del proyecto

```
juego-lucha-3d/
├── project.godot          # Configuración del proyecto
├── icon.svg                # Ícono del proyecto
├── scenes/
│   └── Main.tscn           # Escena mínima: solo carga Main.gd
└── scripts/
    ├── Main.gd             # Arena, cámara, ronda, controles, pega todo
    ├── Fighter.gd          # Luchador: cuerpo, movimiento, combate, transformación
    ├── AIController.gd     # Decide qué hace la CPU en cada momento
    └── HUD.gd               # Barras de vida/transformación, botones táctiles, resultado
```

## Cómo abrirlo y probarlo

1. Descargá [Godot Engine 4.2 o más nuevo](https://godotengine.org/download)
   (versión "Standard", no hace falta la de .NET).
2. Abrí Godot, `Importar`, y seleccioná la carpeta `juego-lucha-3d`
   (el archivo `project.godot`).
3. Tocá ▶️ (Ejecutar) arriba a la derecha. Vas a poder jugar con teclado
   directamente en tu computadora.

### Para generar el APK de Android

1. En Godot: `Editor → Administrador de plantillas de exportación`,
   descargá las plantillas de exportación para tu versión.
2. Instalá el [Android SDK command-line tools](https://developer.android.com/studio#command-tools)
   y configurá la ruta en `Editor → Configuración del editor → Exportar →
   Android`.
3. `Proyecto → Exportar`, agregá un preset "Android", y `Exportar como…`
   para generar el `.apk`. Instalalo en tu celular (puede que tengas que
   habilitar "Orígenes desconocidos").

> **Nota:** armé todo este proyecto en un entorno sandbox sin Godot
> instalado y sin acceso de red para descargarlo, así que no pude abrirlo
> ni correrlo acá para verificarlo visualmente. Revisé el código línea por
> línea (paréntesis balanceados, nombres de API de Godot 4 correctos,
> indentación con tabs), pero al abrirlo por primera vez puede que algún
> detalle de la interfaz (posición de botones, por ejemplo) necesite un
> ajuste fino. La lógica del juego (combate, IA, transformación, cámara)
> es la parte más importante y debería funcionar tal cual.

## Ideas para seguir mejorándolo

- Reemplazar las formas simples por modelos 3D con animaciones (importados
  desde Blender en `.glb`).
- Agregar más personajes para elegir, cada uno con su propia bestia.
- Combos (encadenar golpe + golpe + patada con un remate especial).
- Joystick analógico en vez de botones ◀ ▶.
- Sonidos de impacto y música.
- Modo dos jugadores en la misma pantalla.

Decime cuál de estas probamos primero.
