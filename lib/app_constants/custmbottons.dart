import 'package:flutter/material.dart';

class CustomButtons extends StatelessWidget{

  final VoidCallback onPressed;
  final Widget child;
  Widget? mWidget;

  CustomButtons({required this.onPressed, required this.child, this.mWidget});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: onPressed, child: mWidget ?? child);
  }
}

