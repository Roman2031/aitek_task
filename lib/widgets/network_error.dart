import 'package:flutter/material.dart';

class NetworkError extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const NetworkError({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              ElevatedButton(onPressed: onRetry, child: const Text('Retry'))
            ]
          ],
        ),
      ),
    );
  }
}
