import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// ======================= Translations =======================
const _t = <String, Map<String, String>>{
  'en': {
    'app': 'GasGuard',
    'home': 'Home',
    'dashboard': 'Dashboard',
    'settings': 'Settings',
    'profile': 'User',
    'hello': 'Hello',
    'safe': 'Safe',
    'warning': 'Warning',
    'danger': 'DANGER',
    'noData': 'No data yet. Connect to the device.',
    'gas': 'Natural gas (% LEL)',
    'co': 'Carbon monoxide (ppm)',
    'air': 'Air quality',
    'connect': 'Connect',
    'disconnect': 'Disconnect',
    'connected': 'Connected',
    'disconnected': 'Not connected',
    'mode': 'Connection mode',
    'sim': 'Simulator',
    'ble': 'Bluetooth',
    'wifi': 'Wi-Fi',
    'language': 'Language',
    'dark': 'Dark mode',
    'name': 'Your name',
    'save': 'Save',
    'saved': 'Saved',
    'contacts': 'Emergency contacts (3)',
    'phone': 'Phone number',
    'thresholds': 'Alarm limits',
    'coLimit': 'CO danger level (ppm)',
    'gasLimit': 'Gas danger level (% LEL)',
    'history': 'Readings log',
    'alarmTitle': 'GAS ALERT! Open windows and leave the room!',
    'mute': 'Mute',
    'sendSms': 'Alert contacts',
    'tipsTitle': 'If the alarm goes off',
    'tips':
        '1. Open doors and windows.\n2. Leave the room and go outside.\n3. Do not switch lights or electrical devices on or off.\n4. Do not light flames or matches.\n5. Call for help from outside.',
    'testAlarm': 'Test alarm',
    'leak': 'Simulate leak',
    'reset': 'Reset to normal',
    'manual': 'Manual values',
    'notReady': 'Bluetooth / Wi-Fi will work once the ESP32 is connected. Use the simulator for now.',
    'last': 'Last reading',
    'smsBody': 'GAS ALERT at my home! Gas',
    'simNote': 'Simulator emits a reading every 2 seconds (the real device: every 10 minutes).',
    'protectOn': 'Background protection is ON',
    'protectOff': 'Background protection is OFF',
    'enable': 'Enable protection',
    'disable': 'Turn off',
    'openSettings': 'Phone settings',
    'permDenied': 'Please allow notifications (and Bluetooth), otherwise the alarm cannot reach you.',
    'notifTitle': 'GAS ALERT!',
    'svcTitle': 'GasGuard is protecting you',
    'svcText': 'Monitoring gas and CO',
    'batteryText':
        'To keep the alarm working when the screen is off: allow notifications, set Battery to "Unrestricted" / "No restrictions" for this app, turn on Autostart (Tecno, Infinix, Itel, Xiaomi, Oppo), and lock the app in the recent apps list.',
  },
  'ar': {
    'app': 'حارس الغاز',
    'home': 'الرئيسية',
    'dashboard': 'لوحة القراءات',
    'settings': 'الإعدادات',
    'profile': 'المستخدم',
    'hello': 'أهلاً',
    'safe': 'آمن',
    'warning': 'تحذير',
    'danger': 'خطر',
    'noData': 'لا توجد بيانات بعد. اتصل بالجهاز.',
    'gas': 'الغاز الطبيعي (% من حد الانفجار)',
    'co': 'أول أكسيد الكربون (ppm)',
    'air': 'جودة الهواء',
    'connect': 'اتصال',
    'disconnect': 'قطع الاتصال',
    'connected': 'متصل',
    'disconnected': 'غير متصل',
    'mode': 'طريقة الاتصال',
    'sim': 'محاكاة',
    'ble': 'بلوتوث',
    'wifi': 'واي فاي',
    'language': 'اللغة',
    'dark': 'الوضع الداكن',
    'name': 'اسمك',
    'save': 'حفظ',
    'saved': 'تم الحفظ',
    'contacts': 'أرقام الطوارئ (3)',
    'phone': 'رقم الهاتف',
    'thresholds': 'حدود الإنذار',
    'coLimit': 'حد الخطر لأول أكسيد الكربون (ppm)',
    'gasLimit': 'حد الخطر للغاز (% من حد الانفجار)',
    'history': 'سجل القراءات',
    'alarmTitle': 'تنبيه غاز! افتح الشبابيك واخرج من الغرفة فوراً!',
    'mute': 'كتم',
    'sendSms': 'تنبيه الأرقام',
    'tipsTitle': 'لو الإنذار اشتغل',
    'tips':
        '١. افتح الأبواب والشبابيك.\n٢. اخرج من الغرفة إلى الخارج.\n٣. لا تشغّل أو تطفئ الكهرباء أو الأجهزة.\n٤. لا تشعل أي نار أو عود ثقاب.\n٥. اطلب المساعدة من الخارج.',
    'testAlarm': 'اختبار الإنذار',
    'leak': 'محاكاة تسريب',
    'reset': 'رجوع للوضع الطبيعي',
    'manual': 'قيم يدوية',
    'notReady': 'البلوتوث والواي فاي هيشتغلوا لما يتوصل الـ ESP32. استخدم المحاكاة دلوقتي.',
    'last': 'آخر قراءة',
    'smsBody': 'تنبيه غاز في بيتي! الغاز',
    'simNote': 'المحاكاة بتبعت قراءة كل ثانيتين (الجهاز الحقيقي: كل 10 دقايق).',
    'protectOn': 'الحماية في الخلفية شغالة',
    'protectOff': 'الحماية في الخلفية مقفولة',
    'enable': 'تفعيل الحماية',
    'disable': 'إيقاف',
    'openSettings': 'إعدادات الموبايل',
    'permDenied': 'من فضلك اسمح بالإشعارات (والبلوتوث)، وإلا الإنذار مش هيوصلك.',
    'notifTitle': 'تنبيه غاز!',
    'svcTitle': 'حارس الغاز بيحميك',
    'svcText': 'مراقبة الغاز وأول أكسيد الكربون',
    'batteryText':
        'عشان الإنذار يفضل شغال والشاشة مقفولة: اسمح بالإشعارات، وخلّي البطارية للتطبيق "بدون قيود"، وشغّل التشغيل التلقائي (Autostart) في Tecno وInfinix وItel وXiaomi وOppo، وثبّت التطبيق في قائمة التطبيقات الأخيرة.',
  },
  'fr': {
    'app': 'GasGuard',
    'home': 'Accueil',
    'dashboard': 'Tableau de bord',
    'settings': 'Réglages',
    'profile': 'Utilisateur',
    'hello': 'Bonjour',
    'safe': 'Sûr',
    'warning': 'Attention',
    'danger': 'DANGER',
    'noData': 'Aucune donnée. Connectez l\'appareil.',
    'gas': 'Gaz naturel (% LIE)',
    'co': 'Monoxyde de carbone (ppm)',
    'air': 'Qualité de l\'air',
    'connect': 'Connecter',
    'disconnect': 'Déconnecter',
    'connected': 'Connecté',
    'disconnected': 'Non connecté',
    'mode': 'Mode de connexion',
    'sim': 'Simulateur',
    'ble': 'Bluetooth',
    'wifi': 'Wi-Fi',
    'language': 'Langue',
    'dark': 'Mode sombre',
    'name': 'Votre nom',
    'save': 'Enregistrer',
    'saved': 'Enregistré',
    'contacts': 'Numéros d\'urgence (3)',
    'phone': 'Numéro de téléphone',
    'thresholds': 'Seuils d\'alarme',
    'coLimit': 'Seuil de danger CO (ppm)',
    'gasLimit': 'Seuil de danger gaz (% LIE)',
    'history': 'Journal des relevés',
    'alarmTitle': 'ALERTE GAZ ! Ouvrez les fenêtres et sortez de la pièce !',
    'mute': 'Couper',
    'sendSms': 'Alerter les contacts',
    'tipsTitle': 'Si l\'alarme se déclenche',
    'tips': '1. Ouvrez portes et fenêtres.\n2. Sortez de la pièce.\n3. N\'allumez ni n\'éteignez l\'électricité ou les appareils.\n4. N\'allumez aucune flamme ni allumette.\n5. Appelez à l\'aide depuis l\'extérieur.',
    'testAlarm': 'Tester l\'alarme',
    'leak': 'Simuler une fuite',
    'reset': 'Retour à la normale',
    'manual': 'Valeurs manuelles',
    'notReady': 'Bluetooth et Wi-Fi fonctionneront une fois l\'ESP32 connecté. Utilisez le simulateur pour l\'instant.',
    'last': 'Dernier relevé',
    'smsBody': 'ALERTE GAZ chez moi ! Gaz',
    'simNote': 'Le simulateur envoie un relevé toutes les 2 secondes (appareil réel : toutes les 10 minutes).',
    'protectOn': 'Protection en arrière-plan activée',
    'protectOff': 'Protection en arrière-plan désactivée',
    'enable': 'Activer la protection',
    'disable': 'Désactiver',
    'openSettings': 'Réglages du téléphone',
    'permDenied': 'Autorisez les notifications (et le Bluetooth), sinon l\'alarme ne pourra pas vous joindre.',
    'notifTitle': 'ALERTE GAZ !',
    'svcTitle': 'GasGuard vous protège',
    'svcText': 'Surveillance du gaz et du CO',
    'batteryText': 'Pour que l\'alarme fonctionne écran éteint : autorisez les notifications, réglez la batterie de l\'application sur "Sans restriction", activez le démarrage automatique (Tecno, Infinix, Itel, Xiaomi, Oppo) et verrouillez l\'app dans la liste des applications récentes.',
  },
  'kri': {
    'app': 'GasGuard',
    'home': 'Om',
    'dashboard': 'Dashbod',
    'settings': 'Setin',
    'profile': 'Yu prɔfayl',
    'hello': 'Aw',
    'safe': 'Sef',
    'warning': 'Wɔnin',
    'danger': 'DANGA',
    'noData': 'No data yet. Kɔnɛkt di divays.',
    'gas': 'Natural gas (% LEL)',
    'co': 'Kabɔn mɔnɔksaid (ppm)',
    'air': 'Ɛya kwaliti',
    'connect': 'Kɔnɛkt',
    'disconnect': 'Dɔnt kɔnɛkt',
    'connected': 'Don kɔnɛkt',
    'disconnected': 'Nɔ kɔnɛkt',
    'mode': 'Kɔnɛkshɔn mɔd',
    'sim': 'Sim',
    'ble': 'Bluetooth',
    'wifi': 'Wi-Fi',
    'language': 'Langwej',
    'dark': 'Dak mɔd',
    'name': 'Yu nem',
    'save': 'Sev',
    'saved': 'Don sev',
    'contacts': 'Emajɛnsi nɔmba (3)',
    'phone': 'Fon nɔmba',
    'thresholds': 'Alam limit',
    'coLimit': 'CO danga level (ppm)',
    'gasLimit': 'Gas danga level (% LEL)',
    'history': 'Rɛkɔd fɔ di rɛdin dɛn',
    'alarmTitle': 'GAS ALAM! Opin di windo dɛn ɛn kɔm awt di rum!',
    'mute': 'Mut',
    'sendSms': 'Alɛt di nɔmba dɛn',
    'tipsTitle': 'Ɛf di alam ɡo ɔf',
    'tips': '1. Opin di dɔ ɛn windo.\n2. Kɔm awt di rum go awtsay.\n3. Nɔ tɔn layt ɔ elɛktrik ɔ ɛni divays.\n4. Nɔ laet ɛni faya ɔ matsis.\n5. Kɔl fɔ ɛp frɔm awtsay.',
    'testAlarm': 'Tɛst di alam',
    'leak': 'Simulet gas lik',
    'reset': 'Go bak to nɔmal',
    'manual': 'Manual valiu dɛn',
    'notReady': 'Bluetooth ɛn Wi-Fi go wɔk wen di ESP32 kɔnɛkt. Yuz sim fɔ naw.',
    'last': 'Las rɛdin',
    'smsBody': 'GAS ALAM na mi os! Gas',
    'simNote': 'Di sim de sɛnd wan rɛdin ɛvri 2 sɛkɛn (di rial divays: ɛvri 10 minit).',
    'protectOn': 'Bak grawnd protɛkshɔn dɔn ɔn',
    'protectOff': 'Bak grawnd protɛkshɔn ɔf',
    'enable': 'Aktiv protɛkshɔn',
    'disable': 'Stɔp',
    'openSettings': 'Fon setin',
    'permDenied': 'Abɛg alaw nɔtifikeshɔn ɛn Bluetooth, ɔda alam nɔ go rich yu.',
    'notifTitle': 'GAS ALAM!',
    'svcTitle': 'GasGuard de protɛkt yu',
    'svcText': 'Di de wach gas ɛn CO',
    'batteryText': 'Fɔ mek alam wɔk wen skrin lɔk: alaw nɔtifikeshɔn, put di bateri fɔ dis app fɔ "No limit", tɔn ɔn Autostart (Tecno, Infinix, Itel, Xiaomi, Oppo), ɛn lɔk di app ɔnɔ di rɛsɛnt aps list.',
  },
};

