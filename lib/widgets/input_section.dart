import 'package:flutter/material.dart';

class InputSection extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController priceCtrl;
  final TextEditingController qtyCtrl;
  final VoidCallback onAdd;

  const InputSection({
    super.key,
    required this.nameCtrl,
    required this.priceCtrl,
    required this.qtyCtrl,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _field(nameCtrl, "Item Name", Icons.shopping_bag_outlined),
        const SizedBox(height: 10),
        _field(
          priceCtrl,
          "Price",
          Icons.currency_rupee,
          type: TextInputType.number,
        ),
        const SizedBox(height: 10),
        _field(
          qtyCtrl,
          "Quantity",
          Icons.numbers,
          type: TextInputType.number,
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: onAdd,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(.15),
            foregroundColor: Colors.white,
          ),
          child: const Text("Add Item"),
        )
      ],
    );
  }

  Widget _field(
    TextEditingController c,
    String h,
    IconData i, {
    TextInputType? type,
  }) {
    return TextField(
      controller: c,
      keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(i, color: Colors.white),
        hintText: h,
        hintStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
