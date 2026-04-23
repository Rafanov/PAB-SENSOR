import 'package:flutter/material.dart';
import 'screens/accelerometer_screen.dart';
import 'screens/gyroscope_screen.dart';
import 'screens/magnetometer_screen.dart';

void main() {
  runApp(const SensorApp());
}

class SensorApp extends StatelessWidget {
  const SensorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sensor Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0A0E1A),
        fontFamily: 'monospace',
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    AccelerometerScreen(),
    GyroscopeScreen(),
    MagnetometerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D1224),
          border: Border(
            top: BorderSide(
              color: Colors.blueAccent.withOpacity(0.3),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0xFF1A237E).withOpacity(0.8),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.straighten_outlined, color: Colors.white54),
              selectedIcon: Icon(Icons.straighten, color: Colors.lightBlueAccent),
              label: 'Accel',
            ),
            NavigationDestination(
              icon: Icon(Icons.rotate_right_outlined, color: Colors.white54),
              selectedIcon: Icon(Icons.rotate_right, color: Colors.greenAccent),
              label: 'Gyro',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined, color: Colors.white54),
              selectedIcon: Icon(Icons.explore, color: Colors.amberAccent),
              label: 'Magneto',
            ),
          ],
        ),
      ),
    );
  }
}
