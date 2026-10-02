import 'package:flutter/material.dart';
import 'package:vpn_app/Constant.dart';

class SimpleButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const SimpleButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 60,
        width: MediaQuery.of(context).size.width,
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              blue,
              gradientblue,
            ],
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: btnStyle,
          ),
        ),
      ),
    );
  }
}