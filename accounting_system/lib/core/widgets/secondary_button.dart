import 'dart:async';
import 'package:flutter/material.dart';

class SecondaryButton extends StatefulWidget {
  final FutureOr<void> Function()? onPressed;
  final String label;
  final IconData? icon;
  final bool isLoading;

  const SecondaryButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.isLoading = false,
  });

  @override
  State<SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<SecondaryButton> {
  bool _isInternalLoading = false;

  void _handlePress() async {
    if (widget.onPressed == null) return;
    
    setState(() => _isInternalLoading = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) {
        setState(() => _isInternalLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.isLoading || _isInternalLoading;

    final content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Theme.of(context).colorScheme.primary,
            ),
          )
        : Text(widget.label);

    if (widget.icon != null && !loading) {
      return OutlinedButton.icon(
        onPressed: (loading || widget.onPressed == null) ? null : _handlePress,
        icon: Icon(widget.icon),
        label: content,
      );
    }
    return OutlinedButton(
      onPressed: (loading || widget.onPressed == null) ? null : _handlePress,
      child: content,
    );
  }
}
