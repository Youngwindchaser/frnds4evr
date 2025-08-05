import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'consent_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _storage = FlutterSecureStorage();
  String? _uuid;

  @override
  void initState() {
    super.initState();
    _checkUUID();
  }

  Future<void> _checkUUID() async {
    final storedUUID = await _storage.read(key: 'user_uuid');

    if (storedUUID == null) {
      // No UUID found, redirect to consent
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ConsentScreen()),
        );
      }
    } else {
      setState(() {
        _uuid = storedUUID;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('frnds4evr')),
      body: Center(
        child: _uuid == null
            ? const CircularProgressIndicator()
            : Text(
                'Welcome, user:\n$_uuid',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20),
              ),
      ),
    );
  }
}
