import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const QiblaApp());
}

class QiblaApp extends StatelessWidget {
  const QiblaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Qibla App',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F4C81),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

/* ------------------------------------------------------------------
   HOME PAGE (Dengan Bottom Navigation)
-------------------------------------------------------------------*/
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  final pages = const [
    CompassPage(),
    InfoListPage(),
    AboutPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Qibla App')),
      body: pages[_index],

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore),
            label: 'Kompas',
          ),
          NavigationDestination(
            icon: Icon(Icons.list),
            label: 'Info',
          ),
          NavigationDestination(
            icon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------
   COMPASS PAGE
-------------------------------------------------------------------*/
class CompassPage extends StatelessWidget {
  const CompassPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Arah Kiblat',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 260,
            height: 260,
            child: CustomPaint(
              painter: _CompassDialPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassDialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;

    final paintCircle = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF0F4C81);

    canvas.drawCircle(center, radius, paintCircle);

    final tickPaint = Paint()..strokeWidth = 2;

    for (int i = 0; i < 360; i += 10) {
      final angle = i * math.pi / 180;
      final inner = Offset(
        center.dx + (radius - 10) * math.cos(angle),
        center.dy + (radius - 10) * math.sin(angle),
      );
      final outer = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      canvas.drawLine(
        inner,
        outer,
        tickPaint..color = const Color(0xFF0F4C81)
            .withOpacity(i % 90 == 0 ? 1.0 : 0.5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/* ------------------------------------------------------------------
   INFO LIST PAGE
-------------------------------------------------------------------*/
class InfoListPage extends StatelessWidget {
  const InfoListPage({super.key});

  final List<Map<String, String>> sample = const [
    {'title': 'Doa sebelum sholat', 'subtitle': 'Teks dan lafaz singkat'},
    {'title': 'Panduan kalibrasi kompas', 'subtitle': 'Gerakkan perangkat membentuk angka 8'},
    {'title': "Info tentang Ka'bah", 'subtitle': 'Koordinat dan sejarah singkat'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: sample.length,
      itemBuilder: (context, index) {
        final it = sample[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.article, color: Color(0xFF0F4C81)),
            title: Text(it['title'] ?? ''),
            subtitle: Text(it['subtitle'] ?? ''),
          ),
        );
      },
    );
  }
}

/* ------------------------------------------------------------------
   ABOUT PAGE
-------------------------------------------------------------------*/
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Tentang Aplikasi',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text(
            'Aplikasi Qibla ini dibuat untuk membantu menentukan arah kiblat dengan tampilan kompas modern.\n\n'
            'Nama: Rival Maulana\n'
            'NIM: 2301234\n'
            'UTS Flutter - Android',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
