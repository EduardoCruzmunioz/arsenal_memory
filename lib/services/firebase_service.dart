import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:practica_obligatoria/models/partida.dart';

class FirebaseService {
  // Cambia esta URL si creas un proyecto nuevo en Firebase Realtime Database.
  static const String _url =
      'https://practicat3-5f419-default-rtdb.europe-west1.firebasedatabase.app/partidas';

  final http.Client _client;

  FirebaseService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Partida>> getPartidas() async {
    try {
      final response = await _client.get(Uri.parse('$_url.json'));
      if (response.statusCode != 200) {
        return _rankingLocalOrdenado();
      }
      if (response.body.isEmpty || response.body == 'null') {
        return [];
      }

      final Map<String, dynamic> datos = jsonDecode(response.body);
      final List<Partida> partidas = [];
      datos.forEach((clave, valor) {
        if (valor is Map<String, dynamic>) {
          partidas.add(Partida.fromJson(valor, id: clave));
        }
      });
      partidas.sort((a, b) => a.intentos.compareTo(b.intentos));
      return partidas;
    } catch (_) {
      return _rankingLocalOrdenado();
    }
  }

  Future<bool> guardarPartida(Partida partida) async {
    try {
      final response = await _client.post(
        Uri.parse('$_url.json'),
        body: jsonEncode(partida.toJson()),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  List<Partida> _rankingLocalOrdenado() {
    return [...ranking]..sort((a, b) => a.intentos.compareTo(b.intentos));
  }
}
