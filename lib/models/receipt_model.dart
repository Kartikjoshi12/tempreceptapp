import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'cart_item.dart';

class ReceiptModel {
  String id;
  String customer;
  List<CartItem> items;
  DateTime date;
  bool isCompleted;
  double discountPercent;
  double gstPercent;
  int invoiceNumber;

  ReceiptModel({
    required this.id,
    required this.customer,
    required this.items,
    required this.date,
    required this.isCompleted,
    required this.discountPercent,
    required this.gstPercent,
    required this.invoiceNumber,
  });

  double get subtotal =>
      items.fold(0, (sum, i) => sum + i.total);

  double get discount => (subtotal * discountPercent) / 100;

  double get afterDiscount => subtotal - discount;

  double get gst => (afterDiscount * gstPercent) / 100;

  double get finalTotal => afterDiscount + gst;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer': customer,
      'date': date.toIso8601String(),
      'isCompleted': isCompleted,
      'discountPercent': discountPercent,
      'gstPercent': gstPercent,
      'invoiceNumber': invoiceNumber,
      'items': items.map((e) => {
            'name': e.name,
            'price': e.price,
            'quantity': e.quantity,
          }).toList(),
    };
  }

  factory ReceiptModel.fromJson(Map<String, dynamic> json) {
    return ReceiptModel(
      id: json['id'],
      customer: json['customer'],
      date: DateTime.parse(json['date']),
      isCompleted: json['isCompleted'],
      discountPercent: json['discountPercent'],
      gstPercent: json['gstPercent'],
      invoiceNumber: json['invoiceNumber'],
      items: (json['items'] as List)
          .map((i) => CartItem(
                name: i['name'],
                price: i['price'],
                quantity: i['quantity'],
              ))
          .toList(),
    );
  }
}

class ReceiptStorage {
  static const key = "receipts_data";

  // Save a new receipt
  static Future<void> saveReceipt(ReceiptModel r) async {
    final list = await loadReceipts();
    list.insert(0, r);
    await _saveList(list);
  }

  static Future<List<ReceiptModel>> loadReceipts() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);
    if (data == null) return [];

    final list = jsonDecode(data) as List;
    return list.map((e) => ReceiptModel.fromJson(e)).toList();
  }

  static Future<void> updateReceipts(List<ReceiptModel> list) async {
    await _saveList(list);
  }

  static Future<void> _saveList(List<ReceiptModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final data = list.map((e) => e.toJson()).toList();
    prefs.setString(key, jsonEncode(data));
  }
}
