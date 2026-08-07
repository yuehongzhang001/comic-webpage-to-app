import 'package:flutter/material.dart';

import 'app_router.dart';

class WebToAppApp extends StatelessWidget {
  const WebToAppApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '漫画阅读器',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
      routerConfig: appRouter,
    );
  }
}
