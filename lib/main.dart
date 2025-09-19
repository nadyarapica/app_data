import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/splash_page.dart';
import 'widgets/connectivity_guard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://brwqaotmcgupvzjcgwqe.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJyd3Fhb3RtY2d1cHZ6amNnd3FlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc5OTE3NDgsImV4cCI6MjA3MzU2Nzc0OH0.gCunpiPWp5kgBv3GMgePtMKNfZvgNoPJxbXcWCeoYa4',
  );

  runApp(const IdentitasApp());
}

class IdentitasApp extends StatelessWidget {
  const IdentitasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Identitas App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const ConnectivityGuard(child: SplashScreen()),
    );
  }
}
