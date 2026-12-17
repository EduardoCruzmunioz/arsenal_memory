import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:practica_obligatoria/config/theme/app_theme.dart';
import 'package:practica_obligatoria/main.dart';
import 'package:practica_obligatoria/models/carta.dart';
import 'package:practica_obligatoria/models/partida.dart';
import 'package:practica_obligatoria/presentation/screens/home_screen.dart';
import 'package:practica_obligatoria/presentation/screens/juego_screen.dart';
import 'package:practica_obligatoria/presentation/screens/onboarding_screen.dart';
import 'package:practica_obligatoria/presentation/screens/ranking_screen.dart';
import 'package:practica_obligatoria/presentation/screens/splash_screen.dart';
import 'package:practica_obligatoria/presentation/widgets/carta_widget.dart';
import 'package:practica_obligatoria/services/firebase_service.dart';

Widget _envolverApp(Widget child) {
  return MaterialApp(
    theme: AppTheme().getTheme(),
    home: child,
  );
}

Future<void> _iniciarJuegoConNombre(WidgetTester tester, String nombre) async {
  await tester.pumpWidget(_envolverApp(const JuegoScreen()));
  await tester.enterText(find.byType(TextFormField), nombre);
  await tester.tap(find.text('Comenzar partida'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    ranking.clear();
  });

  testWidgets('Splash navega a Onboarding, Saltar va a Home y Tutorial vuelve',
      (tester) async {
    await tester.pumpWidget(const MainApp());
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.text('Tutorial'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('Valida el nombre del jugador antes de mostrar el tablero',
      (tester) async {
    await tester.pumpWidget(_envolverApp(const JuegoScreen()));

    await tester.tap(find.text('Comenzar partida'));
    await tester.pump();
    expect(find.text('Introduce tu nombre para jugar'), findsOneWidget);
    expect(find.byType(CartaWidget), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'A');
    await tester.tap(find.text('Comenzar partida'));
    await tester.pump();
    expect(find.text('Mínimo 2 caracteres'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Eduardo');
    await tester.tap(find.text('Comenzar partida'));
    await tester.pumpAndSettle();

    final cartasWidgets =
        tester.widgetList<CartaWidget>(find.byType(CartaWidget)).toList();
    expect(cartasWidgets.length, 20);
    expect(
      cartasWidgets.every((w) => !w.carta.bocaArriba && !w.carta.emparejada),
      isTrue,
    );
    expect(find.text('Intentos: 0'), findsOneWidget);
  });

  test('Barajar genera 20 cartas (10 parejas) y cambia el orden', () {
    final sinBarajar = [...imagenesCartas, ...imagenesCartas];
    final mazo1 = [...imagenesCartas, ...imagenesCartas]
        .map(Carta.new)
        .toList()
      ..shuffle();
    final mazo2 = [...imagenesCartas, ...imagenesCartas]
        .map(Carta.new)
        .toList()
      ..shuffle();

    expect(mazo1.length, 20);
    for (final img in imagenesCartas) {
      expect(mazo1.where((c) => c.imagen == img).length, 2);
    }

    final orden1 = mazo1.map((c) => c.imagen).toList();
    final orden2 = mazo2.map((c) => c.imagen).toList();
    expect(orden1, isNot(equals(sinBarajar)));
    expect(orden1, isNot(equals(orden2)));
  });

  testWidgets('Pulsar dos veces la misma carta no empareja ni suma intento',
      (tester) async {
    await _iniciarJuegoConNombre(tester, 'Eduardo');

    final primeraFinder = find.byType(CartaWidget).first;
    await tester.tap(primeraFinder);
    await tester.pump();

    var carta = tester.widget<CartaWidget>(primeraFinder).carta;
    expect(carta.bocaArriba, isTrue);
    expect(carta.emparejada, isFalse);

    await tester.tap(primeraFinder);
    await tester.pump();

    carta = tester.widget<CartaWidget>(primeraFinder).carta;
    expect(carta.bocaArriba, isTrue);
    expect(carta.emparejada, isFalse);
    expect(find.text('Intentos: 0'), findsOneWidget);
  });

  testWidgets('Bloquea una tercera carta mientras se ven dos que no son pareja',
      (tester) async {
    await _iniciarJuegoConNombre(tester, 'Eduardo');

    final widgets =
        tester.widgetList<CartaWidget>(find.byType(CartaWidget)).toList();

    const idx1 = 0;
    final idx2 =
        widgets.indexWhere((w) => w.carta.imagen != widgets[idx1].carta.imagen);
    final idx3 = [for (var i = 0; i < widgets.length; i++) i]
        .firstWhere((i) => i != idx1 && i != idx2);

    await tester.tap(find.byType(CartaWidget).at(idx1));
    await tester.pump();
    await tester.tap(find.byType(CartaWidget).at(idx2));
    await tester.pump();

    expect(find.text('Intentos: 1'), findsOneWidget);

    await tester.tap(find.byType(CartaWidget).at(idx3));
    await tester.pump();

    expect(
      tester.widget<CartaWidget>(find.byType(CartaWidget).at(idx3)).carta.bocaArriba,
      isFalse,
    );

    await tester.pump(const Duration(milliseconds: 850));

    expect(
      tester.widget<CartaWidget>(find.byType(CartaWidget).at(idx1)).carta.bocaArriba,
      isFalse,
    );
    expect(
      tester.widget<CartaWidget>(find.byType(CartaWidget).at(idx2)).carta.bocaArriba,
      isFalse,
    );

    await tester.tap(find.byType(CartaWidget).at(idx3));
    await tester.pump();
    expect(
      tester.widget<CartaWidget>(find.byType(CartaWidget).at(idx3)).carta.bocaArriba,
      isTrue,
    );
  });

  testWidgets(
      'Completar todas las parejas muestra diálogo, guarda ranking y permite rejugar',
      (tester) async {
    await _iniciarJuegoConNombre(tester, 'Eduardo');

    final widgets =
        tester.widgetList<CartaWidget>(find.byType(CartaWidget)).toList();

    final porImagen = <String, List<int>>{};
    for (var i = 0; i < widgets.length; i++) {
      porImagen.putIfAbsent(widgets[i].carta.imagen, () => []).add(i);
    }

    for (final pareja in porImagen.values) {
      await tester.tap(find.byType(CartaWidget).at(pareja[0]));
      await tester.pump();
      await tester.tap(find.byType(CartaWidget).at(pareja[1]));
      await tester.pump();
    }

    await tester.pumpAndSettle();

    expect(find.text('¡Enhorabuena, Eduardo!'), findsOneWidget);
    expect(
      find.text('Has encontrado todas las parejas en 10 intentos.'),
      findsOneWidget,
    );
    expect(ranking.length, 1);
    expect(ranking.first.jugador, 'Eduardo');
    expect(ranking.first.intentos, 10);

    await tester.tap(find.text('Jugar de nuevo'));
    await tester.pumpAndSettle();

    final nuevas =
        tester.widgetList<CartaWidget>(find.byType(CartaWidget)).toList();
    expect(nuevas.length, 20);
    expect(
      nuevas.every((w) => !w.carta.bocaArriba && !w.carta.emparejada),
      isTrue,
    );
    expect(find.text('Intentos: 0'), findsOneWidget);
  });

  testWidgets('Salir sin terminar la partida no la guarda en el ranking',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme().getTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const JuegoScreen()),
                );
              },
              child: const Text('Ir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ir'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Eduardo');
    await tester.tap(find.text('Comenzar partida'));
    await tester.pumpAndSettle();

    final widgets =
        tester.widgetList<CartaWidget>(find.byType(CartaWidget)).toList();
    final primeraImg = widgets.first.carta.imagen;
    final parejaIdx =
        widgets.indexWhere((w) => w.carta.imagen == primeraImg, 1);

    await tester.tap(find.byType(CartaWidget).at(0));
    await tester.pump();
    await tester.tap(find.byType(CartaWidget).at(parejaIdx));
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(ranking, isEmpty);
  });

  testWidgets('RankingScreen ordena las partidas de menos a más intentos',
      (tester) async {
    ranking.addAll([
      Partida(jugador: 'Carlos', intentos: 18),
      Partida(jugador: 'Ana', intentos: 11),
      Partida(jugador: 'Luis', intentos: 15),
    ]);

    await tester.pumpWidget(_envolverApp(const RankingScreen()));
    await tester.pumpAndSettle();

    final yAna = tester.getTopLeft(find.text('Ana')).dy;
    final yLuis = tester.getTopLeft(find.text('Luis')).dy;
    final yCarlos = tester.getTopLeft(find.text('Carlos')).dy;

    expect(yAna, lessThan(yLuis));
    expect(yLuis, lessThan(yCarlos));
    expect(find.text('11 intentos'), findsOneWidget);
    expect(find.text('15 intentos'), findsOneWidget);
    expect(find.text('18 intentos'), findsOneWidget);
  });

  test('FirebaseService.guardarPartida envía POST a /partidas.json', () async {
    String? metodo;
    String? ruta;
    Map<String, dynamic>? cuerpo;

    final mockClient = MockClient((request) async {
      metodo = request.method;
      ruta = request.url.path;
      cuerpo = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('{"name":"-NuevaClave"}', 200);
    });

    final service = FirebaseService(client: mockClient);
    final ok = await service.guardarPartida(
      Partida(jugador: 'Eduardo', intentos: 12),
    );

    expect(ok, isTrue);
    expect(metodo, 'POST');
    expect(ruta, '/partidas.json');
    expect(cuerpo, {'jugador': 'Eduardo', 'intentos': 12});
  });

  test('FirebaseService.getPartidas parsea JSON y ordena por intentos',
      () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          '-abc': {'jugador': 'Carlos', 'intentos': 18},
          '-def': {'jugador': 'Ana', 'intentos': 11},
        }),
        200,
      );
    });

    final service = FirebaseService(client: mockClient);
    final lista = await service.getPartidas();

    expect(lista.length, 2);
    expect(lista[0].id, '-def');
    expect(lista[0].jugador, 'Ana');
    expect(lista[0].intentos, 11);
    expect(lista[1].id, '-abc');
    expect(lista[1].jugador, 'Carlos');
    expect(lista[1].intentos, 18);
  });
}
