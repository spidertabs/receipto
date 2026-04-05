import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/receipt_provider.dart';
import '../widgets/receipt_card.dart';
import 'build_receipt_screen.dart';
import 'preview_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiptProvider>();
    final receipts = provider.history;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/icon.png',
              height: 24, // Adjust size as needed
              width: 24,
            ),
            const SizedBox(width: 8),
            const Text('Receipto'),
          ],
        ),
        centerTitle: false,
        actions: [
          if (receipts.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'About',
              onPressed: () => showAboutDialog(
                context: context,
                applicationName: 'Receipto',
                applicationVersion: '1.0.0',
                applicationLegalese: 'App Credits: Hans & Colleagues',
              ),
            ),
        ],
      ),
      body: receipts.isEmpty
          ? const _EmptyState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: receipts.length,
              itemBuilder: (context, index) {
                final receipt = receipts[index];
                return Dismissible(
                  key: Key(receipt.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) async {
                    return await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete receipt?'),
                        content: const Text('This cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (_) => provider.deleteReceipt(receipt.id),
                  child: ReceiptCard(
                    receipt: receipt,
                    onTap: () {
                      provider.loadDraftFromReceipt(receipt);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PreviewScreen(),
                        ),
                      );
                    },
                    onDelete: () => provider.deleteReceipt(receipt.id),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          provider.startNewReceipt();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BuildReceiptScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Receipt'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No receipts yet',
            style: TextStyle(
                fontSize: 20,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + New Receipt to create your first one',
            style: TextStyle(color: Colors.grey.shade400),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
