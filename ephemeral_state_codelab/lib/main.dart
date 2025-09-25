import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:app_state_manager/app_state_manager.dart';

void main() {
  runApp(ChangeNotifierProvider(create: (_) => GlobalState(), child: MyApp()));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Global State Counter',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: CounterListScreen(),
    );
  }
}

class CounterListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final globalState = Provider.of<GlobalState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("List of Counters"),
        backgroundColor: const Color.fromARGB(255, 119, 0, 255),
      ),
      body: ReorderableListView.builder(
        itemCount: globalState.counters.length,
        onReorder: (oldIndex, newIndex) {
          globalState.reorderCounters(oldIndex, newIndex);
        },
        itemBuilder: (context, index) {
          final counter = globalState.counters[index];
          return Dismissible(
            key: ValueKey(counter),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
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
                    TextField(
                      decoration: const InputDecoration(labelText: "Label"),
                      onChanged: (val) => label = val,
                    ),
                    const SizedBox(height: 10),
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
                                  Navigator.pop(ctx);
                                  pickedColor = temp;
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
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Navigator.pop(context),
                  ),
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

class CounterItem extends StatelessWidget {
  final VoidCallback onRemove;

  const CounterItem({required this.onRemove, super.key});

  @override
  Widget build(BuildContext context) {
    final counter = Provider.of<CounterModel>(context);

    return ListTile(
      title: Text(
        counter.label,
        style: TextStyle(color: counter.color, fontWeight: FontWeight.bold),
      ),
      subtitle: Text('Value: ${counter.value}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: counter.decrement,
          ),
          IconButton(icon: const Icon(Icons.add), onPressed: counter.increment),
          IconButton(icon: const Icon(Icons.delete), onPressed: onRemove),
        ],
      ),
    );
  }
}
