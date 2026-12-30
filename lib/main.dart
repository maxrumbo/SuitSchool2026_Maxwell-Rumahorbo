import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/user_provider.dart';
import 'ui/screens/first_screen.dart';

void main() {
  runApp(const SuitmediaApp());
}

class SuitmediaApp extends StatelessWidget {
  const SuitmediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<UserProvider>(
      create: (_) => UserProvider(),
      child: MaterialApp(
        title: 'Suitmedia Test',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const FirstScreen(),
      ),
    );
  }
}
