import 'package:flutter/material.dart';

class CalculatorInput extends StatelessWidget {
  final String fromStop;
  final String toStop;
  final Function(String) onInput;
  final VoidCallback onClear;

  const CalculatorInput({
    super.key,
    required this.fromStop,
    required this.toStop,
    required this.onInput,
    required this.onClear,
  });

  Widget buildButton(String label, {VoidCallback? onPressed}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: onPressed,
          child: Text(label, style: const TextStyle(fontSize: 20)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Enter Stop',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Text('From: $fromStop', style: const TextStyle(fontSize: 18)),
            Text('To: $toStop', style: const TextStyle(fontSize: 18)),
          ],
        ),
        const SizedBox(height: 20),
        ...[
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['C', '0', '+'], // '+' replaces backspace
        ].map((row) {
          return Row(
            children:
                row.map((label) {
                  if (label == 'C') {
                    return buildButton(label, onPressed: onClear);
                  } else {
                    return buildButton(label, onPressed: () => onInput(label));
                  }
                }).toList(),
          );
        }).toList(),
      ],
    );
  }
}
