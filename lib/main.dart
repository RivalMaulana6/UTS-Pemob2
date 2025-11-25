import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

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
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontFamily: 'NotoSans'),
        ),
      ),
      home: const HomePage(),
    );
  }
}

/* ------------------------------------------------------------------
   HOME PAGE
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
    DoaPage(),
    InfoKaabahPage(),
    AboutPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Qibla App'),
        centerTitle: true,
        elevation: 2,
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.explore), label: 'Kompas'),
          const NavigationDestination(icon: Icon(Icons.menu_book), label: 'Doa'),
          NavigationDestination(
            icon: SizedBox(
              width: 28,
              height: 28,
              child: Image.asset(
                'assets/images/kaabah.png',
                errorBuilder: (c, e, s) => const Icon(Icons.location_on),
              ),
            ),
            label: "Ka'bah",
          ),
          const NavigationDestination(icon: Icon(Icons.info), label: 'About'),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                await _requestPermissions();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kalibrasi: putar perangkat membentuk angka 8')),
                  );
                }
              },
              icon: const Icon(Icons.my_location),
              label: const Text('Kalibrasi'),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Future<void> _requestPermissions() async {
    await Permission.location.request();
    await Permission.locationWhenInUse.request();
  }
}

/* ------------------------------------------------------------------
   COMPASS PAGE
-------------------------------------------------------------------*/
class CompassPage extends StatefulWidget {
  const CompassPage({super.key});

  @override
  State<CompassPage> createState() => _CompassPageState();
}

class _CompassPageState extends State<CompassPage> {
  double _direction = 0;
  StreamSubscription<CompassEvent>? _sub;
  Position? _position;
  double? _distanceToKaabah;

  static const double kaabaLat = 21.4225;
  static const double kaabaLng = 39.8262;

  @override
  void initState() {
    super.initState();
    _initCompass();
    _getLocation();
  }

  Future<void> _initCompass() async {
    await Permission.locationWhenInUse.request();

    _sub = FlutterCompass.events?.listen((event) {
      if (mounted && event.heading != null) {
        setState(() => _direction = event.heading!);
      }
    });
  }

  Future<void> _getLocation() async {
    LocationPermission p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();

    if (p == LocationPermission.whileInUse || p == LocationPermission.always) {
      _position = await Geolocator.getCurrentPosition();
      _computeDistance();
    }
  }

  void _computeDistance() {
    if (_position == null) return;
    final d = Geolocator.distanceBetween(
      _position!.latitude,
      _position!.longitude,
      kaabaLat,
      kaabaLng,
    );
    setState(() => _distanceToKaabah = d / 1000);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F4C81), Color(0xFF4EA5D9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 520, minHeight: 480),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Arah Kiblat',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        width: 300,
                        height: 300,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(size: const Size(260, 260), painter: _CompassDialPainter(angle: 0)),
                            
                            Transform.rotate(
                              angle: (_direction * (math.pi / 180) * -1),
                              child: SizedBox(
                                width: 220,
                                height: 220,
                                child: CustomPaint(painter: _CompassNeedlePainter()),
                              ),
                            ),

                            Positioned(
                              bottom: 16,
                              child: Text(
                                _distanceToKaabah != null
                                    ? '${_distanceToKaabah!.toStringAsFixed(1)} km ke Ka\'bah'
                                    : 'Menghitung jarak...',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await _getLocation();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Lokasi diupdate')),
                            );
                          }
                        },
                        icon: const Icon(Icons.my_location),
                        label: const Text('Update Lokasi & Hitung Jarak'),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F4C81)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/* ------------------------ Dial painter ------------------------ */
