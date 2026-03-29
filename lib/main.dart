import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:muhtasham_food/ui/role/admin/pages/AdminPage.dart';
import 'package:muhtasham_food/ui/role/login/LoginPage.dart';
import 'package:muhtasham_food/ui/role/super_admin/page/HomePages.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(  // Faqat Riverpod
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Muhtasham Food',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/super_admin': (context) => const SuperAdminPage(),
        '/admin': (context) => const AdminHome(),
      },
    );
  }
}