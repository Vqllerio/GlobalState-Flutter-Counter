import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:app_state_manager/app_state_manager.dart';

void main() {
  runApp(
    // We give the app a global state so all parts can share data
    ChangeNotifierProvider(create: (_) => GlobalState(), child: MyApp()),
  );
}

/// Main app widget
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hide the debug banner
      title: 'Global State Counter',
      theme: ThemeData(primarySwatch: Colors.blue), // Blue theme
      home: CounterListScreen(), // Show the main screen
    );
  }
}

/// Screen showing all counters
class CounterListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Get access to the shared counters
    final globalState = Provider.of<GlobalState>(context);

    return Scaffold(
      appBar: AppBar(
        // Some type of "Header"
        title: const Text("List of Counters"),
        backgroundColor: const Color.fromARGB(255, 119, 0, 255),
      ),
      body: ReorderableListView.builder(
        itemCount: globalState.counters.length, // Number of counters
        onReorder: (oldIndex, newIndex) {
          // Change the order in the list when user drags
          globalState.reorderCounters(oldIndex, newIndex);
        },
        itemBuilder: (context, index) {
          final counter = globalState.counters[index];

          return Dismissible(
            key: ValueKey(counter),
            direction: DismissDirection.endToStart, // Swipe from right to left
            background: Container(
              color:
                  Colors.red, // Red background behind the widget while swiping
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => globalState.removeCounter(index),
            child: ChangeNotifierProvider.value(
              value: counter,
              child: CounterItem(
                key: ValueKey("item_$index"),
                onRemove: () => globalState.removeCounter(index),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Show a dialog to add a new counter
          final result = await showDialog<Map<String, dynamic>>(
            context: context,
            builder: (context) {
              String label = "";
              Color pickedColor = Colors.blue;

              return AlertDialog(
                title: const Text("New Counter"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Let the user type the counter name
                    TextField(
                      decoration: const InputDecoration(labelText: "Label"),
                      onChanged: (val) => label = val,
                    ),
                    const SizedBox(height: 10),
                    // Let the user pick a color
                    ElevatedButton(
                      onPressed: () async {
                        Color temp = pickedColor;
                        await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Pick a color"),
                            content: SingleChildScrollView(
                              child: BlockPicker(
                                pickerColor: pickedColor,
                                onColorChanged: (c) => temp = c,
                              ),
                            ),
                            actions: [
                              TextButton(
                                child: const Text("OK"),
                                onPressed: () {
                                  Navigator.pop(ctx); // Close color picker
                                  pickedColor = temp; // Save chosen color
                                },
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text("Pick Color"),
                    ),
                  ],
                ),
                actions: [
                  // Cancel button just closes the dialog
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Navigator.pop(context),
                  ),
                  // Add button creates a new counter
                  TextButton(
                    child: const Text("Add"),
                    onPressed: () {
                      if (label.isNotEmpty) {
                        Navigator.pop(context, {
                          "label": label,
                          "color": pickedColor,
                        });
                      }
                    },
                  ),
                ],
              );
            },
          );

          // If user added something, save it to the list
          if (result != null) {
            globalState.addCounter(
              label: result["label"],
              color: result["color"],
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// A single counter item in the list
class CounterItem extends StatelessWidget {
  final VoidCallback onRemove;

  /// onRemove is called when the user wants to delete this counter
  const CounterItem({required this.onRemove, super.key});

  @override
  Widget build(BuildContext context) {
    // Get the counter data
    final counter = Provider.of<CounterModel>(context);

    return ListTile(
      title: Text(
        counter.label, // Show the name
        style: TextStyle(
          color: counter.color, // Show chosen color
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text('Value: ${counter.value}'), // Show current value
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrease button
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: counter.decrement,
          ),
          // Increase button
          IconButton(icon: const Icon(Icons.add), onPressed: counter.increment),
          // Delete button
          IconButton(icon: const Icon(Icons.delete), onPressed: onRemove),
        ],
      ),
    );
  }
}
