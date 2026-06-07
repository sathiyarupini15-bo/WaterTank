import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart'; // fl_chart package

class SensorPage extends StatelessWidget {
  const SensorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseDatabase.instance.ref('SensorData');

    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Analytics'), centerTitle: true),
      body: StreamBuilder(
        stream: ref.onValue,
        builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
          // 1. Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Error or Empty state
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("No data found"));
          }

          // 3. Convert Firebase Map to a List
          Map<dynamic, dynamic> map = snapshot.data!.snapshot.value as Map;
          List<dynamic> sensorList = [];

          map.forEach((key, value) {
            sensorList.add(value);
          });

          // Optional: Reverse list to show newest first
          sensorList = sensorList.reversed.toList();

          // 4. Graph
          List<FlSpot> waterLevelSpots = [];
          List<FlSpot> phSpots = [];
          List<FlSpot> flow1Spots = [];
          List<FlSpot> flow2Spots = [];

          for (int i = 0; i < sensorList.length; i++) {
            final sensor = sensorList[i];

            double waterLevel =
                double.tryParse(sensor['water_level'].toString()) ?? 0.0;
            double ph = double.tryParse(sensor['ph'].toString()) ?? 0.0;
            double flow1 =
                double.tryParse(sensor['flow_sensor1'].toString()) ?? 0.0;
            double flow2 =
                double.tryParse(sensor['flow_sensor2'].toString()) ?? 0.0;

            // X-axis reverse
            double xIndex = (sensorList.length - 1 - i).toDouble();

            waterLevelSpots.add(FlSpot(xIndex, waterLevel));
            phSpots.add(FlSpot(xIndex, ph));
            flow1Spots.add(FlSpot(xIndex, flow1));
            flow2Spots.add(FlSpot(xIndex, flow2));
          }

          // X-axis points order
          waterLevelSpots.sort((a, b) => a.x.compareTo(b.x));
          phSpots.sort((a, b) => a.x.compareTo(b.x));
          flow1Spots.sort((a, b) => a.x.compareTo(b.x));
          flow2Spots.sort((a, b) => a.x.compareTo(b.x));

          // 5. Return UI with Graphs
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildGraphCard("Water Level (cm)", waterLevelSpots, Colors.blue),
              _buildGraphCard("pH Value", phSpots, Colors.purple),
              _buildGraphCard("Flow In (L/min)", flow1Spots, Colors.teal),
              _buildGraphCard("Flow Out (L/min)", flow2Spots, Colors.orange),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGraphCard(String title, List<FlSpot> spots, Color lineColor) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Graph Title
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: lineColor,
              ),
            ),
            const SizedBox(height: 20),
            // Line Chart
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.grey.withOpacity(0.5),
                        width: 1,
                      ),
                      left: BorderSide(
                        color: Colors.grey.withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: lineColor,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: lineColor.withOpacity(0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
