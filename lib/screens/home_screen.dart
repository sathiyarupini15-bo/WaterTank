import 'package:flutter/material.dart';

import 'sensor_page.dart';
import 'ai_chat_page.dart';
import 'prediction_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,

      child: Scaffold(
        appBar: AppBar(
          title: const Text('Water Tank'),

          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.water_drop), text: "Sensors"),

              Tab(icon: Icon(Icons.chat), text: "AI Chat"),

              Tab(icon: Icon(Icons.analytics), text: "Prediction"),
            ],
          ),
        ),

        body: const TabBarView(
          children: [SensorPage(), AIChatPage(), PredictionPage()],
        ),
      ),
    );
  }
}
