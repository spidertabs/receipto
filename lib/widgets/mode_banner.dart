import 'package:flutter/material.dart';
import '../models/receipt.dart';

class ModeBanner extends StatelessWidget {
  final ReceiptMode mode;
  final ValueChanged<ReceiptMode> onChanged;

  const ModeBanner({super.key, required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: mode == ReceiptMode.business
            ? Colors.blue.shade50
            : Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Text('Receipt type: ',
              style: TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          SegmentedButton<ReceiptMode>(
            segments: const [
              ButtonSegment(
                value: ReceiptMode.personal,
                icon: Icon(Icons.person, size: 16),
                label: Text('Personal'),
              ),
              ButtonSegment(
                value: ReceiptMode.business,
                icon: Icon(Icons.business, size: 16),
                label: Text('Business'),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (s) => onChanged(s.first),
          ),
        ],
      ),
    );
  }
}
