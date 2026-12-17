import 'package:flutter/material.dart';
import 'package:practica_obligatoria/models/partida.dart';
import 'package:practica_obligatoria/services/firebase_service.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  bool cargando = true;
  List<Partida> partidas = [];

  @override
  void initState() {
    super.initState();
    _cargarRanking();
  }

  Future<void> _cargarRanking() async {
    setState(() {
      cargando = true;
    });

    final datos = await FirebaseService().getPartidas();
    if (!mounted) return;

    setState(() {
      partidas = datos;
      cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ranking'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _cargarRanking,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : partidas.isEmpty
              ? const Center(
                  child: Text('Todavía no hay partidas guardadas'),
                )
              : ListView.builder(
                  itemCount: partidas.length,
                  itemBuilder: (context, i) {
                    final p = partidas[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(p.jugador),
                      trailing: Text('${p.intentos} intentos'),
                    );
                  },
                ),
    );
  }
}
