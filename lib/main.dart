import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/campus_class.dart';
import 'screens/auth_screen.dart';
import 'screens/campus_info_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/schedule_screen.dart';
import 'services/firebase_setup.dart';
import 'services/profile_store.dart';
import 'widgets/page_list.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeFirebase();
    await Hive.initFlutter();
    Hive.registerAdapter(CampusClassAdapter());
    final schedule = await Hive.openBox<CampusClass>('schedule');
    final preferences = await SharedPreferences.getInstance();

    runApp(SmartCampusApp(schedule: schedule, preferences: preferences));
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stackTrace),
    );
    runApp(
      MaterialApp(
        title: 'Smart Campus',
        home: Scaffold(
          appBar: AppBar(title: const Text('Smart Campus')),
          body: const PageList(
            children: [
              Text(
                'Smart Campus could not start. Check the app setup and reopen it.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SmartCampusApp extends StatefulWidget {
  const SmartCampusApp({
    super.key,
    required this.schedule,
    required this.preferences,
  });

  final Box<CampusClass> schedule;
  final SharedPreferences preferences;

  @override
  State<SmartCampusApp> createState() => _SmartCampusAppState();
}

class _SmartCampusAppState extends State<SmartCampusApp> {
  static const _themeKey = 'darkMode';
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final Stream<User?> _session = FirebaseAuth.instance.authStateChanges();
  late bool _darkMode = widget.preferences.getBool(_themeKey) ?? false;
  bool _registering = false;

  Future<void> _setTheme(bool dark) async {
    final saved = await widget.preferences.setBool(_themeKey, dark);
    if (!saved) throw StateError('Could not save theme.');
    if (mounted) setState(() => _darkMode = dark);
  }

  Future<void> _createAccount(
    String email,
    String password,
    String name,
  ) async {
    setState(() => _registering = true);
    try {
      final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      try {
        await createProfile(result.user!, name, '');
      } catch (_) {
        _messenger.currentState?.showSnackBar(
          const SnackBar(
            content: Text(
              'Your account is ready. Profile creation could not be confirmed. '
              'Open Profile to check or finish setup.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  ThemeData _theme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff254c86),
        brightness: brightness,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        errorMaxLines: 3,
        helperMaxLines: 3,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Campus',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: StreamBuilder<User?>(
        stream: _session,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;
          if (user == null || _registering) {
            return AuthScreen(createAccount: _createAccount);
          }

          return _CampusNavigation(
            key: ValueKey(user.uid),
            user: user,
            schedule: widget.schedule,
            darkMode: _darkMode,
            changeTheme: _setTheme,
          );
        },
      ),
    );
  }
}

class _CampusNavigation extends StatefulWidget {
  const _CampusNavigation({
    super.key,
    required this.user,
    required this.schedule,
    required this.darkMode,
    required this.changeTheme,
  });

  final User user;
  final Box<CampusClass> schedule;
  final bool darkMode;
  final Future<void> Function(bool) changeTheme;

  @override
  State<_CampusNavigation> createState() => _CampusNavigationState();
}

class _CampusNavigationState extends State<_CampusNavigation> {
  static const _labels = ['Home', 'Schedule', 'Campus Info', 'Profile'];
  static const _icons = [
    Icons.home_outlined,
    Icons.calendar_today_outlined,
    Icons.info_outline,
    Icons.person_outline,
  ];
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scaledLabelSize = MediaQuery.textScalerOf(context).scale(14);
    final useDrawer = width / 4 < scaledLabelSize * 6;

    return Scaffold(
      appBar: AppBar(title: Text(_tab == 0 ? 'Smart Campus' : _labels[_tab])),
      drawer: useDrawer
          ? NavigationDrawer(
              selectedIndex: _tab,
              onDestinationSelected: (index) {
                Navigator.of(context).pop();
                setState(() => _tab = index);
              },
              children: [
                for (var index = 0; index < _labels.length; index++)
                  NavigationDrawerDestination(
                    icon: Icon(_icons[index]),
                    label: Text(_labels[index]),
                  ),
              ],
            )
          : null,
      body: switch (_tab) {
        0 => const HomeScreen(),
        1 => ScheduleScreen(uid: widget.user.uid, box: widget.schedule),
        2 => const CampusInfoScreen(),
        _ => ProfileScreen(
          user: widget.user,
          darkMode: widget.darkMode,
          changeTheme: widget.changeTheme,
        ),
      },
      bottomNavigationBar: useDrawer
          ? null
          : BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _tab,
              onTap: (index) => setState(() => _tab = index),
              items: [
                for (var index = 0; index < _labels.length; index++)
                  BottomNavigationBarItem(
                    icon: Icon(_icons[index]),
                    label: index == 2 ? 'Campus' : _labels[index],
                  ),
              ],
            ),
    );
  }
}
