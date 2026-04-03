import 'package:financo/login.dart';
import 'package:flutter/material.dart';

// THEME NOTIFIER 

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. ValueListenableBuilder se app ko wrap kiya
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          
          themeMode: currentMode, 

            //  LIGHT MODE SETTINGS
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: const Color.fromARGB(255, 233, 6, 157), // Tumhara Original Pink
            scaffoldBackgroundColor: Colors.grey.shade100,
            appBarTheme: const AppBarTheme(
              backgroundColor: Color.fromARGB(255, 233, 6, 157),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            cardColor: Colors.white,
            colorScheme: ColorScheme.light(
              primary: const Color.fromARGB(255, 233, 6, 157),
              secondary: Colors.purpleAccent,
              surface: Colors.white,
            ),
          ),


          //  DARK MODE SETTINGS 

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: const Color(0xFFFF007F), // Neon Pink for Dark Mode
            scaffoldBackgroundColor: const Color(0xFF121212), // Deep Dark Background
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF121212),
              foregroundColor: Color(0xFFFF007F), // Pink text on dark appbar
              elevation: 0,
            ),
            cardColor: const Color(0xFF1E1E1E), 
            colorScheme: ColorScheme.dark(
              primary: const Color(0xFFFF007F),
              secondary: Colors.purpleAccent,
              surface: const Color(0xFF1E1E1E),
            ),
            // Text colors auto adjust ho jayenge
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  _navigateToLogin() async {
   
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) {
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 233, 6, 157), 
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. Icon Animation (Fade in + Slide up)
            TweenAnimationBuilder(
              duration: const Duration(milliseconds: 900),
              tween: Tween<double>(begin: 0, end: 1),
              curve: Curves.easeOutQuad,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - value)), 
                    child: child,
                  ),
                );
              },
              child: const Icon(Icons.account_balance_wallet, size: 80, color: Colors.white),
            ),
            
            const SizedBox(height: 20),
            
           
            TweenAnimationBuilder(
              duration: const Duration(milliseconds: 1200),
              tween: Tween<double>(begin: 0, end: 1),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Opacity(
                  
                    opacity: value.clamp(0.0, 1.0), 
                    child: child,
                  ),
                );
              },
              child: const Text(
                'FinanCo',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}