import 'package:alignme/pages/splash_page.dart';
import 'package:alignme/theme_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
// import 'pages/splash_page.dart'; // لو بدك Splash نربطها لاحقًا

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseMessaging.instance.requestPermission();
/*
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Foreground message received');
  });

 */

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const AlignMeApp(),
    ),
  );
}

class AlignMeApp extends StatelessWidget {
  const AlignMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'AlignMe',
      debugShowCheckedModeBanner: false,

      // ✅ الربط مع ThemeProvider
      themeMode: themeProvider.themeMode,

      // 🌞 Light Theme
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8FBFF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B9C9C),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8FBFF),
          elevation: 0,
          foregroundColor: Colors.black,
        ),
        useMaterial3: true,
      ),

      // 🌙 Dark Theme
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B9C9C),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          elevation: 0,
        ),
        useMaterial3: true,
      ),

      home: const SplashScreen(),
    );
  }
}
