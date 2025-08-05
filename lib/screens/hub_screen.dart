import 'package:flutter/material.dart';

class HubScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Today's Connects")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ConnectCard(slot: "A"),
            SizedBox(height: 16),
            ConnectCard(slot: "B"),
          ],
        ),
      ),
    );
  }
}

class ConnectCard extends StatelessWidget {
  final String slot;
  const ConnectCard({required this.slot});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        height: 150,
        alignment: Alignment.center,
        child: Text("Chat Slot $slot – Day X placeholder"),
      ),
    );
  }
}
