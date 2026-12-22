import 'package:flutter/material.dart';

/// Asks what to call a saved calculation. Null if the user cancels.
Future<String?> askForName(
  BuildContext context, {
  required String suggestion,
}) => showDialog<String>(
  context: context,
  builder: (context) => _SaveDialog(suggestion: suggestion),
);

class _SaveDialog extends StatefulWidget {
  const _SaveDialog({required this.suggestion});

  final String suggestion;

  @override
  State<_SaveDialog> createState() => _SaveDialogState();
}

class _SaveDialogState extends State<_SaveDialog> {
  late final _name = TextEditingController(text: widget.suggestion)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.suggestion.length,
    );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    Navigator.of(context).pop(name.isEmpty ? widget.suggestion : name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    // On a phone held sideways the keyboard leaves very little room.
    scrollable: true,
    title: const Text('Save this calculation'),
    content: TextField(
      controller: _name,
      autofocus: true,
      maxLength: 60,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(labelText: 'Name'),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _done, child: const Text('Save')),
    ],
  );
}
