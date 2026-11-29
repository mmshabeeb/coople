import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';

/// Database functions raise plain-English messages; show them as they are.
void showError(BuildContext context, Object e) {
  final msg = switch (e) {
    PostgrestException(:final message) => message,
    AuthException(:final message) => message,
    _ => 'Something went wrong. Please try again.',
  };
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

class SeatDots extends StatelessWidget {
  const SeatDots({super.key, required this.label, required this.taken, required this.size, required this.color});
  final String label;
  final int taken, size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final open = size - taken;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: C.surfaceLow, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 11, color: C.muted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(spacing: 4, runSpacing: 4, children: [
          for (var i = 0; i < size; i++)
            Container(
              width: 18, height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < taken ? C.muted : null,
                border: i < taken ? null : Border.all(color: color, width: 2),
              ),
            ),
        ]),
        const SizedBox(height: 6),
        Text(open == 0 ? 'Full' : '$open seat${open == 1 ? '' : 's'} open',
            style: const TextStyle(fontSize: 12, color: C.text)),
      ]),
    );
  }
}
