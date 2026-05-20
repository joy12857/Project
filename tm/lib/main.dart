import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/login_page.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://yxqnriejjmwllmfbklml.supabase.co',

    anonKey:
        'sb_publishable_XFm37IYSUfvDhxqEOXLOJg_oZ52uFTb',
  );

  runApp(const TM());
}

class TM extends StatelessWidget {
  const TM({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),

      home: const LoginPage(),
    );
  }
}