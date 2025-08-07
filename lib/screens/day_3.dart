import 'package:flutter/material.dart';
import '../services/gemma_service.dart';

class Day3Screen extends StatefulWidget {
  final String userId;
  const Day3Screen({super.key, required this.userId});

  @override
  State<Day3Screen> createState() => _Day3ScreenState();
}

class _Day3ScreenState extends State<Day3Screen> {
  final storyController = TextEditingController();
  bool _isLoading = false;
  String? _responseText;

  Future<void> _submitToGemma() async {
    final story = storyController.text.trim();
    if (story.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final prompt = "Share a kind story: $story"; // Add the prompt definition
      // First send the prompt
      final sent = await GemmaService.sendPromptToGemma(widget.userId, prompt);
      if (!sent) throw Exception('Failed to send prompt');

      // Then poll for response
      String? response;
      for (int i = 0; i < 10; i++) {
        await Future.delayed(const Duration(seconds: 3));
        response = await GemmaService.fetchGemmaResponse(widget.userId);
        if (response != null && response.trim().isNotEmpty) break;
      }

      if (!mounted) return;

      setState(() {
        _responseText = response;
      });
    } catch (e) {
      debugPrint("Gemma error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Something went wrong 😓")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    storyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Day 3 - A Kind Story")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              "Share a time when a stranger’s kindness made a difference in your life.",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: storyController,
              maxLines: 6,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Your story...",
              ),
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                  onPressed: _submitToGemma,
                  child: const Text("Send to Gemma"),
                ),
            const SizedBox(height: 30),
            if (_responseText != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "🌟 Gemma's Response:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(_responseText!),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
