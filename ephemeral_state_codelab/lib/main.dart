import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
      body: ListView.builder(
        itemCount: globalState.counters.length,
        itemBuilder: (context, index) {
          final counter = globalState.counters[index];
          return Dismissible(
            key: ValueKey(counter), // unique key for dismiss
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
                onRemove: () => globalState.removeCounter(index),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: globalState.addCounter,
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
      title: Text('Value: ${counter.value}'),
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
