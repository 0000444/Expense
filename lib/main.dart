import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitle20/page/HomePage.dart';
import 'package:untitle20/page/splash.dart';
import 'package:untitle20/theme/theme_provider.dart';
import 'db_helper/local/dbhelper_expense.dart';
import 'log_in/login.dart';



/// First entry point of our application
void main() async{

  /// this for the firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  /// Now add the shared preference to hold the user photo


  /// Initializes Firebase set
  runApp(
    MultiProvider(

      /// This is for the multi-providers
      providers: [
        ChangeNotifierProvider(
          create: (_) => DbHelperExpense.getInstance, // Singleton instance
        ),

        /// Add ThemeProvider here
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);


    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker Daily',
      theme: themeProvider.themeData,
      // theme: ThemeData(
      //   primarySwatch: Colors.indigo,
      //   scaffoldBackgroundColor: Colors.grey[100],
      //   textTheme: GoogleFonts.poppinsTextTheme(),
      //   appBarTheme: const AppBarTheme(
      //     backgroundColor: Colors.indigo,
      //     foregroundColor: Colors.white,
      //     elevation: 3,
      //     centerTitle: true,
      //     titleTextStyle: TextStyle(
      //       fontSize: 20,
      //       fontWeight: FontWeight.bold,
      //       color: Colors.white,
      //     ),
      //   ),
      //   floatingActionButtonTheme: const FloatingActionButtonThemeData(
      //     backgroundColor: Colors.indigo,
      //     foregroundColor: Colors.white,
      //     elevation: 4,
      //     shape: CircleBorder(),
      //   ),
      //   inputDecorationTheme: InputDecorationTheme(
      //     filled: true,
      //     fillColor: Colors.indigo.shade50.withOpacity(0.3),
      //     border: OutlineInputBorder(
      //       borderRadius: BorderRadius.circular(12),
      //       borderSide: BorderSide.none,
      //     ),
      //     hintStyle: TextStyle(color: Colors.grey.shade500),
      //     labelStyle: TextStyle(color: Colors.indigo.shade700),
      //   ),
      // ),
      home: const SplashScreen(),
    );
  }
}

/// AuthWrapper → checks if user is logged in
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasData) {
          return  HomePage(); // ✅ logged in → go to expenses
        } else {
          return const LoginPage(); // ❌ not logged in → show login
        }
      },
    );
  }
}