// ======================= Models =======================
class Reading {
  final DateTime time;
  final double gas; // % LEL
  final double co; // ppm
  final double aq; // 0-100 (100 = clean)
  Reading(this.time, this.gas, this.co, this.aq);
}

/// 0 = safe, 1 = warning, 2 = danger
int levelOf(Reading r, AppState s) {
  if (r.co >= s.coDanger || r.gas >= s.gasDanger) return 2;
  if (r.co >= s.coDanger / 2 || r.gas >= s.gasDanger / 2) return 1;
  return 0;
}

Color levelColor(int l) =>
    l == 2 ? Colors.red : (l == 1 ? Colors.orange : Colors.green);

String hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

// ======================= Device layer =======================
// Swap implementations here when the ESP32 arrives:
//  - BleDevice  (flutter_blue_plus)  -> offline, same room
//  - WifiDevice (MQTT / Firebase)    -> remote alerts
abstract class DeviceService {
  Stream<Reading> get stream;
  Future<void> start();
  Future<void> stop();
}

class MockDevice implements DeviceService {
  final _c = StreamController<Reading>.broadcast();
  final _r = Random();
  Timer? _tm;
  double gas = 1, co = 3, aq = 92;
  bool manual = false;

  @override
  Stream<Reading> get stream => _c.stream;

