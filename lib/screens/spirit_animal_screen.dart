import 'package:flutter/material.dart';

class SpiritAnimalScreen extends StatefulWidget {
  final VoidCallback onNext;

  const SpiritAnimalScreen({super.key, required this.onNext});

  @override
  State<SpiritAnimalScreen> createState() => _SpiritAnimalScreenState();
}

class _SpiritAnimalScreenState extends State<SpiritAnimalScreen> {
  String? selectedAnimal;

  void selectAnimal(String animal) {
    setState(() {
      selectedAnimal = animal;
    });
  }

  Widget animalOption({
    required String label,
    required String assetPath,
    required String value,
  }) {
    final isSelected = selectedAnimal == value;
    return GestureDetector(
      onTap: () => selectAnimal(value),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: isSelected ? Colors.pink : Colors.grey),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Image.asset(assetPath, height: 100),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your Spirit Animal')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Pick a companion to walk with you for the next 5 days 🐾',
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                animalOption(
                  label: 'Optimist Bunny',
                  assetPath: 'assets/bunny.jpg',
                  value: 'bunny',
                ),
                animalOption(
                  label: 'Chill Fox',
                  assetPath: 'assets/fox.jpg',
                  value: 'fox',
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: selectedAnimal != null ? widget.onNext : null,
              child: const Text('Next'),
            ),
          ],
        ),
      ),
    );
  }
}
