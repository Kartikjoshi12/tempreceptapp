import 'package:flutter/material.dart';
import '../models/cart_item.dart';

class EditItemsScreen extends StatefulWidget {
  final List<CartItem> items;

  const EditItemsScreen({super.key, required this.items});

  @override
  State<EditItemsScreen> createState() =>
      _EditItemsScreenState();
}

class _EditItemsScreenState extends State<EditItemsScreen> {
  late List<CartItem> tempItems;
  late List<TextEditingController> nameCtrls;
  late List<TextEditingController> priceCtrls;
  late List<TextEditingController> qtyCtrls;

  @override
  void initState() {
    super.initState();

    tempItems = widget.items
        .map((e) => CartItem(
              name: e.name,
              price: e.price,
              quantity: e.quantity,
            ))
        .toList();

    nameCtrls =
        tempItems.map((e) => TextEditingController(text: e.name)).toList();
    priceCtrls = tempItems
        .map((e) =>
            TextEditingController(text: e.price.toString()))
        .toList();
    qtyCtrls = tempItems
        .map((e) =>
            TextEditingController(text: e.quantity.toString()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Items")),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: tempItems.length,
        itemBuilder: (_, index) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    "Item ${index + 1}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameCtrls[index],
                    decoration: const InputDecoration(
                        labelText: "Name"),
                  ),
                  TextField(
                    controller: priceCtrls[index],
                    decoration: const InputDecoration(
                        labelText: "Price"),
                    keyboardType:
                        TextInputType.number,
                  ),
                  TextField(
                    controller: qtyCtrls[index],
                    decoration: const InputDecoration(
                        labelText: "Quantity"),
                    keyboardType:
                        TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() {
                          tempItems.removeAt(index);
                          nameCtrls.removeAt(index);
                          priceCtrls.removeAt(index);
                          qtyCtrls.removeAt(index);
                        });
                      },
                      icon: const Icon(Icons.delete,
                          color: Colors.red),
                      label: const Text(
                        "Remove",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: ElevatedButton(
          onPressed: saveEdits,
          child: const Text("Save Changes"),
        ),
      ),
    );
  }

  void saveEdits() {
    for (var i = 0; i < tempItems.length; i++) {
      tempItems[i].name = nameCtrls[i].text;
      tempItems[i].price =
          double.tryParse(priceCtrls[i].text) ?? 0;
      tempItems[i].quantity =
          int.tryParse(qtyCtrls[i].text) ?? 1;
    }
    Navigator.pop(context, tempItems);
  }
}