  @override
  Future<void> start() async {
    _tm?.cancel();
    _tm = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!manual) {
        gas = (gas + _r.nextDouble() - 0.5).clamp(0.0, 4.0);
        co = (co + (_r.nextDouble() * 2 - 1)).clamp(0.0, 12.0);
        aq = (aq + (_r.nextDouble() * 4 - 2)).clamp(80.0, 100.0);
      }
      _c.add(Reading(DateTime.now(), gas, co, aq));
    });
  }

  @override
  Future<void> stop() async => _tm?.cancel();
}

// ======================= Foreground service =======================
// The service only keeps the app process alive (so BLE / Wi-Fi listeners and the
// siren keep working with the screen off). All logic stays in AppState.
@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(KeepAliveHandler());
}

class KeepAliveHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}
  @override
  void onRepeatEvent(DateTime timestamp) {}
  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}

// ======================= App state =======================
class AppState extends ChangeNotifier {
  late SharedPreferences p;
  String lang = 'ar';
  bool dark = false;
  String name = '';
  List<String> phones = ['', '', ''];
  double coDanger = 100, gasDanger = 20;
  int conn = 0; // 0 sim, 1 ble, 2 wifi
  bool connected = false;
  String? msg;
  Reading? latest;
  final List<Reading> history = [];
  bool alarm = false, muted = false;
  final mock = MockDevice();
  StreamSubscription<Reading>? _sub;
  final _player = AudioPlayer();
  final _notif = FlutterLocalNotificationsPlugin();
  bool protection = false;
  bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  String tr(String k) => _t[lang]![k] ?? k;
  void refresh() => notifyListeners();

