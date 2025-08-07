import 'package:flutter/material.dart';
import '../services/gemma_service.dart';

class Day2Screen extends StatefulWidget {
  final String userId;
  const Day2Screen({super.key, required this.userId});

  @override
  State<Day2Screen> createState() => _Day2ScreenState();
}

class _Day2ScreenState extends State<Day2Screen> {
  final TextEditingController _styleComplimentController =
      TextEditingController();
  bool _isLoading = false;
  String? _responseText = ''; // Make nullable

  Future<void> _submitToGemma() async {
    final prompt =
        "Compliment this person's style and confidence: ${_styleComplimentController.text.trim()}";

    setState(() => _isLoading = true);

    try {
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

      if (response != null && response.trim().isNotEmpty) {
        setState(() {
          _responseText = response;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("⚠️ No response from Gemma.")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Day 2 - Style Compliment")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "What do you like about the other person's style or confidence?",
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _styleComplimentController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Type your compliment here",
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitToGemma,
              child:
                  _isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Send to Gemma"),
            ),
            const SizedBox(height: 16),
            if (_responseText != null && _responseText!.isNotEmpty) ...[
              const Text("Gemma’s response:"),
              const SizedBox(height: 8),
              Text(_responseText!),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/day3'),
                child: const Text("Next → Day 3"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
