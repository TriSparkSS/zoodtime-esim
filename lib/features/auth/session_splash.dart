import 'package:flutter/material.dart';

class SessionSplash extends StatelessWidget {
  const SessionSplash({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: const Center(
        child: Image(
          image: AssetImage('assets/images/app_logo.png'),
          width: 96,
          height: 96,
        ),
      ),
    );
  }
}