  Future<void> load() async {
    p = await SharedPreferences.getInstance();
    lang = p.getString('lang') ?? 'ar';
    dark = p.getBool('dark') ?? false;
    name = p.getString('name') ?? '';
    phones = p.getStringList('phones') ?? ['', '', ''];
    coDanger = p.getDouble('co') ?? 100;
    gasDanger = p.getDouble('gas') ?? 20;
    protection = p.getBool('protection') ?? false;
    await _initPlatform();
  }

  Future<void> _initPlatform() async {
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setAudioContext(AudioContext(
        android: const AudioContextAndroid(
          usageType: AndroidUsageType.alarm,
          contentType: AndroidContentType.sonification,
          audioFocus: AndroidAudioFocus.gain,
        ),
      ));
    } catch (_) {}
    if (!isAndroid) return;
    await _notif.initialize(settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher')));
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'gg_service',
        channelName: 'GasGuard protection',
        channelDescription: 'Keeps gas monitoring alive in the background',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(15000),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
    if (protection) await _startService();
  }

  Future<void> _startService() async {
    try {
      if (await FlutterForegroundTask.isRunningService) return;
      await FlutterForegroundTask.startService(
        serviceId: 256,
        notificationTitle: tr('svcTitle'),
        notificationText: tr('svcText'),
        callback: startCallback,
      );
    } catch (e) {
      msg = '$e';
      notifyListeners();
    }
  }

