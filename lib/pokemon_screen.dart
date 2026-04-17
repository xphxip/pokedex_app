import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'pokemon.dart';

class PokemonScreen extends StatefulWidget {
  final Pokemon pokemon;
  final String docId;

  const PokemonScreen({super.key, required this.pokemon, required this.docId});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  int _currentHp = 100;
  int _currentXp = 0;
  late int _level;

  final int _maxHp = 100;
  final int _maxXpForLevelUp = 100;

  @override
  void initState() {
    super.initState();
    _level = widget.pokemon.level;
  }

  void _attack() {
    setState(() {
      _currentHp = (_currentHp - 20).clamp(0, _maxHp);
      if (_currentHp > 0) {
        _currentXp += 10;
        _checkLevelUp();
      }
    });
  }

  void _usePotion() {
    setState(() {
      _currentHp = (_currentHp + 30).clamp(0, _maxHp);
    });
  }

  void _checkLevelUp() {
    if (_currentXp >= _maxXpForLevelUp) {
      _level++;
      _currentXp = 0; 
    }
  }

  Color _getHpColor(int hp) {
    if (hp <= 30) return Colors.red;
    if (hp <= 60) return Colors.yellow;
    return Colors.green;
  }

  Future<void> _endBattle() async {
    await FirebaseFirestore.instance
        .collection('pokemons')
        .doc(widget.docId)
        .update({'level': _level});
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      appBar: AppBar(
        title: Text(widget.pokemon.name),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.transparent,
                      backgroundImage: NetworkImage(widget.pokemon.spriteUrl),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.pokemon.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        Text('Nível: $_level', style: const TextStyle(fontSize: 18, color: Colors.grey)),
                        Text('Tipo: ${widget.pokemon.types.join(", ")}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_currentHp == 0)
              Text('${widget.pokemon.name} desmaiou!', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            _buildStatBar('HP', _currentHp.toDouble(), _maxHp.toDouble(), _getHpColor(_currentHp)),
            _buildStatBar('XP', _currentXp.toDouble(), _maxXpForLevelUp.toDouble(), Colors.blue),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _currentHp > 0 ? _attack : null,
                    icon: const Icon(Icons.flash_on),
                    label: const Text('Atacar'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _currentHp < _maxHp ? _usePotion : null,
                    icon: const Icon(Icons.healing),
                    label: const Text('Poção'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  ),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _endBattle,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.black, foregroundColor: Colors.white),
              child: const Text('ENCERRAR BATALHA'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBar(String label, double value, double maxValue, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 30, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
            child: LinearProgressIndicator(
              value: value / maxValue,
              backgroundColor: Colors.grey,
              color: color,
              minHeight: 15,
            ),
          ),
          const SizedBox(width: 10),
          Text('${value.toInt()}/${maxValue.toInt()}'),
        ],
      ),
    );
  }
}