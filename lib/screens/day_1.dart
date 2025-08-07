import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/gemma_service.dart';
import 'day_2.dart'; // Make sure the path is correct

class Day1Screen extends StatefulWidget {
  final String userId;

  const Day1Screen({super.key, required this.userId});

  @override
  State<Day1Screen> createState() => _Day1ScreenState();
}

class _Day1ScreenState extends State<Day1Screen> {
  final TextEditingController aboutMeController = TextEditingController();
  String selectedAnimal = 'Fox'; // Default if none selected
  bool _isLoading = false;

  Future<void> _saveAndSubmit() async {
    final aboutMe = aboutMeController.text.trim();

    if (aboutMe.isEmpty || selectedAnimal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter 'About Me' and select an animal."),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('aboutMe', aboutMe);
      await prefs.setString('spiritAnimal', selectedAnimal);

      final prompt =
          "I am represented by a $selectedAnimal. About me: $aboutMe";

      // 1. Send to Gemma
      await GemmaService.sendPromptToGemma(widget.userId, prompt);

      // 2. Poll for response
      String? response;
      for (int i = 0; i < 10; i++) {
        await Future.delayed(const Duration(seconds: 3));
        response = await GemmaService.fetchGemmaResponse(widget.userId);
        if (response != null && response.trim().isNotEmpty) break;
      }

      if (!mounted) return;

      if (response != null && response.trim().isNotEmpty) {
        await showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                title: const Text("Gemma's Response"),
                content: Text(response ?? ""), // Add null coalescing
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      // Use push instead of pushReplacement
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Day2Screen(userId: widget.userId),
                        ),
                      );
                    },
                    child: const Text("Continue to Day 2"),
                  ),
                ],
              ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No response from Gemma yet.")),
        );
      }
    } catch (e) {
      debugPrint("Error during Day 1 flow: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Something went wrong.")));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Day 1")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Select your spirit animal:"),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      value: selectedAnimal,
                      items:
                          ['Fox', 'Owl', 'Dolphin', 'Tiger', 'Butterfly']
                              .map(
                                (animal) => DropdownMenuItem(
                                  value: animal,
                                  child: Text(animal),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedAnimal = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text("About Me:"),
                    TextField(
                      controller: aboutMeController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText:
                            "E.g., I love nature and deep conversations...",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _saveAndSubmit,
                      child: const Text("Send to Gemma"),
                    ),
                  ],
                ),
      ),
    );
  }
}