  Future<bool> enableProtection() async {
    msg = null;
    if (isAndroid) {
      final res = await [
        Permission.notification,
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
      ].request();
      if (!(res[Permission.notification]?.isGranted ?? false)) {
        msg = tr('permDenied');
        notifyListeners();
        return false;
      }
      await Permission.ignoreBatteryOptimizations.request();
      await _startService();
    }
    protection = true;
    save();
    return true;
  }

  Future<void> disableProtection() async {
    if (isAndroid) {
      try {
        await FlutterForegroundTask.stopService();
      } catch (_) {}
    }
    protection = false;
    save();
  }

  void save() {
    p.setString('lang', lang);
    p.setBool('dark', dark);
    p.setString('name', name);
    p.setStringList('phones', phones);
    p.setDouble('co', coDanger);
    p.setDouble('gas', gasDanger);
    p.setBool('protection', protection);
    notifyListeners();
  }

  Future<void> connect() async {
    msg = null;
    if (conn != 0) {
      msg = tr('notReady');
      notifyListeners();
      return;
    }
    await _sub?.cancel();
    await mock.start();
    _sub = mock.stream.listen(_onReading);
    connected = true;
    notifyListeners();
  }

  Future<void> disconnect() async {
    await mock.stop();
    await _sub?.cancel();
    connected = false;
    _stopSiren();
    notifyListeners();
  }

  void _onReading(Reading r) {
    latest = r;
    history.add(r);
    if (history.length > 144) history.removeAt(0); // 24h at 10 min
    final l = levelOf(r, this);
    if (l == 2 && !muted && !alarm) startAlarm();
    if (l < 2) {
      muted = false;
      _stopSiren();
    }
    notifyListeners();
  }

