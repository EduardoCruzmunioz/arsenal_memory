import 'package:flutter/material.dart';
import 'package:practica_obligatoria/models/carta.dart';

class CartaWidget extends StatelessWidget {
  final Carta carta;
  final VoidCallback onTap;

  const CartaWidget({
    super.key,
    required this.carta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool visible = carta.bocaArriba || carta.emparejada;

    final Color colorBorde;
    final double anchoBorde;
    if (carta.emparejada) {
      colorBorde = Colors.green;
      anchoBorde = 2.5;
    } else if (carta.bocaArriba) {
      colorBorde = Colors.indigo;
      anchoBorde = 2.0;
    } else {
      colorBorde = Colors.grey.shade400;
      anchoBorde = 1.0;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colorBorde, width: anchoBorde),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            visible ? carta.imagen : imagenReverso,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
