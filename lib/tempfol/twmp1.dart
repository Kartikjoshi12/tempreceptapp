// import 'dart:typed_data';
// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:screenshot/screenshot.dart';
// import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
// import 'package:share_plus/share_plus.dart';

// import '../models/cart_item.dart';
// import '../models/receipt_model.dart';
// import '../models/shop_settings.dart';
// import '../widgets/input_section.dart';
// import '../widgets/receipt_widget.dart';
// import 'edit_items.dart';
// import 'receipt_history.dart';
// import 'shop_settings_screen.dart';

// class ShopCalculator extends StatefulWidget {
//   const ShopCalculator({super.key});

//   @override
//   State<ShopCalculator> createState() => _ShopCalculatorState();
// }

// class _ShopCalculatorState extends State<ShopCalculator> {
//   final customerController = TextEditingController();
//   final nameCtrl = TextEditingController();
//   final priceCtrl = TextEditingController();
//   final qtyCtrl = TextEditingController(text: "1");

//   double gstPercent = 18;
//   double discountPercent = 0;

//   final ScreenshotController screenshotController = ScreenshotController();
//   List<CartItem> items = [];

//   int _invoiceNumber = 1; // current / next invoice number

//   @override
//   void initState() {
//     super.initState();
//     _loadInvoiceNumber();
//   }

//   Future<void> _loadInvoiceNumber() async {
//     final n = await ShopSettings.getInvoiceNumber();
//     setState(() {
//       _invoiceNumber = n;
//     });
//   }

//   // ---------------- ADD ITEM ----------------
//   void addItem() {
//     final name = nameCtrl.text.trim();
//     final price = priceCtrl.text.trim();
//     final qty = qtyCtrl.text.trim();

//     if (name.isEmpty || price.isEmpty || qty.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please enter item name, price and quantity"),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//       return;
//     }

//     setState(() {
//       items.add(
//         CartItem(
//           name: name,
//           price: double.tryParse(price) ?? 0,
//           quantity: int.tryParse(qty) ?? 1,
//         ),
//       );
//     });

//     nameCtrl.clear();
//     priceCtrl.clear();
//     qtyCtrl.text = "1";
//   }

//   void removeItem(int index) {
//     setState(() => items.removeAt(index));
//   }

//   // ---------------- SAVE + SHARE + HISTORY + INVOICE ----------------
//   Future<void> saveReceiptImageAndShare() async {
//     if (items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please add items first"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }

//     await Permission.storage.request();

//     final copiedItems = items
//         .map(
//           (e) => CartItem(
//             name: e.name,
//             price: e.price,
//             quantity: e.quantity,
//           ),
//         )
//         .toList();

//     final receipt = ReceiptModel(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       customer: customerController.text,
//       items: copiedItems,
//       date: DateTime.now(),
//       isCompleted: true,
//       discountPercent: discountPercent,
//       gstPercent: gstPercent,
//       invoiceNumber: _invoiceNumber,
//     );

//     await ReceiptStorage.saveReceipt(receipt);
//     await ShopSettings.saveInvoiceNumber(_invoiceNumber + 1);

//     Uint8List? image = await screenshotController.capture();

//     if (image != null) {
//       await ImageGallerySaverPlus.saveImage(image, quality: 100);

//       await Share.shareXFiles(
//         [
//           XFile.fromData(
//             image,
//             mimeType: 'image/png',
//             name: "receipt_${DateTime.now().millisecondsSinceEpoch}.png",
//           ),
//         ],
//         text: "Your receipt is ready!",
//       );
//     }

//     setState(() {
//       items.clear();
//       nameCtrl.clear();
//       priceCtrl.clear();
//       qtyCtrl.text = "1";
//       customerController.clear();
//       discountPercent = 0;
//       gstPercent = 18;
//       _invoiceNumber = _invoiceNumber + 1;
//     });

//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Saved to history, shared & cleared")),
//     );
//   }

//   // ---------------- SAVE PENDING ----------------
//   Future<void> savePendingReceipt() async {
//     if (items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("No items to save as pending"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }

//     final copiedItems = items
//         .map(
//           (e) => CartItem(
//             name: e.name,
//             price: e.price,
//             quantity: e.quantity,
//           ),
//         )
//         .toList();

//     final receipt = ReceiptModel(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       customer: customerController.text,
//       items: copiedItems,
//       date: DateTime.now(),
//       isCompleted: false,
//       discountPercent: discountPercent,
//       gstPercent: gstPercent,
//       invoiceNumber: _invoiceNumber,
//     );

//     await ReceiptStorage.saveReceipt(receipt);
//     await ShopSettings.saveInvoiceNumber(_invoiceNumber + 1);

//     setState(() {
//       items.clear();
//       nameCtrl.clear();
//       priceCtrl.clear();
//       qtyCtrl.text = "1";
//       customerController.clear();
//       discountPercent = 0;
//       gstPercent = 18;
//       _invoiceNumber = _invoiceNumber + 1;
//     });

//     if (!mounted) return;
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text("Receipt saved as Pending.")));
//   }

