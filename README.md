# Arsenal Memory

Juego de parejas (4x5 cartas / 10 parejas) desarrollado en **Flutter** como práctica evaluable de la **UD03 · Componentes**, usando estado local con `setState`, navegación con `go_router` y persistencia del ranking en **Firebase Realtime Database** mediante `package:http`.

---

## Flujo de navegación

```mermaid
flowchart LR
  Splash["/ (SplashScreen)"] -->|1s| Onboarding["/onboarding (OnboardingScreen)"]
  Onboarding -->|Saltar / Empezar| Home["/home (HomeScreen)"]
  Home -->|Jugar| Juego["/juego (JuegoScreen)"]
  Home -->|Ranking| Ranking["/ranking (RankingScreen)"]
  Home -->|Tutorial| Onboarding
  Home -->|Más| Mas["/mas (MasScreen)"]
  Juego -->|Ver ranking| Ranking
```

---

## Pantallas y componentes

| Pantalla / Widget | Ruta | Qué hace |
| :--- | :--- | :--- |
| `SplashScreen` | `/` | Pantalla inicial (`StatefulWidget`) que espera 1 segundo en `initState()` y navega con `pushReplacement('/onboarding')`. |
| `OnboardingScreen` | `/onboarding` | Tutorial de 3 pasos con `PageView` y `PageController` (liberado en `dispose()`), botón **Saltar** y botón **Siguiente / Empezar**. |
| `HomeScreen` | `/home` | Menú principal (`StatelessWidget`) con accesos a **Jugar**, **Ranking**, **Tutorial** y **Más**. |
| `JuegoScreen` | `/juego` | Pide y valida el nombre del jugador mediante un `Form`, muestra el tablero 4x5 en un `GridView.builder` sin scroll y gestiona los intentos, las parejas y el diálogo de fin de partida. |
| `RankingScreen` | `/ranking` | Carga las partidas guardadas desde Firebase ordenadas de menos a más intentos, con opción de recarga manual. |
| `MasScreen` | `/mas` | Muestra los datos del autor y la información de la práctica. |
| `CartaWidget` | — | Widget reutilizable que encapsula el `GestureDetector` y el aspecto visual de cada carta (boca abajo, destapada o emparejada). |

---

## Lógica del juego y control de trampas

1. **Barajado aleatorio**: en cada partida nueva o reinicio se duplican las 10 imágenes en `imagenesCartas`, se crean los 20 objetos `Carta` y se desordenan con `..shuffle()`.
2. **Bloqueo de tercera carta**: si las dos cartas destapadas no coinciden, se activa `bloqueado = true` durante `800 ms` (`Future.delayed`). Mientras `bloqueado` sea `true`, pulsar otra carta no hace nada. Tras la espera se comprueba `if (!mounted) return;` por si el jugador ha salido de la pantalla.
3. **Bloqueo de doble toque y cartas resueltas**: `if (carta.bocaArriba || carta.emparejada) return;` evita que pulsar dos veces la misma carta la empareje consigo misma o sume intentos.
4. **Conteo de intentos y fin de partida**: cada par de cartas distintas destapadas suma `1` intento. Al cumplirse `cartas.every((c) => c.emparejada)`, la partida se guarda y se muestra el `AlertDialog` de victoria.

---

## Persistencia en Firebase Realtime Database

El servicio `FirebaseService` (`lib/services/firebase_service.dart`) conecta la app con Firebase Realtime Database usando `package:http`:

- **Guardar partida (`guardarPartida`)**: al completar las 10 parejas envía un `POST` a `/partidas.json` con el JSON `{ "jugador": ..., "intentos": ... }`.
- **Consultar ranking (`getPartidas`)**: envía un `GET` a `/partidas.json`, convierte cada entrada con `Partida.fromJson` y ordena la lista de menor a mayor número de intentos. Si no hay conexión, devuelve el respaldo local `ranking` en memoria.
- **Permiso Android**: `android/app/src/main/AndroidManifest.xml` incluye `<uses-permission android:name="android.permission.INTERNET"/>`.

---

## Estructura del proyecto

```text
lib/
├── main.dart
├── config/
│   ├── router/app_router.dart
│   └── theme/app_theme.dart
├── models/
│   ├── carta.dart
│   └── partida.dart
├── services/
│   └── firebase_service.dart
└── presentation/
    ├── screens/
    │   ├── splash_screen.dart
    │   ├── onboarding_screen.dart
    │   ├── home_screen.dart
    │   ├── juego_screen.dart
    │   ├── ranking_screen.dart
    │   └── mas_screen.dart
    └── widgets/
        └── carta_widget.dart
assets/
└── images/
    ├── reverso.png
    ├── intro1.png .. intro3.png
    └── pistola.png, fusil.png, subfusil.png, franco.png, escopeta.png,
        revolver.png, ametralladora.png, lanzacohetes.png, granada.png, cuchillo.png
test/
└── juego_test.dart
```

---

## Cómo ejecutar y probar

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

---

## Autor

- **Eduardo Cruz Muñoz** — 2º DAM · IES Fernando III (Martos)
