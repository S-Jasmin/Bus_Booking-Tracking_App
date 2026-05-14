import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_page.dart';
import 'adminscreen/admin_auth.dart';
import 'adminscreen/admin_signin.dart';
import 'adminscreen/admin_signup.dart';
import 'screens/user_auth.dart';
import 'screens/user_signin.dart';
import 'screens/user_signup.dart';
import 'screens/where_is_my_bus.dart';
import 'screens/manager_home_page.dart';
import 'screens/manager_profile_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCqcj2NLBwQphp585yVnEDDawNgF2dhttU",
        appId: "1:150828697687:android:48655fdb128aec818cbb12",
        messagingSenderId: "150828697687",
        projectId: "bus-app-90c06",
        databaseURL: "https://bus-app-90c06-default-rtdb.firebaseio.com/",
      ),
    );
    debugPrint("Firebase initialized successfully");
  } catch (e) {
    debugPrint("Firebase initialization error: $e");
  }
  runApp(const BlueBusApp());
}

class BlueBusApp extends StatelessWidget {
  const BlueBusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blue Bus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF000842),
          primary: const Color(0xFF000842),
          secondary: const Color(0xFF7367F0),
          surface: Colors.white,
          background: const Color(0xFFF8F7FA),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF000842),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF7367F0), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomePage(),

        // User routes
        '/user_auth': (context) => const UserAuthPage(),
        '/user_signin': (context) => const UserSignIn(),
        '/user_signup': (context) => const UserSignUp(),

        // Admin routes
        '/admin_auth': (context) => const AdminAuthPage(),
        '/admin_signin': (context) => const AdminSignInPage(),
        '/admin_signup': (context) => const AdminSignUpPage(),

        // Manager routes
        '/where_is_my_bus': (context) => const WhereIsMyBusPage(userEmail: '', userName: '', userPhone: '', userId: 0, ),
        '/manager_home': (context) => const ManagerHomePage(),
        '/manager_profile': (context) => const ManagerProfilePage(),
      },
    );
  }
}
