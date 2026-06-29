import 'dart:async';
import 'package:flutter/material.dart';

class PrimaryButton extends StatefulWidget {
  final FutureOr<void> Function()? onPressed;
  final String label;
  final IconData? icon;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.isLoading = false,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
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
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Text(widget.label);

    if (widget.icon != null && !loading) {
      return ElevatedButton.icon(
        onPressed: (loading || widget.onPressed == null) ? null : _handlePress,
        icon: Icon(widget.icon),
        label: content,
      );
    }
    return ElevatedButton(
      onPressed: (loading || widget.onPressed == null) ? null : _handlePress,
      child: content,
    );
  }
}
