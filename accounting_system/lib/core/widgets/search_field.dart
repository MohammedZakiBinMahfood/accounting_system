import 'dart:async';
import 'package:flutter/material.dart';

class SearchField extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final Duration debounceDuration;
  final String? initialValue;
  final bool isLoading;
  final bool autofocus;

  const SearchField({
    super.key,
    this.hintText = 'بحث...',
    required this.onChanged,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.initialValue,
    this.isLoading = false,
    this.autofocus = false,
  });

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  Timer? _debounce;
  late final TextEditingController _controller;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Don't override if user is typing
    if (widget.initialValue != oldWidget.initialValue && !_isTyping) {
      if (_controller.text != widget.initialValue) {
        _controller.text = widget.initialValue ?? '';
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _isTyping = true;
    });
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(widget.debounceDuration, () {
      if (mounted) {
        setState(() {
          _isTyping = false;
        });
      }
      widget.onChanged(query.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: widget.isLoading
            ? const Padding(
                padding: EdgeInsets.all(12.0),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _controller.clear();
                      _onSearchChanged('');
                      setState(() {});
                    },
                  )
                : null,
      ),
      onChanged: (value) {
        setState(() {}); // Update suffix icon visibility
        _onSearchChanged(value);
      },
    );
  }
}
