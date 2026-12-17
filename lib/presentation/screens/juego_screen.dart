import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:practica_obligatoria/models/carta.dart';
import 'package:practica_obligatoria/models/partida.dart';
import 'package:practica_obligatoria/presentation/widgets/carta_widget.dart';
import 'package:practica_obligatoria/services/firebase_service.dart';

class JuegoScreen extends StatefulWidget {
  const JuegoScreen({super.key});

  @override
  State<JuegoScreen> createState() => _JuegoScreenState();
}

class _JuegoScreenState extends State<JuegoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();

  String? nombreJugador;
  late List<Carta> cartas;
  Carta? primera;
  bool bloqueado = false;
  int intentos = 0;

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  void _iniciarPartida() {
    cartas = [...imagenesCartas, ...imagenesCartas].map(Carta.new).toList()
      ..shuffle();
    primera = null;
    bloqueado = false;
    intentos = 0;
  }

  void _empezar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      nombreJugador = _nombreController.text.trim();
      _iniciarPartida();
    });
  }

  Future<void> _pulsar(int indice) async {
    final carta = cartas[indice];

    // Trampa 1: no dejar destapar una tercera carta mientras se ven dos distintas.
    if (bloqueado) return;

    // Trampa 2: no hacer nada si ya está boca arriba o emparejada.
    if (carta.bocaArriba || carta.emparejada) return;

    setState(() {
      carta.bocaArriba = true;
    });

    if (primera == null) {
      primera = carta;
      return;
    }

    final anterior = primera!;
    setState(() {
      intentos++;
    });

    if (anterior.imagen == carta.imagen) {
      setState(() {
        anterior.emparejada = true;
        carta.emparejada = true;
        primera = null;
      });

      if (cartas.every((c) => c.emparejada)) {
        final partida = Partida(jugador: nombreJugador!, intentos: intentos);
        ranking.add(partida);
        FirebaseService().guardarPartida(partida);
        _mostrarFinPartida();
      }
    } else {
      setState(() {
        bloqueado = true;
      });

      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;

      setState(() {
        anterior.bocaArriba = false;
        carta.bocaArriba = false;
        primera = null;
        bloqueado = false;
      });
    }
  }

  void _mostrarFinPartida() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text('¡Enhorabuena, $nombreJugador!'),
        content: Text(
          'Has encontrado todas las parejas en $intentos intentos.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.pop();
            },
            child: const Text('Menú'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.pushReplacement('/ranking');
            },
            child: const Text('Ver ranking'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              setState(_iniciarPartida);
            },
            child: const Text('Jugar de nuevo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (nombreJugador == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nueva partida')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del jugador',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final texto = value?.trim() ?? '';
                      if (texto.isEmpty) {
                        return 'Introduce tu nombre para jugar';
                      }
                      if (texto.length < 2) {
                        return 'Mínimo 2 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _empezar,
                    child: const Text('Comenzar partida'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final parejas = cartas.where((c) => c.emparejada).length ~/ 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(nombreJugador!),
        actions: [
          IconButton(
            tooltip: 'Reiniciar',
            onPressed: bloqueado ? null : () => setState(_iniciarPartida),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    'Intentos: $intentos',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Parejas: $parejas / 10',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 0.6,
                    child: GridView.builder(
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: cartas.length,
                      itemBuilder: (context, i) => CartaWidget(
                        carta: cartas[i],
                        onTap: () => _pulsar(i),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
