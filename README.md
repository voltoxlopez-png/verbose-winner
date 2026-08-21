# Control de Gastos 💰

App de Android (tu primera app) para llevar el control de tus gastos mensuales,
definir un presupuesto y ver cuánto te queda disponible para ahorrar.

## ¿Qué hace la app?

- Definís un **presupuesto mensual** (tocando el ícono ✏️ arriba).
- Registrás cada gasto con **monto, categoría y una descripción opcional**
  (botón `+`).
- La pantalla principal muestra:
  - Una barra de progreso con lo gastado vs. el presupuesto (se pone
    amarilla al 80% y roja al superarlo).
  - Cuánto tenés **disponible** (o cuánto te **excediste**).
  - Un desglose de **gastos por categoría**.
  - La lista de **movimientos recientes del mes**, con opción de eliminar.
- Los gastos se reinician automáticamente cada mes calendario (se guardan
  todos en la base de datos, pero la pantalla principal solo te muestra el
  mes en curso).

## Tecnología usada

- **Kotlin** + **Jetpack Compose** (Material 3) para toda la interfaz.
- **Room** para guardar los gastos en una base de datos local en el celular.
- **DataStore** para guardar el presupuesto mensual.
- **Navigation Compose** para moverte entre la pantalla principal y la de
  "nuevo gasto".
- Arquitectura simple tipo MVVM: `data/` (entidades, DAO, repositorio),
  `ui/` (ViewModel y pantallas).

Es el stack moderno recomendado por Google hoy en día para apps 100% Android
(sin necesidad de multiplataforma), así que es un buen punto de partida para
aprender.

## Cómo abrir y correr el proyecto

1. Instalá [Android Studio](https://developer.android.com/studio) (versión
   Hedgehog o más nueva).
2. Abrí este proyecto: `File → Open` y seleccioná la carpeta raíz
   (`verbose-winner`).
3. Esperá a que sincronice Gradle (la primera vez descarga dependencias,
   puede tardar unos minutos).
4. Conectá un celular Android con "Depuración USB" activada, o creá un
   emulador desde `Device Manager`.
5. Tocá el botón ▶️ Run.

También podés compilarlo por terminal, parado en la carpeta raíz:

```bash
./gradlew assembleDebug
```

El APK queda en `app/build/outputs/apk/debug/app-debug.apk`.

> **Nota:** este proyecto se armó en un entorno sandbox sin acceso al
> repositorio de Google Maven, así que el código no se pudo compilar acá
> mismo. Fue revisado a mano con cuidado, pero al abrirlo por primera vez en
> Android Studio puede aparecer algún detalle menor a ajustar (por ejemplo,
> versiones de Gradle/AGP si tenés una instalación distinta). Si ves algún
> error al sincronizar, contame el mensaje y lo corregimos.

## Estructura del proyecto

```
app/src/main/java/com/controlgastos/app/
├── MainActivity.kt              # Punto de entrada + navegación
├── data/
│   ├── CategoriaGasto.kt        # Enum con las categorías (comida, transporte, etc.)
│   ├── Gasto.kt                 # Entidad de Room (un gasto)
│   ├── GastoDao.kt              # Consultas a la base de datos
│   ├── AppDatabase.kt           # Configuración de Room
│   ├── PreferenciasManager.kt   # Guarda el presupuesto mensual (DataStore)
│   └── GastosRepository.kt      # Une la base de datos y las preferencias
└── ui/
    ├── GastosViewModel.kt       # Lógica de la pantalla (totales, altas, bajas)
    ├── theme/                   # Colores y tipografía (Material 3)
    └── screens/
        ├── HomeScreen.kt        # Pantalla principal
        └── AddExpenseScreen.kt  # Formulario para agregar un gasto
```

## Ideas para seguir mejorándola (a tu ritmo)

- Historial de meses anteriores (no solo el mes actual).
- Gráfico de torta por categoría.
- Notificación cuando te acercás al límite del presupuesto.
- Editar un gasto ya cargado (hoy solo se puede borrar).
- Exportar los gastos a un archivo CSV o Excel.
- Categorías personalizadas, creadas por vos.

Decime cuál de estas (u otra idea) querés que agreguemos primero y seguimos
perfeccionándola juntos.