  Future<void> startAlarm() async {
    alarm = true;
    notifyListeners();
    try {
      await _player.play(AssetSource('siren.wav'));
    } catch (_) {}
    HapticFeedback.heavyImpact();
    if (isAndroid) {
      try {
        await _notif.show(
          id: 1,
          title: tr('notifTitle'),
          body: tr('alarmTitle'),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'gg_alarm',
              'Gas alarm',
              channelDescription: 'Loud alert when gas or CO is dangerous',
              importance: Importance.max,
              priority: Priority.max,
              category: AndroidNotificationCategory.alarm,
              fullScreenIntent: true,
              ongoing: true,
              playSound: false, // the siren is played by audioplayers (alarm volume)
              enableVibration: true,
              additionalFlags: Int32List.fromList([4]),
            ),
          ),
        );
      } catch (_) {}
    }
  }

  void _stopSiren() {
    if (!alarm) return;
    alarm = false;
    _player.stop().catchError((_) {});
    if (isAndroid) _notif.cancel(id: 1);
  }

  void silence() {
    muted = true;
    _stopSiren();
    notifyListeners();
  }

  Future<void> alertContacts() async {
    final nums = phones.where((e) => e.trim().isNotEmpty).join(',');
    if (nums.isEmpty) return;
    final r = latest;
    final body = r == null
        ? tr('smsBody')
        : '${tr('smsBody')} ${r.gas.toStringAsFixed(0)}% LEL, CO ${r.co.toStringAsFixed(0)} ppm.';
    try {
      await launchUrl(Uri(scheme: 'sms', path: nums, queryParameters: {'body': body}));
    } catch (_) {}
  }
}

final app = AppState();

// ======================= Entry =======================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.load();
  runApp(const GasGuardApp());
}

class GasGuardApp extends StatelessWidget {
  const GasGuardApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => MaterialApp(
        title: 'GasGuard',
        debugShowCheckedModeBanner: false,
        themeMode: app.dark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.teal,
            brightness: Brightness.dark),
        builder: (context, child) => Directionality(
          textDirection: app.lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: const Shell(),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [const HomePage(), const DashboardPage(), const SettingsPage(), const ProfilePage()];
    return Scaffold(
      appBar: AppBar(title: Text(app.tr('app')), centerTitle: true),
      body: Column(children: [
        if (app.alarm) const AlarmBanner(),
        Expanded(child: IndexedStack(index: i, children: pages)),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: app.tr('home')),
          NavigationDestination(icon: const Icon(Icons.speed), label: app.tr('dashboard')),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), label: app.tr('settings')),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: app.tr('profile')),
        ],
      ),
    );
  }
}

class AlarmBanner extends StatelessWidget {
  const AlarmBanner({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.red,
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Row(children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 36),
          const SizedBox(width: 10),
          Expanded(
              child: Text(app.tr('alarmTitle'),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
              child: FilledButton.tonal(
                  onPressed: app.silence, child: Text(app.tr('mute')))),
          const SizedBox(width: 8),
          Expanded(
              child: FilledButton.tonal(
                  onPressed: app.alertContacts, child: Text(app.tr('sendSms')))),
        ]),
      ]),
    );
  }
}

