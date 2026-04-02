// main.dart — Smart Waste Management (Web demo mode)
// No Firebase — uses in-memory AppDataProvider
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_data_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/add_waste_screen.dart';
import 'screens/map_screen.dart';
import 'screens/admin_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartWasteApp());
}

class SmartWasteApp extends StatelessWidget {
  const SmartWasteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppDataProvider(),
      child: MaterialApp(
        title: 'Smart Waste Management',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        ),
        home: const _AuthGate(),
        routes: {
          '/add-waste': (_) => const AddWasteScreen(),
          '/map': (_) => const MapScreen(),
          '/admin': (_) => const AdminScreen(),
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();
  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AppDataProvider>().isLoggedIn;
    return loggedIn ? const MainShell() : const LoginScreen();
  }
}
