import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/receipt_model.dart';

class ReceiptHistoryScreen extends StatefulWidget {
  const ReceiptHistoryScreen({super.key});

  @override
  State<ReceiptHistoryScreen> createState() => _ReceiptHistoryScreenState();
}

class _ReceiptHistoryScreenState extends State<ReceiptHistoryScreen> {
  List<ReceiptModel> _receipts = [];

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  Future<void> _loadReceipts() async {
    final list = await ReceiptStorage.loadReceipts();
    setState(() {
      _receipts = list;
    });
  }

  double get _totalRevenue =>
      _receipts.fold(0, (sum, r) => sum + r.finalTotal);

  Future<void> _deleteReceipt(int index) async {
    _receipts.removeAt(index);
    await ReceiptStorage.updateReceipts(_receipts);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Receipt History"),
      ),
      body: Column(
        children: [
          if (_receipts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total Revenue",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    currency.format(_totalRevenue),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _receipts.isEmpty
                ? const Center(child: Text("No receipts saved yet."))
                : ListView.builder(
                    itemCount: _receipts.length,
                    itemBuilder: (_, index) {
                      final r = _receipts[index];
                      return Dismissible(
                        key: ValueKey(r.id),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _deleteReceipt(index),
                        child: ListTile(
                          title: Text(r.customer.isEmpty
                              ? "Walk-in Customer"
                              : r.customer),
                          subtitle: Text(
                            "${DateFormat('dd MMM yyyy – hh:mm a').format(r.date)} • ${r.isCompleted ? "Completed" : "Pending"}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(currency.format(r.finalTotal)),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteReceipt(index),
                              ),
                            ],
                          ),
                          onTap: () => Navigator.pop(context, r),
                          onLongPress: () async {
                            r.isCompleted = !r.isCompleted;
                            await ReceiptStorage.updateReceipts(_receipts);
                            setState(() {});
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
