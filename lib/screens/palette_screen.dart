import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'saved_screen.dart';
import 'gradient_screen.dart';
import 'image_palette_screen.dart'; // ✅ NEW IMPORT

class PaletteScreen extends StatefulWidget {
  @override
  _PaletteScreenState createState() => _PaletteScreenState();
}

class _PaletteScreenState extends State<PaletteScreen> {
  List<Color> colors = [];
  List<bool> locked = [];
  List<List<Color>> savedPalettes = [];

  @override
  void initState() {
    super.initState();
    generatePalette(firstTime: true);
  }

  void generatePalette({bool firstTime = false}) {
    final random = Random();

    setState(() {
      if (firstTime) {
        colors = List.generate(
          5,
          (_) => Color.fromARGB(
            255,
            random.nextInt(256),
            random.nextInt(256),
            random.nextInt(256),
          ),
        );
        locked = List.generate(5, (_) => false);
      } else {
        for (int i = 0; i < colors.length; i++) {
          if (!locked[i]) {
            colors[i] = Color.fromARGB(
              255,
              random.nextInt(256),
              random.nextInt(256),
              random.nextInt(256),
            );
          }
        }
      }
    });
  }

  String getHex(Color color) {
    return "#${color.value.toRadixString(16).substring(2).toUpperCase()}";
  }

  String getColorName(Color color) {
    int r = color.red;
    int g = color.green;
    int b = color.blue;

    if (r > 200 && g < 80 && b < 80) return "Red";
    if (g > 200 && r < 80 && b < 80) return "Green";
    if (b > 200 && r < 80 && g < 80) return "Blue";
    if (r > 200 && g > 200 && b < 100) return "Yellow";
    if (r > 200 && g > 100 && b < 80) return "Orange";
    if (r > 150 && b > 150 && g < 100) return "Purple";
    if (r < 80 && g < 80 && b < 80) return "Dark";
    if (r > 200 && g > 200 && b > 200) return "Light";

    return "Color";
  }

  Color getTextColor(Color bgColor) {
    return ThemeData.estimateBrightnessForColor(bgColor) == Brightness.dark
        ? Colors.white
        : Colors.black;
  }

  void copyColor(Color color) {
    final hex = getHex(color);
    Clipboard.setData(ClipboardData(text: hex));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Copied $hex")),
    );
  }

  void toggleLock(int index) {
    setState(() {
      locked[index] = !locked[index];
    });
  }

  bool isSaved() {
    return savedPalettes.any((palette) =>
        palette.map((c) => c.value).toList().toString() ==
        colors.map((c) => c.value).toList().toString());
  }

  void toggleSave() {
    setState(() {
      if (isSaved()) {
        savedPalettes.removeWhere((palette) =>
            palette.map((c) => c.value).toList().toString() ==
            colors.map((c) => c.value).toList().toString());
      } else {
        savedPalettes.add(List.from(colors));
      }
    });
  }

  void openSavedPalettes() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SavedScreen(savedPalettes: savedPalettes),
      ),
    );
  }

  void openGradientScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GradientScreen(),
      ),
    );
  }

  void openImageExtractor() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImagePaletteScreen(),
      ),
    );
  }

  // 🔥 ACTION BUTTON WIDGET
  Widget actionButton(IconData icon, String text, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 5),
          padding: EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20),
              SizedBox(height: 5),
              Text(text, style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool saved = isSaved();

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text("Colours"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
            onPressed: toggleSave,
          ),
          IconButton(
            icon: Icon(Icons.folder),
            onPressed: openSavedPalettes,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 20),

          // 🎨 PALETTE CARD
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                height: 400,
                child: Column(
                  children: List.generate(colors.length, (index) {
                    final color = colors[index];

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => copyColor(color),
                        child: Container(
                          color: color,
                          child: Stack(
                            children: [
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      getHex(color),
                                      style: TextStyle(
                                        color: getTextColor(color),
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      getColorName(color),
                                      style: TextStyle(
                                        color: getTextColor(color),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                right: 10,
                                top: 10,
                                child: IconButton(
                                  icon: Icon(
                                    locked[index]
                                        ? Icons.lock
                                        : Icons.lock_open,
                                    color: getTextColor(color),
                                  ),
                                  onPressed: () => toggleLock(index),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),

          SizedBox(height: 25),

          // 🔥 ACTION PANEL
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    actionButton(Icons.favorite, "Save", toggleSave),
                    actionButton(Icons.shuffle, "Random",
                        () => generatePalette()),
                    actionButton(Icons.gradient, "Gradient",
                        openGradientScreen),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    actionButton(Icons.image, "Extract",
                        openImageExtractor), // ✅ NEW BUTTON
                    actionButton(Icons.download, "Download", () {}),
                    actionButton(Icons.share, "Share", () {}),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }
}