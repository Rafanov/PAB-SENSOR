import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:fl_chart/fl_chart.dart';
import '../widgets/sensor_widgets.dart';

class AccelerometerScreen extends StatefulWidget {
  const AccelerometerScreen({super.key});

  @override
  State<AccelerometerScreen> createState() => _AccelerometerScreenState();
}

class _AccelerometerScreenState extends State<AccelerometerScreen> {
  StreamSubscription<AccelerometerEvent>? _subscription;
  double _x = 0, _y = 0, _z = 0;
  bool _isActive = false;

  // Chart data
  final List<FlSpot> _xData = [];
  final List<FlSpot> _yData = [];
  final List<FlSpot> _zData = [];
  int _tick = 0;
  static const int _maxPoints = 50;

  static const Color _color = Color(0xFF64B5F6); // Light Blue

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _subscription = accelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen((event) {
      setState(() {
        _x = event.x;
        _y = event.y;
        _z = event.z;
        _isActive = true;

        _tick++;
        final t = _tick.toDouble();

        _xData.add(FlSpot(t, _x));
        _yData.add(FlSpot(t, _y));
        _zData.add(FlSpot(t, _z));

        if (_xData.length > _maxPoints) _xData.removeAt(0);
        if (_yData.length > _maxPoints) _yData.removeAt(0);
        if (_zData.length > _maxPoints) _zData.removeAt(0);
      });
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final magnitude = (_x * _x + _y * _y + _z * _z);
    final mag = magnitude > 0 ? magnitude.toDouble() : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SensorHeader(
              title: 'ACCELEROMETER',
              subtitle: 'Linear Acceleration Sensor • m/s²',
              icon: Icons.straighten,
              color: _color,
              isActive: _isActive,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Magnitude indicator
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _color.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              '${mag.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: _color,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const Text(
                              'Magnitude (m/s²)²',
                              style: TextStyle(color: Colors.white38, fontSize: 11),
                            ),
                          ],
                        ),
                        Container(width: 1, height: 40, color: Colors.white12),
                        Column(
                          children: [
                            Text(
                              mag > 110 ? '⚡ SHAKING' : mag > 97 ? '🌀 MOVING' : '✓ STILL',
                              style: TextStyle(
                                color: mag > 110 ? Colors.redAccent : mag > 97 ? Colors.orangeAccent : Colors.greenAccent,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Device State',
                              style: TextStyle(color: Colors.white38, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Axis cards
                  SensorValueCard(axis: 'X', value: _x, unit: 'm/s²', color: Colors.redAccent, maxValue: 20),
                  const SizedBox(height: 8),
                  SensorValueCard(axis: 'Y', value: _y, unit: 'm/s²', color: Colors.greenAccent, maxValue: 20),
                  const SizedBox(height: 8),
                  SensorValueCard(axis: 'Z', value: _z, unit: 'm/s²', color: _color, maxValue: 20),

                  const SizedBox(height: 16),

                  // Chart
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _color.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'REAL-TIME GRAPH',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 160,
                          child: _xData.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Waiting for data...',
                                    style: TextStyle(color: Colors.white30),
                                  ),
                                )
                              : LineChart(
                                  LineChartData(
                                    minY: -20,
                                    maxY: 20,
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (_) => FlLine(
                                        color: Colors.white10,
                                        strokeWidth: 1,
                                      ),
                                    ),
                                    titlesData: const FlTitlesData(show: false),
                                    borderData: FlBorderData(show: false),
                                    lineBarsData: [
                                      _lineBar(_xData, Colors.redAccent),
                                      _lineBar(_yData, Colors.greenAccent),
                                      _lineBar(_zData, _color),
                                    ],
                                    lineTouchData: const LineTouchData(enabled: false),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _legend('X', Colors.redAccent),
                            const SizedBox(width: 16),
                            _legend('Y', Colors.greenAccent),
                            const SizedBox(width: 16),
                            _legend('Z', _color),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartBarData _lineBar(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 1.5,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withOpacity(0.05),
      ),
    );
  }

  Widget _legend(String label, Color color) {
    return Row(
      children: [
        Container(width: 16, height: 2, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color, fontSize: 11)),
      ],
    );
  }
}
