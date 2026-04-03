import 'package:financo/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  final TextEditingController _pinController = TextEditingController(); // PIN clear karne ke liye
  String _pin = '';

  // Default demo PIN
  final String _correctPin = '0000';

  // Biometric Auth Logic
  Future<void> _authenticateWithBiometrics() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Scan your fingerprint to log into FinanCo',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true, 
        ),
      );
    } catch (e) {
      debugPrint("Auth Error: $e");
    }

    if (authenticated && mounted) {
     
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  void _verifyPin(String enteredPin) {
    if (enteredPin == _correctPin) {
     
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    } else {
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Incorrect PIN. Try again!"),
          backgroundColor: Colors.red,
        ),
      );
      _pinController.clear();
      setState(() {
        _pin = '';
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 233, 6, 157),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Welcome Back',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 12, 12, 12)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter PIN or use Fingerprint to continue',
                style: TextStyle(color: Color.fromARGB(255, 242, 238, 238)),
              ),
              const SizedBox(height: 50),

              // PIN Input Field
              TextFormField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 8),
                decoration: InputDecoration(
                  hintText: '****',
                  counterText: "", 
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() => _pin = value);
                  if (_pin.length == 4) {
                    _verifyPin(_pin); 
                  }
                },
              ),

              const SizedBox(height: 40),

              // Fingerprint Button
              GestureDetector(
                onTap: _authenticateWithBiometrics,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: const Color.fromARGB(255, 255, 251, 251),
                      child: const Icon(Icons.fingerprint, size: 40, color: Color.fromARGB(255, 64, 9, 228)),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Use Fingerprint',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}