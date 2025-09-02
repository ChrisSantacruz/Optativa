import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  final StreamController<List<Map<String, dynamic>>> _streamController = StreamController();
  final String apiUrl = 'https://pokeapi.co/api/v2/pokemon?limit=151';

  Future<void> fetchPokemonList() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List results = data['results'];
        // Fetch details for each Pokémon to get the image
        List<Map<String, dynamic>> pokemons = [];
        for (var p in results) {
          final pokeResponse = await http.get(Uri.parse(p['url']));
          if (pokeResponse.statusCode == 200) {
            final pokeData = jsonDecode(pokeResponse.body);
            pokemons.add({
              'name': p['name'],
              'sprite': pokeData['sprites']['front_default']
            });
          } else {
            pokemons.add({'name': p['name'], 'sprite': null});
          }
        }
        _streamController.add(pokemons);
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
    fetchPokemonList();
  }

  @override
  void dispose() {
    _streamController.close();
    super.dispose();
  }

  void showRandomPokemon(List<Map<String, dynamic>> pokemons) {
    final random = (pokemons..shuffle()).first;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pokémon al azar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (random['sprite'] != null)
              Image.network(random['sprite'], height: 80),
            Text(random['name']),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Cerrar'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lista de Pokémon (Kanto)')),
      body: Center(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _streamController.stream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else if (snapshot.hasData) {
              final pokemons = snapshot.data!;
              return Column(
                children: [
                  ElevatedButton(
                    onPressed: () => showRandomPokemon(pokemons),
                    child: Text('Mostrar Pokémon al azar'),
                  ),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.8,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      padding: EdgeInsets.all(16),
                      itemCount: pokemons.length,
                      itemBuilder: (context, i) => Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        color: Colors.blue[50],
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final imageSize = constraints.maxHeight * 0.8;
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (pokemons[i]['sprite'] != null)
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.blue.withOpacity(0.1),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                    padding: EdgeInsets.all(8),
                                    child: Image.network(
                                      pokemons[i]['sprite'],
                                      height: imageSize,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                SizedBox(height: 8),
                                Text(
                                  pokemons[i]['name'][0].toUpperCase() + pokemons[i]['name'].substring(1),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.blue[900],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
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
