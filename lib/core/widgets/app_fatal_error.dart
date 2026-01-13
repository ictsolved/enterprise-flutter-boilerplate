import 'package:flutter/material.dart';

class AppFatalError extends StatelessWidget {
  final String? title;
  final String? message;
  final String? buttonText;
  final VoidCallback? onPressed;
  final bool canPop;

  const AppFatalError({
    super.key,
    this.title,
    this.message,
    this.buttonText,
    this.onPressed,
    this.canPop = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                title ?? 'Fatal Error',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                message ?? 'Something went wrong! Please try again.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (canPop || onPressed != null)
                ElevatedButton(
                  onPressed: onPressed ?? () => Navigator.of(context).pop(),
                  child: Text(buttonText ?? 'Go Back'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
