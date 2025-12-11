import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cart_item.dart';

class ReceiptWidget extends StatelessWidget {
  final List<CartItem> items;
  final String customerName;
  final Function(int) onRemove;
  final double discountPercent;
  final double gstPercent;
  final int invoiceNumber;

  const ReceiptWidget({
    super.key,
    required this.items,
    required this.customerName,
    required this.onRemove,
    required this.discountPercent,
    required this.gstPercent,
    required this.invoiceNumber,
  });

  // ------- STATIC SHOP INFORMATION --------
  final String shopName = "Mark Ventures Co.";
  final String tagline = "Reliable. Affordable. Trusted.";
  final String phone = "+1 256 989 99";
  final String email = "info@markv.com";
  final String web = "www.markv.com";
  final String address = "123 Market Street, Ahmedabad";
  final String logoPath = ""; // Put actual path or leave blank

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    double subtotal = items.fold(0, (s, i) => s + i.total);
    double discount = (subtotal * discountPercent) / 100;
    double afterDiscount = subtotal - discount;
    double gstAmount = (afterDiscount * gstPercent) / 100;
    double finalTotal = afterDiscount + gstAmount;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===== HEADER =====
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: Colors.grey.shade200,
                ),
                child: logoPath.isEmpty
                    ? const Icon(Icons.store, size: 36)
                    : Image.file(File(logoPath)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shopName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tagline,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 6),
                    Text("Phone: $phone"),
                    Text("Email: $email"),
                    Text("Web: $web"),
                    Text(address),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Invoice + Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Invoice No: ${invoiceNumber.toString().padLeft(5, '0')}"),
              Text(DateFormat("dd MMM yyyy, hh:mm a").format(DateTime.now())),
            ],
          ),

          const SizedBox(height: 16),
          _sectionTitle("Client Information"),

          _lineField(
            "Name:",
            customerName.isEmpty ? "__________" : customerName,
          ),
          _lineField("Address:", "_______________________"),
          _lineField("Contact:", "_______________________"),

          const SizedBox(height: 14),

          // ===== TABLE HEADER =====
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              color: Colors.grey.shade100,
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                _tableHeader("No", flex: 1),
                _tableHeader("Item Description", flex: 6),
                _tableHeader("Qty", flex: 2),
                _tableHeader("Price", flex: 2),
                _tableHeader("Total", flex: 2),
              ],
            ),
          ),

          // ===== TABLE ROWS =====
          ...List.generate(items.length, (index) {
            final item = items[index];
            return Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _tableText("${index + 1}", flex: 1, center: true),
                  Expanded(
                    flex: 6,
                    child: Text(
                      item.name,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  _tableText("${item.quantity}", flex: 2, center: true),
                  _tableText(currency.format(item.price), flex: 2, right: true),
                  _tableText(currency.format(item.total), flex: 2, right: true),
                ],
              ),
            );
          }),

          const SizedBox(height: 16),

          // ===== TOTALS BOX =====
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 260,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Column(
                children: [
                  _totalRow("Subtotal:", currency.format(subtotal)),
                  _totalRow("Discount:", currency.format(discount)),
                  _totalRow(
                    "GST (${gstPercent.toStringAsFixed(0)}%):",
                    currency.format(gstAmount),
                  ),
                  const Divider(),
                  _totalRow(
                    "Grand Total:",
                    currency.format(finalTotal),
                    bold: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // ===== FOOTER =====
          Container(
            color: Colors.black87,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: const Center(
              child: Text(
                "THANK YOU FOR YOUR BUSINESS!",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Goods once sold cannot be returned.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  // ----------------------- HELPERS -----------------------
  Widget _lineField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 6),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  static Widget _tableHeader(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

  Widget _tableText(
    String text, {
    int flex = 1,
    bool center = false,
    bool right = false,
  }) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: center
            ? TextAlign.center
            : right
            ? TextAlign.end
            : TextAlign.left,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    );
  }
}
