import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Screen that displays consent agreement and handles user onboarding
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  // Use const constructor for better performance
  // Note: Advanced options available in newer versions, using simple constructor for compatibility
  static const _storage = FlutterSecureStorage();

  static const _anonymousIdKey = 'anonymous_user_id';
  static const _uuid = Uuid();

  bool _isProcessing = false;

  /// Handles user consent agreement and navigation
  Future<void> _handleConsentAgreement() async {
    if (_isProcessing) return; // Prevent double-tap

    setState(() {
      _isProcessing = true;
    });

    try {
      await _ensureAnonymousIdExists();

      if (mounted) {
        await Navigator.of(context).pushReplacementNamed('/hub');
      }
    } catch (error) {
      if (mounted) {
        _showErrorDialog('Failed to proceed. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  /// Generates and stores anonymous ID if it doesn't exist
  Future<void> _ensureAnonymousIdExists() async {
    final existingId = await _storage.read(key: _anonymousIdKey);

    if (existingId == null || existingId.isEmpty) {
      // Create UUID instance inside method for compatibility with older versions
      const uuid = Uuid();
      final newId = uuid.v4();
      await _storage.write(key: _anonymousIdKey, value: newId);
    }
  }

  /// Shows error dialog to user
  void _showErrorDialog(String message) {
    showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Error'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // App logo or icon could go here
              const Icon(Icons.people_outline, size: 80, color: Colors.blue),
              const SizedBox(height: 32),

              // Main consent text
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(
                        'Connect with Kindness',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "A stranger's random compliment always makes our day. "
                        "What if you could have it every day?\n\n"
                        "We have enough judgment in real life. To make new "
                        "connections here, we must promise to be kind and respectful.\n\n"
                        "If you agree, your next connection might be one for life!",
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(height: 1.5),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Agreement button
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : _handleConsentAgreement,
                icon:
                    _isProcessing
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.handshake),
                label: Text(
                  _isProcessing ? 'Processing...' : 'I Agree and Promise',
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Privacy note
              Text(
                'Your privacy is protected. We only store an anonymous ID '
                'to ensure a safe experience.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
