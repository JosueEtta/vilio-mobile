import 'package:flutter/material.dart';

import 'core/config/app_config.dart';

class VilioApp extends StatelessWidget {
  const VilioApp({
    required this.config,
    super.key,
  });

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vilio',
      debugShowCheckedModeBanner: !config.isProduction,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: VilioHomePage(config: config),
    );
  }
}

class VilioHomePage extends StatefulWidget {
  const VilioHomePage({
    required this.config,
    super.key,
  });

  final AppConfig config;

  @override
  State<VilioHomePage> createState() => _VilioHomePageState();
}

class _VilioHomePageState extends State<VilioHomePage> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    final environmentLabel = widget.config.isProduction
        ? 'Production'
        : 'Development';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vilio'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Environment: $environmentLabel'),
            const SizedBox(height: 8),
            const Text('API base URL:'),
            Text(widget.config.apiBaseUrl),
            const SizedBox(height: 24),
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _counter++;
          });
        },
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
