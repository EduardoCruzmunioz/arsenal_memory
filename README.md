# Arsenal Memory

Juego de parejas (4x5 cartas / 10 parejas) desarrollado en **Flutter** como práctica evaluable de la **UD03 · Componentes**, usando estado local con `setState`, navegación con `go_router` y persistencia del ranking en **Firebase Realtime Database** mediante `package:http`.

---

## Cómo funciona la app

1. **Inicio**: al abrir la app aparece la pantalla de carga durante 1 segundo y pasa al tutorial de 3 páginas, donde puedes deslizar para ver las reglas o pulsar **Saltar**.
2. **Menú principal**: desde la pantalla principal puedes ir a **Jugar**, consultar el **Ranking**, repetir el **Tutorial** o ver la pantalla **Más**.
3. **Nombre y tablero**: al pulsar **Jugar**, la app pide tu nombre (validando que tenga al menos 2 caracteres) y genera un tablero de 20 cartas boca abajo y barajadas al azar.
4. **Turnos**: destapas dos cartas en cada intento:
   - Si **coinciden**, quedan boca arriba con borde verde.
   - Si **no coinciden**, permanecen visibles 800 ms (con el tablero bloqueado para evitar destapar una tercera carta) y vuelven a darse la vuelta.
5. **Fin de partida y ranking**: al encontrar las 10 parejas aparece el diálogo con los intentos totales, se guarda la partida en Firebase y puedes volver a jugar o consultar el **Ranking**, ordenado de menos a más intentos.

```mermaid
flowchart TD
  Inicio["Abrir app (1s)"] --> Tutorial["Tutorial (3 pasos o Saltar)"]
  Tutorial --> Menu["Menú principal"]
  Menu -->|Jugar| Nombre["Introducir nombre válido"]
  Nombre --> Tablero["Tablero 4x5 barajado (20 cartas)"]
  Tablero --> Turno["Destapar 2 cartas (+1 intento)"]
  Turno -->|Pareja| Quedan["Quedan boca arriba"]
  Turno -->|Distintas| Espera["Se ven 800 ms y se ocultan"]
  Espera --> Tablero
  Quedan -->|Faltan parejas| Tablero
  Quedan -->|10 parejas| Fin["Diálogo de victoria + Guardar en Firebase"]
  Fin --> Ranking["Ver Ranking (menos a más intentos)"]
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
