import 'package:flutter/material.dart';

class AlertTile extends StatelessWidget {
  final String binId;
  final String message;
  final String time;

  const AlertTile({
    super.key,
    required this.binId,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    // MODIFIED: The widget now returns an empty, zero-sized widget to effectively hide/remove the alert from the UI.
    return const SizedBox.shrink();

    /* Original implementation:
    return ListTile(
      leading: Icon(Icons.warning, color: Colors.red),
      title: Text("Bin $binId: $message"),
      subtitle: Text(time),
    );
    */
  }
}