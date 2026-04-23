import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:fl_chart/fl_chart.dart';
import '../widgets/sensor_widgets.dart';

class MagnetometerScreen extends StatefulWidget {
  const MagnetometerScreen({super.key});

  @override
  State<MagnetometerScreen> createState() => _MagnetometerScreenState();
}

class _MagnetometerScreenState extends State<MagnetometerScreen> {
  StreamSubscription<MagnetometerEvent>? _subscription;
  double _x = 0, _y = 0, _z = 0;
  bool _isActive = false;

  final List<FlSpot> _xData = [];
  final List<FlSpot> _yData = [];
  final List<FlSpot> _zData = [];
  int _tick = 0;
  static const int _maxPoints = 50;

  static const Color _color = Color(0xFFFFD54F); // Amber

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _subscription = magnetometerEventStream(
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

  // Compass heading from X & Y
  double get _heading {
    double angle = atan2(_y, _x) * (180 / pi);
    if (angle < 0) angle += 360;
    return angle;
  }

  String _getCardinalDirection(double angle) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW', 'N'];
    final index = ((angle + 22.5) / 45).floor() % 8;
    return directions[index];
  }

  double get _fieldStrength {
    return sqrt(_x * _x + _y * _y + _z * _z);
  }

  @override
  Widget build(BuildContext context) {
    final heading = _heading;
    final cardinal = _getCardinalDirection(heading);
    final strength = _fieldStrength;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SensorHeader(
              title: 'MAGNETOMETER',
              subtitle: 'Magnetic Field Sensor • µT',
              icon: Icons.explore,
              color: _color,
              isActive: _isActive,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Compass visual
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
                        // Compass needle
                        SizedBox(
                          width: 110,
                          height: 110,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Compass rose
                              CustomPaint(
                                size: const Size(110, 110),
                                painter: _CompassRosePainter(color: _color),
                              ),
                              // Needle
                              Transform.rotate(
                                angle: heading * pi / 180,
                                child: CustomPaint(
                                  size: const Size(20, 90),
                                  painter: _NeedlePainter(),
                                ),
                              ),
                              // Center dot
                              Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cardinal,
                              style: TextStyle(
                                color: _color,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${heading.toStringAsFixed(1)}°',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 16,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '|B| = ${strength.toStringAsFixed(1)} µT',
                              style: TextStyle(
                                color: _color.withOpacity(0.7),
                                fontSize: 12,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const SizedBox(height: 4),
                            _fieldStrengthBadge(strength),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  SensorValueCard(axis: 'X', value: _x, unit: 'µT', color: Colors.redAccent, maxValue: 100),
                  const SizedBox(height: 8),
                  SensorValueCard(axis: 'Y', value: _y, unit: 'µT', color: _color, maxValue: 100),
                  const SizedBox(height: 8),
                  SensorValueCard(axis: 'Z', value: _z, unit: 'µT', color: Colors.cyanAccent, maxValue: 100),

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
                          'MAGNETIC FIELD GRAPH',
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
                                    minY: -100,
                                    maxY: 100,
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
                                      _lineBar(_yData, _color),
                                      _lineBar(_zData, Colors.cyanAccent),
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
                            _legend('Y', _color),
                            const SizedBox(width: 16),
                            _legend('Z', Colors.cyanAccent),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldStrengthBadge(double strength) {
    String label;
    Color color;
    if (strength < 25) {
      label = '⚠ LOW FIELD';
      color = Colors.orangeAccent;
    } else if (strength < 65) {
      label = '✓ NORMAL';
      color = Colors.greenAccent;
    } else {
      label = '⚡ HIGH FIELD';
      color = Colors.redAccent;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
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

class _CompassRosePainter extends CustomPainter {
  final Color color;

  _CompassRosePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    final circlePaint = Paint()
      ..color = color.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = color.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, circlePaint);
    canvas.drawCircle(center, radius, borderPaint);

    // Cardinal direction marks
    final tickPaint = Paint()
      ..color = color.withOpacity(0.6)
      ..strokeWidth = 1.5;

    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4 - pi / 2;
      final innerR = i % 2 == 0 ? radius - 10 : radius - 6;
      canvas.drawLine(
        Offset(center.dx + cos(angle) * innerR, center.dy + sin(angle) * innerR),
        Offset(center.dx + cos(angle) * radius, center.dy + sin(angle) * radius),
        tickPaint,
      );
    }

    // N label
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'N',
        style: TextStyle(
          color: Colors.redAccent,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - radius + 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NeedlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // North (red)
    final northPaint = Paint()..color = Colors.redAccent;
    final northPath = Path()
      ..moveTo(center.dx, center.dy - size.height / 2 + 8)
      ..lineTo(center.dx - 4, center.dy)
      ..lineTo(center.dx + 4, center.dy)
      ..close();
    canvas.drawPath(northPath, northPaint);

    // South (white)
    final southPaint = Paint()..color = Colors.white54;
    final southPath = Path()
      ..moveTo(center.dx, center.dy + size.height / 2 - 8)
      ..lineTo(center.dx - 4, center.dy)
      ..lineTo(center.dx + 4, center.dy)
      ..close();
    canvas.drawPath(southPath, southPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
