import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class ThemeColorScreen extends StatelessWidget {
  const ThemeColorScreen({super.key});

  final List<Color> colors = const [
    Colors.teal, Colors.blue, Colors.red, Colors.pink,
    Colors.purple, Colors.orange, Colors.green, Colors.indigo,
    Colors.brown, Colors.blueGrey, Colors.black, Colors.deepOrange,
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Màu chủ đề', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
        ),
        itemCount: colors.length,
        itemBuilder: (context, index) {
          final color = colors[index];
          return GestureDetector(
            onTap: () {
              themeProvider.updateTheme(color);
              Navigator.pop(context);
            },
            child: Container(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: themeProvider.primaryColor == color 
                      ? Colors.grey[800]! : Colors.transparent,
                  width: 3,
                ),
              ),
              child: themeProvider.primaryColor == color 
                  ? const Icon(Icons.check, color: Colors.white) : null,
            ),
          );
        },
      ),
    );
  }
}