//   // --------------- LOAD FROM HISTORY ----------------
//   Future<void> openHistory() async {
//     final selectedReceipt = await Navigator.push<ReceiptModel>(
//       context,
//       MaterialPageRoute(builder: (_) => const ReceiptHistoryScreen()),
//     );

//     if (selectedReceipt != null) {
//       setState(() {
//         customerController.text = selectedReceipt.customer;
//         discountPercent = selectedReceipt.discountPercent;
//         gstPercent = selectedReceipt.gstPercent;
//         items = selectedReceipt.items
//             .map(
//               (e) => CartItem(
//                 name: e.name,
//                 price: e.price,
//                 quantity: e.quantity,
//               ),
//             )
//             .toList();
//       });

//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Loaded receipt from history")),
//       );
//     }
//   }

//   // ---------------- UI ----------------
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.indigo.shade400,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         title: const Text("Smart Billing"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.settings),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const ShopSettingsScreen(),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(18),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Customer name
//             glass(
//               child: TextField(
//                 controller: customerController,
//                 style: const TextStyle(color: Colors.white),
//                 decoration: deco("Customer Name", Icons.person_outline),
//               ),
//             ),
//             const SizedBox(height: 10),

//             // Discount & GST
//             Row(
//               children: [
//                 Expanded(
//                   child: glass(
//                     child: TextField(
//                       keyboardType: TextInputType.number,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: deco("Discount %", Icons.percent),
//                       onChanged: (v) => setState(
//                         () => discountPercent = double.tryParse(v) ?? 0,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: glass(
//                     child: TextField(
//                       keyboardType: TextInputType.number,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: deco("GST %", Icons.receipt_long),
//                       onChanged: (v) =>
//                           setState(() => gstPercent = double.tryParse(v) ?? 0),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // Add Items
//             Text("Add Items", style: title),
//             glass(
//               padding: 12,
//               child: InputSection(
//                 nameCtrl: nameCtrl,
//                 priceCtrl: priceCtrl,
//                 qtyCtrl: qtyCtrl,
//                 onAdd: addItem,
//               ),
//             ),
//             const SizedBox(height: 20),

//             // Receipt Preview
//             Text("Receipt Preview", style: title),
//             const SizedBox(height: 8),
//             ClipRRect(
//               borderRadius: BorderRadius.circular(16),
//               child: Container(
//                 padding: const EdgeInsets.all(14),
//                 color: Colors.white, // PURE WHITE PAPER LOOK
//                 child: Screenshot(
//                   controller: screenshotController,
//                   child: ReceiptWidget(
//                     items: items,
//                     customerName: customerController.text,
//                     onRemove: removeItem,
//                     discountPercent: discountPercent,
//                     gstPercent: gstPercent,
//                     invoiceNumber: _invoiceNumber,
//                   ),
//                 ),
//               ),
//             ),

//             const SizedBox(height: 18),

//             // Save & Share
//             ElevatedButton.icon(
//               onPressed: items.isEmpty ? null : saveReceiptImageAndShare,
//               icon: const Icon(Icons.download, color: Colors.white),
//               label: const Text(
//                 "Save & Share",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green.shade500,
//                 padding: const EdgeInsets.all(16),
//               ),
//             ),
//             const SizedBox(height: 10),

//             // Edit Items
//             ElevatedButton.icon(
//               onPressed: items.isEmpty
//                   ? null
//                   : () async {
//                       final updatedList = await Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => EditItemsScreen(items: items),
//                         ),
//                       );

//                       if (updatedList != null) {
//                         setState(() => items = updatedList);
//                       }
//                     },
//               icon: const Icon(Icons.edit, color: Colors.white),
//               label: const Text(
//                 "Edit Items",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.orange.shade600,
//                 padding: const EdgeInsets.all(16),
//               ),
//             ),
//             const SizedBox(height: 10),

//             // Pending + History
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: items.isEmpty ? null : savePendingReceipt,
//                     icon: const Icon(Icons.save),
//                     label: const Text("Save as Pending"),
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: Colors.white,
//                       side: const BorderSide(color: Colors.white70),
//                       padding: const EdgeInsets.all(12),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: openHistory,
//                     icon: const Icon(Icons.history),
//                     label: const Text("History"),
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: Colors.white,
//                       side: const BorderSide(color: Colors.white70),
//                       padding: const EdgeInsets.all(12),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Glass-style container
//   Widget glass({required Widget child, double padding = 16}) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(20),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
//         child: Container(
//           padding: EdgeInsets.all(padding),
//           color: Colors.white.withOpacity(.12),
//           child: child,
//         ),
//       ),
//     );
//   }

//   InputDecoration deco(label, icon) {
//     return InputDecoration(
//       prefixIcon: Icon(icon, color: Colors.white),
//       hintText: label,
//       hintStyle: const TextStyle(color: Colors.white70),
//       border: InputBorder.none,
//     );
//   }

//   TextStyle get title => const TextStyle(
//         color: Colors.white,
//         fontSize: 20,
//         fontWeight: FontWeight.bold,
//       );
// }
