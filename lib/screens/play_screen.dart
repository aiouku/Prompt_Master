import 'package:flutter/material.dart';

class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Now Playing'),
      ),
      body: const Center(
        child: Text(
          'プレー画面',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
