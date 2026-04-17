import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'pokemon.dart';
import 'pokemon_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final collection = FirebaseFirestore.instance.collection('pokemons');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: collection.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final docId = docs[index].id;
              
              List<String> extractedTypes = [];
              if (data['types'] is List) {
                extractedTypes = List<String>.from(data['types']);
              } else if (data['type'] is String) {
                extractedTypes = [data['type']];
              } else if (data['typeIds'] is List && (data['typeIds'] as List).isNotEmpty) {
                extractedTypes = List<dynamic>.from(data['typeIds']).map((e) => 'Tipo $e').toList();
              }
              if (extractedTypes.isEmpty) {
                extractedTypes = ['Normal']; // Default or fallback
              }

              final pokemon = Pokemon(
                name: data['name'] ?? 'Desconhecido',
                spriteId: data['spriteId'] ?? 1,
                types: extractedTypes,
                level: data['level'] ?? 1,
                moves: [],
              );

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey,
                    backgroundImage: NetworkImage(pokemon.spriteUrl),
                  ),
                  title: Text(pokemon.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Nível ${pokemon.level} | Tipo: ${pokemon.types.join(", ")}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await collection.doc(docId).delete();
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PokemonScreen(pokemon: pokemon, docId: docId),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}