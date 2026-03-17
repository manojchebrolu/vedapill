import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vedapill1/provider/auth_provider.dart';
import 'package:vedapill1/provider/user_provider.dart';
import 'services/alarm_service.dart';
import 'utils/shared_prefs.dart';
import 'components/login_screen.dart';
import 'components/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AlarmService.init();
  runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: MyApp(),
      )
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget screen = const CircularProgressIndicator();

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final token = await Prefs.getToken();
    if(token!=null)
      {
        await context.read<AuthProvider>().getProfile();
      }
    setState(() {
      screen = token != null ? const HomeScreen() : const LoginPage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VedaPill',
      themeMode: ThemeMode.system, // 🌙 Auto dark/light
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
      ),
      home: Scaffold(body: Center(child: screen)),
    );
  }
}
