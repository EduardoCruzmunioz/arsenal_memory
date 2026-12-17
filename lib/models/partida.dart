class Partida {
  String? id;
  final String jugador;
  final int intentos;

  Partida({
    this.id,
    required this.jugador,
    required this.intentos,
  });

  factory Partida.fromJson(Map<String, dynamic> json, {String? id}) {
    return Partida(
      id: id,
      jugador: json['jugador'] ?? '',
      intentos: json['intentos'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'jugador': jugador,
    'intentos': intentos,
  };
}

final List<Partida> ranking = [];
