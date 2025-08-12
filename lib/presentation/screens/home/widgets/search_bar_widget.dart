import 'dart:async';
import 'package:flutter/material.dart';

class SearchBarWidget extends StatefulWidget {
  final Function(String query) onSearchChanged;
  final String? initialQuery;
  final String hintText;
  final Duration debounceDuration;

  const SearchBarWidget({
    super.key,
    required this.onSearchChanged,
    this.initialQuery,
    this.hintText = 'Pesquisar livros...',
    this.debounceDuration = const Duration(milliseconds: 700),
  });

  @override 
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final _textController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _textController.text = widget.initialQuery!;
    }
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(widget.debounceDuration, () {
      final query = _textController.text.trim();
      if (query.isNotEmpty) {
        widget.onSearchChanged(query);
      } else {
        widget.onSearchChanged('');
      }
    });
  }

  void _onSubmitted(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    final trimmedQuery = query.trim();
    widget.onSearchChanged(trimmedQuery);
  }

  void _clearSearch() {
    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: TextField(
        controller: _textController,
        autofocus: false,
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _textController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clearSearch,
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25.0),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0,
            horizontal: 20,
          ),
        ),
        onSubmitted: _onSubmitted,
        textInputAction: TextInputAction.search,
      ),
    );
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _debounce?.cancel();
    super.dispose();
  }
}
