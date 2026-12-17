import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _paginaActual = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            PageView(
              controller: _controller,
              onPageChanged: (i) {
                setState(() {
                  _paginaActual = i;
                });
              },
              children: const [
                _PaginaIntro(
                  imagen: 'assets/images/intro1.png',
                  titulo: 'Destapa dos cartas',
                  texto: 'Pulsa las cartas de dos en dos para ver qué hay debajo.',
                ),
                _PaginaIntro(
                  imagen: 'assets/images/intro2.png',
                  titulo: 'Encuentra las parejas',
                  texto: 'Si coinciden quedan boca arriba; si no, se vuelven a ocultar.',
                ),
                _PaginaIntro(
                  imagen: 'assets/images/intro3.png',
                  titulo: 'Con los menos intentos',
                  texto: 'Completa las 10 parejas para guardar tu marca en el ranking.',
                ),
              ],
            ),
            Positioned(
              top: 12,
              right: 16,
              child: TextButton(
                onPressed: () => context.go('/home'),
                child: const Text('Saltar'),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${_paginaActual + 1} / 3'),
                  FilledButton(
                    onPressed: () {
                      if (_paginaActual < 2) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      } else {
                        context.go('/home');
                      }
                    },
                    child: Text(_paginaActual == 2 ? 'Empezar' : 'Siguiente'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaginaIntro extends StatelessWidget {
  final String imagen;
  final String titulo;
  final String texto;

  const _PaginaIntro({
    required this.imagen,
    required this.titulo,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 56, 24, 80),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  imagen,
                  width: 220,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
