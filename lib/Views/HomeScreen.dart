import 'package:flutter/material.dart';
import 'package:vpn_app/Constant.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primarycolor,
      body: const Center(
        child: Text(
          'Home Screen',
          style: boldStyle,
        ),
      ),
    );
  }
}
