import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'src/app/pages/home/home_controller.dart';
import 'src/app/pages/home/home_view.dart';
import 'src/app/utils/app_theme.dart';
import 'src/di/dependency_injector.dart';

void main() {
  setupInjector();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hacker News',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: HomeView(controller: GetIt.I<HomeController>()),
    );
  }
}
