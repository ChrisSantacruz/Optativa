// import 'dart:html'; // Removed: web-only library, not for Flutter

import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'screens/counter_screen.dart';
import 'screens/notification_screen.dart';
// ...existing code...
import 'pokemon_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: false,
      ),
      home: MenuScreen(),
      routes: {
        '/counter': (context) => CounterScreen(),
        '/notification': (context) => NotificationScreen(),
        '/pokemon': (context) => PokemonScreen(),
        '/pokemon-list': (context) => PokemonListScreen(),
      },
    );
  }
}

// Pantalla que usa StreamController y Flutter vanilla para mostrar datos de Ditto desde la PokeAPI
class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final StreamController<Map<String, dynamic>> _streamController = StreamController();
  final String apiUrl = 'https://pokeapi.co/api/v2/pokemon/ditto';

  Future<void> fetchDitto() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        _streamController.add(data);
      } else {
        _streamController.addError('Error: ${response.statusCode}');
      }
    } catch (e) {
      _streamController.addError('Error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDitto();
  }

  @override
  void dispose() {
    _streamController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ditto Info (PokeAPI)')),
      body: Center(
        child: StreamBuilder<Map<String, dynamic>>(
          stream: _streamController.stream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else if (snapshot.hasData) {
              final data = snapshot.data!;
              final name = data['name'] ?? '';
              final id = data['id'] ?? '';
              final sprite = data['sprites']?['front_default'] ?? '';
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (sprite != '') Image.network(sprite, height: 100),
                  Text('Name: $name', style: TextStyle(fontSize: 22)),
                  Text('ID: $id', style: TextStyle(fontSize: 18)),
                ],
              );
            } else {
              return Text('No data');
            }
          },
        ),
      ),
    );
  }
}
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Menu'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/counter');
              },
              child: Text('Contador'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/notification');
              },
              child: Text('Notificaciones'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/pokemon');
              },
              child: Text('Ditto Info'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/pokemon-list');
              },
              child: Text('Lista de Pokémon'),
            ),
          ],
        ),
      ),
    );
  }
}
