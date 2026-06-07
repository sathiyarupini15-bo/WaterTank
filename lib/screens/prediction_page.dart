import 'package:flutter/material.dart';

class PredictionPage extends StatelessWidget {
  const PredictionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Predicted Water Level Tomorrow: 68%",
        style: TextStyle(fontSize: 20),
      ),
    );
  }
}
