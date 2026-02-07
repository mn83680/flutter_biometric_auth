import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BiometricScreen(),
    );
  }
}

class BiometricScreen extends StatefulWidget {
  @override
  _BiometricScreenState createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen> {
  // كائن المكتبة
  final LocalAuthentication auth = LocalAuthentication();
  String _status = "غير مسجل للدخول";
  bool _isAuthenticating = false;

  // دالة التحقق من البصمة
  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      setState(() {
        _isAuthenticating = true;
        _status = "جاري التحقق...";
      });

      // 1. هل الجهاز يدعم البصمة؟
      bool canCheckBiometrics = await auth.canCheckBiometrics;
      bool isDeviceSupported = await auth.isDeviceSupported();

      if (!canCheckBiometrics || !isDeviceSupported) {
        setState(() {
          _status = "الجهاز لا يدعم البصمة!";
          _isAuthenticating = false;
        });
        return;
      }

      // 2. طلب البصمة
      authenticated = await auth.authenticate(
        localizedReason: 'الرجاء وضع بصمتك لتأكيد الدخول',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true, // أجبره على استخدام البصمة وليس الكود
        ),
      );

      setState(() {
        _isAuthenticating = false;
        _status = authenticated ? "تم الدخول بنجاح! ✅" : "فشل الدخول ❌";
      });
    } on PlatformException catch (e) {
      print(e);
      setState(() {
        _isAuthenticating = false;
        _status = "حدث خطأ: ${e.message}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Biometric Test")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _status,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _isAuthenticating ? null : _authenticate,
              icon: const Icon(Icons.fingerprint),
              label: const Text("دخول بالبصمة"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}