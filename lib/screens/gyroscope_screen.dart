import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:fl_chart/fl_chart.dart';
import '../widgets/sensor_widgets.dart';

class GyroscopeScreen extends StatefulWidget {
  const GyroscopeScreen({super.key});

  @override
  State<GyroscopeScreen> createState() => _GyroscopeScreenState();
}

class _GyroscopeScreenState extends State<GyroscopeScreen>
    with SingleTickerProviderStateMixin {
  StreamSubscription<GyroscopeEvent>? _subscription;
  double _x = 0, _y = 0, _z = 0;
  bool _isActive = false;

  final List<FlSpot> _xData = [];
  final List<FlSpot> _yData = [];
  final List<FlSpot> _zData = [];
  int _tick = 0;
  static const int _maxPoints = 50;

  // Rotation angle for visual indicator
  double _rotationAngle = 0;

  static const Color _color = Color(0xFF69F0AE); // Green Accent

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _subscription = gyroscopeEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen((event) {
      setState(() {
        _x = event.x;
        _y = event.y;
        _z = event.z;
        _isActive = true;
        _rotationAngle += _z * 0.05;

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

  String _getRotationState() {
    final total = _x.abs() + _y.abs() + _z.abs();
    if (total < 0.1) return '◉ STATIONARY';
    if (total < 1.0) return '↻ SLOW ROTATION';
    if (total < 3.0) return '⟳ ROTATING';
    return '⚡ FAST SPIN';
  }

  Color _getStateColor() {
    final total = _x.abs() + _y.abs() + _z.abs();
    if (total < 0.1) return Colors.greenAccent;
    if (total < 1.0) return Colors.lightBlueAccent;
    if (total < 3.0) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SensorHeader(
              title: 'GYROSCOPE',
              subtitle: 'Angular Velocity Sensor • rad/s',
              icon: Icons.rotate_right,
              color: _color,
              isActive: _isActive,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Visual rotation indicator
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
                        // Rotation wheel
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: _color.withOpacity(0.3), width: 2),
                                ),
                              ),
                              Transform.rotate(
                                angle: _rotationAngle,
                                child: CustomPaint(
                                  size: const Size(80, 80),
                                  painter: _RotationPainter(color: _color),
                                ),
                              ),
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _color,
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
                              _getRotationState(),
                              style: TextStyle(
                                color: _getStateColor(),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ω = ${(_x.abs() + _y.abs() + _z.abs()).toStringAsFixed(3)}',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              'Z: ${(_z * 180 / pi).toStringAsFixed(1)}°/s',
                              style: TextStyle(
                                color: _color.withOpacity(0.8),
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  SensorValueCard(axis: 'X', value: _x, unit: 'rad/s', color: Colors.redAccent, maxValue: 10),
                  const SizedBox(height: 8),
                  SensorValueCard(axis: 'Y', value: _y, unit: 'rad/s', color: _color, maxValue: 10),
                  const SizedBox(height: 8),
                  SensorValueCard(axis: 'Z', value: _z, unit: 'rad/s', color: Colors.purpleAccent, maxValue: 10),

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
                          'ANGULAR VELOCITY GRAPH',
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
                                    minY: -10,
                                    maxY: 10,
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
                                      _lineBar(_zData, Colors.purpleAccent),
                                    ],
                                    lineTouchData: const LineTouchData(enabled: false),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _legend('X (Roll)', Colors.redAccent),
                            const SizedBox(width: 16),
                            _legend('Y (Pitch)', _color),
                            const SizedBox(width: 16),
                            _legend('Z (Yaw)', Colors.purpleAccent),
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

class _RotationPainter extends CustomPainter {
  final Color color;

  _RotationPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      pi * 1.5,
      false,
      paint,
    );

    // Arrow head
    final arrowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final arrowPath = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx - 6, center.dy - radius + 10)
      ..lineTo(center.dx + 6, center.dy - radius + 10)
      ..close();

    canvas.drawPath(arrowPath, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
