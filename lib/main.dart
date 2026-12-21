import 'package:flutter/material.dart';

import 'theme/korsan_temasi.dart';
import 'ui/screens/oyun_ekrani.dart';

void main() {
  runApp(const KorsanHazinesiApp());
}

/// Korsan Hazinesi (200 Bölümlük Stratejik Sandık Oyunu) kök uygulaması.
class KorsanHazinesiApp extends StatelessWidget {
  const KorsanHazinesiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Korsan Hazinesi',
      debugShowCheckedModeBanner: false,
      theme: PirateTheme.build(),
      home: const GameScreen(),
    );
  }
}