// ======================= Home =======================
class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final r = app.latest;
        final l = r == null ? 0 : levelOf(r, app);
        final c = r == null ? Colors.grey : levelColor(l);
        final label = r == null ? app.tr('noData') : app.tr(['safe', 'warning', 'danger'][l]);
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text('${app.tr('hello')}${app.name.isEmpty ? '' : ', ${app.name}'}',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            color: c.withValues(alpha: 0.15),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Icon(l == 2 ? Icons.warning_rounded : Icons.shield_outlined, size: 72, color: c),
                const SizedBox(height: 8),
                Text(label,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: c)),
                if (r != null) Text('${app.tr('last')}: ${hhmm(r.time)}'),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(app.connected ? Icons.link : Icons.link_off,
                  color: app.connected ? Colors.green : Colors.grey),
              title: Text(app.connected ? app.tr('connected') : app.tr('disconnected')),
              subtitle: Text(app.tr(['sim', 'ble', 'wifi'][app.conn])),
              trailing: FilledButton(
                onPressed: app.connected ? app.disconnect : app.connect,
                child: Text(app.connected ? app.tr('disconnect') : app.tr('connect')),
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(app.protection ? Icons.verified_user : Icons.gpp_maybe,
                      color: app.protection ? Colors.green : Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(app.protection ? app.tr('protectOn') : app.tr('protectOff'),
                          style: Theme.of(context).textTheme.titleMedium)),
                ]),
                const SizedBox(height: 8),
                Text(app.tr('batteryText')),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [
                  FilledButton(
                    onPressed: () =>
                        app.protection ? app.disableProtection() : app.enableProtection(),
                    child: Text(app.protection ? app.tr('disable') : app.tr('enable')),
                  ),
                  OutlinedButton(
                      onPressed: () => openAppSettings(), child: Text(app.tr('openSettings'))),
                ]),
              ]),
            ),
          ),
          if (app.msg != null)
            Padding(
                padding: const EdgeInsets.all(8),
                child: Text(app.msg!, style: const TextStyle(color: Colors.orange))),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(app.tr('tipsTitle'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(app.tr('tips')),
              ]),
            ),
          ),
        ]);
      },
    );
  }
}

// ======================= Dashboard =======================
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Widget meter(String title, double v, double max, String unit, Color c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title),
          const SizedBox(height: 4),
          Text('${v.toStringAsFixed(1)} $unit',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: c)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
              value: (v / max).clamp(0.0, 1.0), color: c, minHeight: 10),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final r = app.latest;
        if (r == null) {
          return Center(child: Text(app.tr('noData')));
        }
        final recent = app.history.reversed.take(30).toList().reversed.toList();
        final maxCo = max(app.coDanger * 1.2, 1.0);
        return ListView(padding: const EdgeInsets.all(16), children: [
          meter(app.tr('gas'), r.gas, max(app.gasDanger * 1.5, 1),
              '%', r.gas >= app.gasDanger ? Colors.red : (r.gas >= app.gasDanger / 2 ? Colors.orange : Colors.green)),
          meter(app.tr('co'), r.co, maxCo, 'ppm',
              r.co >= app.coDanger ? Colors.red : (r.co >= app.coDanger / 2 ? Colors.orange : Colors.green)),
          meter(app.tr('air'), r.aq, 100, '%', r.aq < 50 ? Colors.red : (r.aq < 75 ? Colors.orange : Colors.green)),
          const SizedBox(height: 8),
          Text(app.tr('history'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 90,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final x in recent)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      height: max(3, 90 * (x.co / maxCo).clamp(0.0, 1.0)),
                      color: levelColor(levelOf(x, app)),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 24),
          for (final x in app.history.reversed.take(10))
            ListTile(
              dense: true,
              leading: Icon(Icons.circle, size: 14, color: levelColor(levelOf(x, app))),
              title: Text(hhmm(x.time)),
              subtitle: Text(
                  'Gas ${x.gas.toStringAsFixed(1)}% LEL  •  CO ${x.co.toStringAsFixed(1)} ppm  •  ${app.tr('air')} ${x.aq.toStringAsFixed(0)}%'),
            ),
        ]);
      },
    );
  }
}

