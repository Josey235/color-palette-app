import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/services.dart';

class GradientScreen extends StatefulWidget {
  @override
  _GradientScreenState createState() => _GradientScreenState();
}

class _GradientScreenState extends State<GradientScreen> {
  List<Color> colors = [];

  int colorCount = 3;
  String direction = "right";

  List<Map<String, dynamic>> savedGradients = [];

  @override
  void initState() {
    super.initState();
    generateGradient();
  }

  void generateGradient() {
    final random = Random();

    setState(() {
      colors = List.generate(
        colorCount,
        (_) => Color.fromARGB(
          255,
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
        ),
      );
    });
  }

  String getHex(Color color) {
    return "#${color.value.toRadixString(16).substring(2).toUpperCase()}";
  }

  Alignment getBegin() {
    switch (direction) {
      case "bottom":
        return Alignment.topCenter;
      case "diagonal":
        return Alignment.topLeft;
      default:
        return Alignment.centerLeft;
    }
  }

  Alignment getEnd() {
    switch (direction) {
      case "bottom":
        return Alignment.bottomCenter;
      case "diagonal":
        return Alignment.bottomRight;
      default:
        return Alignment.centerRight;
    }
  }

  String getGradientCode() {
    final hexColors = colors.map((c) => getHex(c)).join(", ");

    String dir;
    if (direction == "bottom") {
      dir = "to bottom";
    } else if (direction == "diagonal") {
      dir = "to bottom right";
    } else {
      dir = "to right";
    }

    return "linear-gradient($dir, $hexColors)";
  }

  void copyGradient() {
    Clipboard.setData(ClipboardData(text: getGradientCode()));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Copied Gradient 📋")),
    );
  }

  // ❤️ CHECK SAVED
  bool isSaved() {
    return savedGradients.any((g) =>
        g['direction'] == direction &&
        g['colors'].toString() == colors.toString());
  }

  // ❤️ TOGGLE SAVE
  void toggleSave() {
    setState(() {
      if (isSaved()) {
        savedGradients.removeWhere((g) =>
            g['direction'] == direction &&
            g['colors'].toString() == colors.toString());

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Removed ❌")),
        );
      } else {
        savedGradients.add({
          'colors': List.from(colors),
          'direction': direction,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Saved ❤️")),
        );
      }
    });
  }

  void openSaved() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SavedGradientScreen(savedGradients: savedGradients),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool saved = isSaved();

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text("Gradient"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
            onPressed: toggleSave,
          ),
          IconButton(
            icon: Icon(Icons.folder),
            onPressed: openSaved,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 20),

          // 🌈 CARD
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: copyGradient,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 300,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colors,
                      begin: getBegin(),
                      end: getEnd(),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      getGradientCode(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 20),

          // 🎛 CONTROLS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              DropdownButton<int>(
                value: colorCount,
                items: [2, 3, 4]
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text("$e colors")))
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    colorCount = v!;
                    generateGradient();
                  });
                },
              ),
              DropdownButton<String>(
                value: direction,
                items: [
                  DropdownMenuItem(value: "right", child: Text("→")),
                  DropdownMenuItem(value: "bottom", child: Text("↓")),
                  DropdownMenuItem(value: "diagonal", child: Text("↘")),
                ],
                onChanged: (v) {
                  setState(() {
                    direction = v!;
                  });
                },
              ),
            ],
          ),

          SizedBox(height: 20),

          // 🎲 BUTTONS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: generateGradient,
                icon: Icon(Icons.shuffle),
                label: Text("Random"),
              ),
              ElevatedButton.icon(
                onPressed: copyGradient,
                icon: Icon(Icons.copy),
                label: Text("Copy"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// 📂 SAVED SCREEN
class SavedGradientScreen extends StatefulWidget {
  final List<Map<String, dynamic>> savedGradients;

  SavedGradientScreen({required this.savedGradients});

  @override
  _SavedGradientScreenState createState() => _SavedGradientScreenState();
}

class _SavedGradientScreenState extends State<SavedGradientScreen> {
  void delete(int index) {
    setState(() {
      widget.savedGradients.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Saved Gradients")),
      body: ListView.builder(
        itemCount: widget.savedGradients.length,
        itemBuilder: (context, index) {
          final g = widget.savedGradients[index];

          return Card(
            margin: EdgeInsets.all(10),
            child: Column(
              children: [
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: List<Color>.from(g['colors']),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => delete(index),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}