import 'package:flutter/material.dart';
import '../screens/company_code_screen.dart';

class LaneCabApp extends StatelessWidget {
  const LaneCabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LaneCab Driver',
      theme: ThemeData(useMaterial3: true),
      home: const CompanyCodeScreen(),
    );
  }
}

