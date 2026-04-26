import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:palette_generator/palette_generator.dart';
import 'package:flutter/services.dart';

class ImagePaletteScreen extends StatefulWidget {
  @override
  _ImagePaletteScreenState createState() => _ImagePaletteScreenState();
}

class _ImagePaletteScreenState extends State<ImagePaletteScreen> {
  File? image;
  List<Color> extractedColors = [];

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (picked != null) {
      final file = File(picked.path);

      setState(() {
        image = file;
      });

      extractColors(file);
    }
  }

  Future<void> extractColors(File file) async {
    final palette = await PaletteGenerator.fromImageProvider(
      FileImage(file),
      size: Size(200, 200),
      maximumColorCount: 5,
    );

    setState(() {
      extractedColors = palette.colors.toList();
    });
  }

  String getHex(Color color) {
    return "#${color.value.toRadixString(16).substring(2).toUpperCase()}";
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text("Extract Colors"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(height: 20),

          // 📷 IMAGE PREVIEW
          image != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(image!, height: 180),
                  ),
                )
              : Text("Pick an image"),

          SizedBox(height: 20),

          // 🎨 PALETTE CARD
          extractedColors.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      height: 300,
                      child: Column(
                        children:
                            extractedColors.map((color) {
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => copyColor(color),
                              child: Container(
                                color: color,
                                child: Center(
                                  child: Text(
                                    getHex(color),
                                    style: TextStyle(
                                      color: getTextColor(color),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                )
              : Container(),

          Spacer(),

          // 🔘 PICK BUTTON
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: pickImage,
              icon: Icon(Icons.image),
              label: Text("Pick Image"),
            ),
          ),
        ],
      ),
    );
  }
}