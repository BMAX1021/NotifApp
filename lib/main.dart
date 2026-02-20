import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

final FlutterLocalNotificationsPlugin flnp = FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  await flnp.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );

  await flnp
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();

  runApp(const MyApp());
}

// ─── Helpers ─────────────────────────────────────────────────────────────────
NotificationDetails _det(String id, String name, Color color) =>
    NotificationDetails(
      android: AndroidNotificationDetails(id, name,
          importance: Importance.high,
          priority: Priority.high,
          color: color),
    );

Future<void> showInstant() => flnp.show(1, '⚡ Notifikasyon Imedya!',
    'Ou te klike bouton a. Li parèt imedyatman!',
    _det('ch1', 'Imedya', const Color(0xFF6C63FF)));

Future<void> showScheduled() => flnp.zonedSchedule(
      2,
      '⏰ Notifikasyon Pwograme!',
      'Notifikasyon sa a te pwograme 5 segonn depi ou te klike.',
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5)),
      _det('ch2', 'Pwograme', const Color(0xFF00BFA5)),
      androidScheduleMode: AndroidScheduleMode.inexact,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

Future<void> showAction() => flnp.show(
      3, '🔔 Envitasyon Nouvo!', 'Aksepte oswa refize envitasyon an.',
      const NotificationDetails(
        android: AndroidNotificationDetails('ch3', 'Aksyon',
            importance: Importance.high,
            priority: Priority.high,
            color: Color(0xFFFF6B6B),
            actions: [
              AndroidNotificationAction('accept', '✅ Aksepte'),
              AndroidNotificationAction('decline', '❌ Refize',
                  cancelNotification: true),
            ]),
      ),
    );

Future<void> showBigText() => flnp.show(
      4, '📰 Mesaj Long', 'Klike pou ekspanse...',
      const NotificationDetails(
        android: AndroidNotificationDetails('ch4', 'Tèks Long',
            importance: Importance.high,
            priority: Priority.high,
            color: Color(0xFFFFA726),
            styleInformation: BigTextStyleInformation(
              'Flutter pèmèt ou kreye aplikasyon bèl pou Android ak iOS.\n\n'
              'Notifikasyon long yo itil pou:\n'
              '• Mesaj imèl\n• Rezime nouvèl\n• Enfòmasyon detaye',
              contentTitle: '📰 Mesaj Long Detaye',
              summaryText: 'Ekspanse pou li tout',
            )),
      ),
    );

Future<void> showRepeating() => flnp.periodicallyShow(
      5, '🔁 Notifikasyon Repete', 'Notifikasyon sa a ap repete otomatikman!',
      RepeatInterval.everyMinute,
      _det('ch5', 'Repete', const Color(0xFF9C27B0)),
      androidScheduleMode: AndroidScheduleMode.inexact,
    );

// ─── APP ─────────────────────────────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Notifikasyon Flutter',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      );
}

// ─── SPLASH SCREEN ────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scaleAnim = Tween<double>(begin: 0.6, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();

    // Ale sou HomePage apre 3 segonn
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, a, __) => const HomePage(),
            transitionsBuilder: (_, a, __, child) =>
                FadeTransition(opacity: a, child: child),
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFE3F0FF), Color(0xFF1565C0)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ikòn
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1565C0).withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: const Color(0xFF1565C0).withOpacity(0.5), width: 2),
                    ),
                    child: const Icon(Icons.notifications_active,
                        size: 60, color: Color(0xFF1565C0)),
                  ),
                  const SizedBox(height: 28),
                  // Tit
                  const Text('Notifikasyon',
                      style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0),
                          letterSpacing: 1.5)),
                  const SizedBox(height: 10),
                  // Sou-tit
                  Text('Flutter Local Notifications',
                      style: TextStyle(
                          fontSize: 15,
                          color: const Color(0xFF1565C0).withOpacity(0.7),
                          letterSpacing: 1.2)),
                  const SizedBox(height: 50),
                  // Loading indicator
                  SizedBox(
                    width: 140,
                    child: LinearProgressIndicator(
                      backgroundColor: const Color(0xFF1565C0).withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Ap chaje...',
                      style: TextStyle(
                          fontSize: 13,
                          color: const Color(0xFF1565C0).withOpacity(0.7))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── HOME PAGE ────────────────────────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _status = 'Klike yon bouton pou voye notifikasyon!';
  bool _repeating = false;

  void _setStatus(String s) => setState(() => _status = s);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('🔔 Notifikasyon Flutter',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _statusBanner(),
            const SizedBox(height: 20),

            _card('⚡', 'Notifikasyon Imedya', const Color(0xFF6C63FF),
                'Parèt tousuit. Itilize flnp.show()', () async {
              await showInstant();
              _setStatus('✅ Notifikasyon imedya voye!');
            }),

            _card('⏰', 'Notifikasyon Pwograme (5 sèk)',
                const Color(0xFF00BFA5),
                'Parèt nan 5 segonn. Itilize flnp.zonedSchedule()', () async {
              await showScheduled();
              _setStatus('⏳ Ap parèt nan 5 segonn...');
            }),

            _card('🎯', 'Notifikasyon ak Bouton Aksyon',
                const Color(0xFFFF6B6B),
                'Gen bouton Aksepte/Refize. Itilize AndroidNotificationAction',
                () async {
              await showAction();
              _setStatus('🎯 Notifikasyon ak aksyon voye!');
            }),

            _card('📰', 'Notifikasyon Tèks Long', const Color(0xFFFFA726),
                'Ekspanse pou montre tèks long. Itilize BigTextStyleInformation',
                () async {
              await showBigText();
              _setStatus('📰 Ekspanse li pou li tout!');
            }),

            _card(
              _repeating ? '⏹️' : '🔁',
              _repeating ? 'Kanpe Repete' : 'Kòmanse Notifikasyon Repete',
              const Color(0xFF9C27B0),
              'Repete chak minit. Itilize flnp.periodicallyShow()',
              () async {
                if (_repeating) {
                  await flnp.cancel(5);
                  setState(() => _repeating = false);
                  _setStatus('⏹️ Notifikasyon repete kanpe!');
                } else {
                  await showRepeating();
                  setState(() => _repeating = true);
                  _setStatus('🔁 Ap repete chak minit!');
                }
              },
            ),

            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await flnp.cancelAll();
                setState(() => _repeating = false);
                _setStatus('🗑️ Tout notifikasyon anile!');
              },
              icon: const Icon(Icons.clear_all, color: Colors.red),
              label: const Text('Anile Tout',
                  style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBanner() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3)),
        ),
        child: Row(children: [
          const Icon(Icons.info_outline, color: Color(0xFF6C63FF)),
          const SizedBox(width: 10),
          Expanded(
              child: Text(_status, style: const TextStyle(fontSize: 14))),
        ]),
      );

  Widget _card(String icon, String title, Color color, String desc,
          VoidCallback onTap) =>
      Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onTap,
                  icon: Text(icon, style: const TextStyle(fontSize: 18)),
                  label: Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(desc,
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey[600])),
            ]),
      );
}