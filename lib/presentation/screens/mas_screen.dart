import 'package:flutter/material.dart';

class MasScreen extends StatelessWidget {
  const MasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Más')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundImage: AssetImage('assets/images/pistola.png'),
              ),
              SizedBox(height: 16),
              Text(
                'Arsenal Memory',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Hecho por Eduardo Cruz Muñoz'),
              SizedBox(height: 4),
              Text('2º DAM · IES Fernando III (Martos)'),
              SizedBox(height: 4),
              Text('Práctica evaluable UD03 · Flutter'),
            ],
          ),
        ),
      ),
    );
  }
}
