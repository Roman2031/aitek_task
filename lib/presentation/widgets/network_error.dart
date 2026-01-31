import 'package:flutter/material.dart';

class NetworkError extends StatefulWidget {
  final String message;
  final VoidCallback? onRetry;

  const NetworkError({super.key, required this.message, this.onRetry});

  @override
  State<NetworkError> createState() => _NetworkErrorState();
}

class _NetworkErrorState extends State<NetworkError> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          widget.message,
          style: const TextStyle(color: Colors.red),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
