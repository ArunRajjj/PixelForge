import 'package:flutter/material.dart';
import 'features/editor/screens/image_editor_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // themeMode: ThemeMode.dark,
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: ThemeMode.dark,

      debugShowCheckedModeBanner: false,

      title: 'PixelForge',

      home: const ImageEditorScreen() // **this is the imageEditorFile...
    );
  }
}
