import 'package:go_router/go_router.dart';
import 'package:practica_obligatoria/presentation/screens/home_screen.dart';
import 'package:practica_obligatoria/presentation/screens/juego_screen.dart';
import 'package:practica_obligatoria/presentation/screens/mas_screen.dart';
import 'package:practica_obligatoria/presentation/screens/onboarding_screen.dart';
import 'package:practica_obligatoria/presentation/screens/ranking_screen.dart';
import 'package:practica_obligatoria/presentation/screens/splash_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/juego',
      builder: (context, state) => const JuegoScreen(),
    ),
    GoRoute(
      path: '/ranking',
      builder: (context, state) => const RankingScreen(),
    ),
    GoRoute(
      path: '/mas',
      builder: (context, state) => const MasScreen(),
    ),
  ],
);
