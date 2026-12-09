import 'package:flutter/material.dart';

const scriptFont = 'DancingScript';
const textColor = Color(0xFF4A3B2A);
const titlePink = Color(0xFFC2185B);

TextStyle scriptStyle(
  double size, {
  Color color = textColor,
  FontWeight weight = FontWeight.normal,
}) =>
    TextStyle(
      fontFamily: scriptFont,
      fontSize: size,
      color: color,
      fontWeight: weight,
    );

const infoStyle = TextStyle(fontSize: 13, color: textColor);
const monthEmojis = [
  '⛄', '❄️', '🌱', '🌷', '🌸', '🍓',
  '🍦', '🌻', '🍎', '🎃', '🍂', '🎄',
];
