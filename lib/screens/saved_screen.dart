import 'package:flutter/material.dart';

class SavedScreen extends StatefulWidget {
  final List<List<Color>> savedPalettes;

  SavedScreen({required this.savedPalettes});

  @override
  _SavedScreenState createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  String getHex(Color color) {
    return "#${color.value.toRadixString(16).substring(2).toUpperCase()}";
  }

  Color getTextColor(Color bgColor) {
    return ThemeData.estimateBrightnessForColor(bgColor) == Brightness.dark
        ? Colors.white
        : Colors.black;
  }

  void deletePalette(int index) {
    setState(() {
      widget.savedPalettes.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Deleted 🗑️")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Saved Palettes"),
      ),
      body: ListView.builder(
        itemCount: widget.savedPalettes.length,
        itemBuilder: (context, index) {
          final palette = widget.savedPalettes[index];

          return Card(
            margin: EdgeInsets.all(8),
            child: Column(
              children: [
                Row(
                  children: palette.map((color) {
                    return Expanded(
                      child: Container(
                        height: 60,
                        color: color,
                        child: Center(
                          child: Text(
                            getHex(color),
                            style: TextStyle(
                              color: getTextColor(color),
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deletePalette(index),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}