class _CompassDialPainter extends CustomPainter {
  final double angle;
  _CompassDialPainter({this.angle = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;

    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withOpacity(0.9);

    canvas.drawCircle(center, radius, outer);

    final tick = Paint()..strokeWidth = 2..color = Colors.white70;

    for (int i = 0; i < 360; i += 10) {
      final angle = i * math.pi / 180;
      final inner = Offset(center.dx + (radius - 12) * math.cos(angle), center.dy + (radius - 12) * math.sin(angle));
      final outerPoint = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
      canvas.drawLine(inner, outerPoint, tick);

      if (i % 90 == 0) {
        final dir = (i == 0) ? 'E' : (i == 90) ? 'S' : (i == 180) ? 'W' : 'N';
        final tp = Offset(center.dx + (radius - 28) * math.cos(angle), center.dy + (radius - 28) * math.sin(angle));
        final tpPainter = TextPainter(text: TextSpan(text: dir, style: const TextStyle(fontSize: 12, color: Colors.white)), textDirection: TextDirection.ltr);
        tpPainter.layout();
        tpPainter.paint(canvas, tp - Offset(tpPainter.width / 2, tpPainter.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/* ------------------------ Needle painter ------------------------ */
class _CompassNeedlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final path = Path();
    path.moveTo(center.dx, center.dy - 80);
    path.lineTo(center.dx - 14, center.dy + 10);
    path.lineTo(center.dx + 14, center.dy + 10);
    path.close();

    final paint = Paint()..style = PaintingStyle.fill;
    paint.shader = ui.Gradient.linear(Offset(center.dx, center.dy - 80), Offset(center.dx, center.dy), [Colors.redAccent, Colors.red]);
    canvas.drawPath(path, paint);

    canvas.drawCircle(center, 6, Paint()..color = Colors.white);
    canvas.drawCircle(center, 6, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Colors.white70);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/* ------------------------ DOA PAGE ------------------------ */
class DoaPage extends StatelessWidget {
  const DoaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: const [
                Text('Doa Sebelum Sholat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                Text('اللهمَّ اجعلني من عبادك الصالحين', style: TextStyle(fontFamily: 'NotoArabic', fontSize: 20), textAlign: TextAlign.center),
                SizedBox(height: 8),
                Text("Allahumma aj'alni min 'abadika as-salihin", textAlign: TextAlign.center),
                SizedBox(height: 8),
                Text('Ya Allah, jadikanlah aku termasuk hamba-hamba-Mu yang saleh.', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.bookmarks, color: Color(0xFF0F4C81)),
            title: const Text('Doa ringkas lainnya'),
            subtitle: const Text('Tersedia lafaz Arab, Latin, dan arti singkat'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

/* ------------------------ INFO KAABAH PAGE ------------------------ */
class InfoKaabahPage extends StatefulWidget {
  const InfoKaabahPage({super.key});

  @override
  State<InfoKaabahPage> createState() => _InfoKaabahPageState();
}

class _InfoKaabahPageState extends State<InfoKaabahPage> {
  Position? _pos;
  double? _distanceKm;
  static const kaabaLat = 21.4225;
  static const kaabaLng = 39.8262;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    LocationPermission p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    if (p == LocationPermission.whileInUse || p == LocationPermission.always) {
      _pos = await Geolocator.getCurrentPosition();
      final d = Geolocator.distanceBetween(_pos!.latitude, _pos!.longitude, kaabaLat, kaabaLng);
      setState(() => _distanceKm = d / 1000);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Info Ka\'bah', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Koordinat: 21.4225° N, 39.8262° E'),
                const SizedBox(height: 8),
                Text('Jarak dari lokasi Anda: ${_distanceKm?.toStringAsFixed(2) ?? 'menghitung...'} km'),
                const SizedBox(height: 12),
                const Text('Sejarah singkat:'),
                const SizedBox(height: 6),
                const Text('Ka\'bah adalah bangunan suci di pusat Masjidil Haram, Mekkah. Arah sholat umat Islam menghadap ke Ka\'bah.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              
            ),
          ),
        ),
      ],
    );
  }
}

/* ------------------------ ABOUT PAGE ------------------------ */
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Tentang Aplikasi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 14),
          Text(
  """
Aplikasi Qibla ini dibuat dengan UI modern (glass, gradient),
kompas bergerak menggunakan sensor magnetometer, dan info tambahan
tentang Ka'bah.

Nama : Rival Maulana
NIM  : 23552011056

UTS Flutter - Android
""",
  style: TextStyle(fontSize: 17, height: 1.4),
),

        ],
      ),
    );
  }
}
