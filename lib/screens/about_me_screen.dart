import 'package:flutter/material.dart';
import 'package:frnds4evr/home_screen.dart'; // ✅ CORRECT

class AboutMeScreen extends StatefulWidget {
  const AboutMeScreen({Key? key}) : super(key: key);

  @override
  State<AboutMeScreen> createState() => _AboutMeScreenState();
}

class _AboutMeScreenState extends State<AboutMeScreen> {
  String? _selectedAnimal;
  final TextEditingController _aboutMeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Me')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Profile Circle with Dropdown
            Stack(
              alignment: Alignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: _selectedAnimal != null
                      ? AssetImage('assets/images/${_selectedAnimal?.toLowerCase()}.jpeg')
                      : null,
                  child: _selectedAnimal == null
                      ? const Icon(Icons.person, size: 50, color: Colors.grey)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  child: DropdownButton<String>(
                    value: _selectedAnimal,
                    hint: const Text("Choose your spirit animal"),
                    items: const [
                      DropdownMenuItem(value: "Bunny", child: Text("🐰 Bunny")),
                      DropdownMenuItem(value: "Fox", child: Text("🦊 Fox")),
                    ],
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedAnimal = newValue;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // About Me TextField
            TextField(
              controller: _aboutMeController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Write about yourself...',
              ),
              maxLines: 4,
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                // Navigate to HomeScreen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                );
              },
              child: const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}
