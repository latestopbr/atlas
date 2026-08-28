import 'package:atlas/app/router.dart';
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

class AtlasApp extends StatelessWidget {
  const AtlasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Atlas',
      debugShowCheckedModeBanner: false,
      theme: const AtlasThemeBuilder().light(),
      darkTheme: const AtlasThemeBuilder().dark(),
      routerConfig: appRouter,
    );
  }
}
