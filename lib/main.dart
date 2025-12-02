import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/auth/login_screen.dart';
import 'screens/equipment_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LoanMedia',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // Sistema de autenticación - CORREGIDO
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Mientras verifica el estado de autenticación
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          
          // Si el usuario está autenticado
          if (snapshot.hasData && snapshot.data != null) {
            return const EquipmentListScreen();
          }
          
          // Si no está autenticado - SIN CONST
          return LoginScreen();
        },
      ),
      // Rutas nombradas (opcional) - SIN CONST
      routes: {
        '/home': (context) => const EquipmentListScreen(),
        '/login': (context) => LoginScreen(), // Sin const
      },
    );
  }
}