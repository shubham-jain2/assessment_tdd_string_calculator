import 'package:flutter/material.dart';
import 'package:tdd_string_calculator/core/router/app_router.dart';
import 'package:tdd_string_calculator/core/theme/app_theme.dart';
import 'package:tdd_string_calculator/di/injection_container.dart';
import 'package:tdd_string_calculator/presentation/screens/items_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependencies
  await initDependencies();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Challenge App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: const ItemsScreen(),
    );
  }
}