// ======================= Settings =======================
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final m = app.mock;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text(app.tr('language'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ar', label: Text('العربية')),
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'fr', label: Text('Français')),
              ButtonSegment(value: 'kri', label: Text('Krio')),
            ],
            selected: {app.lang},
            onSelectionChanged: (s) {
              app.lang = s.first;
              app.save();
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(app.tr('dark')),
            value: app.dark,
            onChanged: (v) {
              app.dark = v;
              app.save();
            },
          ),
          const Divider(),
          Text(app.tr('mode'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text(app.tr('sim'))),
              ButtonSegment(value: 1, label: Text(app.tr('ble'))),
              ButtonSegment(value: 2, label: Text(app.tr('wifi'))),
            ],
            selected: {app.conn},
            onSelectionChanged: (s) async {
              await app.disconnect();
              app.conn = s.first;
              app.refresh();
            },
          ),
          const Divider(),
          Text(app.tr('thresholds'), style: Theme.of(context).textTheme.titleMedium),
          Text('${app.tr('coLimit')}: ${app.coDanger.round()}'),
          Slider(
              value: app.coDanger, min: 35, max: 400,
              onChanged: (v) { app.coDanger = v; app.refresh(); },
              onChangeEnd: (_) => app.save()),
          Text('${app.tr('gasLimit')}: ${app.gasDanger.round()}'),
          Slider(
              value: app.gasDanger, min: 5, max: 50,
              onChanged: (v) { app.gasDanger = v; app.refresh(); },
              onChangeEnd: (_) => app.save()),
          if (app.conn == 0) ...[
            const Divider(),
            Text(app.tr('sim'), style: Theme.of(context).textTheme.titleMedium),
            Text(app.tr('simNote'), style: Theme.of(context).textTheme.bodySmall),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(app.tr('manual')),
              value: m.manual,
              onChanged: (v) { m.manual = v; app.refresh(); },
            ),
            if (m.manual) ...[
              Text('${app.tr('gas')}: ${m.gas.toStringAsFixed(1)}'),
              Slider(value: m.gas, min: 0, max: 60, onChanged: (v) { m.gas = v; app.refresh(); }),
              Text('${app.tr('co')}: ${m.co.toStringAsFixed(0)}'),
              Slider(value: m.co, min: 0, max: 500, onChanged: (v) { m.co = v; app.refresh(); }),
              Text('${app.tr('air')}: ${m.aq.toStringAsFixed(0)}'),
              Slider(value: m.aq, min: 0, max: 100, onChanged: (v) { m.aq = v; app.refresh(); }),
            ],
            Wrap(spacing: 8, children: [
              FilledButton.tonal(
                onPressed: () {
                  m.manual = true;
                  m.gas = app.gasDanger + 5;
                  m.co = app.coDanger + 20;
                  m.aq = 30;
                  app.refresh();
                },
                child: Text(app.tr('leak')),
              ),
              FilledButton.tonal(
                onPressed: () {
                  m.manual = false;
                  m.gas = 1; m.co = 3; m.aq = 92;
                  app.refresh();
                },
                child: Text(app.tr('reset')),
              ),
              OutlinedButton(onPressed: app.startAlarm, child: Text(app.tr('testAlarm'))),
            ]),
          ],
        ]);
      },
    );
  }
}

// ======================= Profile =======================
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController nameC = TextEditingController(text: app.name);
  late final List<TextEditingController> phoneC =
      List.generate(3, (i) => TextEditingController(text: app.phones[i]));

  @override
  Widget build(BuildContext context) {
    // rebuild labels on language change without resetting text controllers
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
        const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 48)),
        const SizedBox(height: 16),
        TextField(
          controller: nameC,
          decoration: InputDecoration(
              labelText: app.tr('name'), border: const OutlineInputBorder()),
        ),
        const SizedBox(height: 20),
        Text(app.tr('contacts'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              controller: phoneC[i],
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: '${app.tr('phone')} ${i + 1}',
                prefixIcon: const Icon(Icons.phone),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            app.name = nameC.text.trim();
            app.phones = phoneC.map((c) => c.text.trim()).toList();
            app.save();
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(app.tr('saved'))));
          },
          child: Text(app.tr('save')),
        ),
      ]),
    );
  }
}
