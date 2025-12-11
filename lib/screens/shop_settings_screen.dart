import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/shop_settings.dart';

class ShopSettingsScreen extends StatefulWidget {
  const ShopSettingsScreen({super.key});

  @override
  State<ShopSettingsScreen> createState() => _ShopSettingsScreenState();
}

class _ShopSettingsScreenState extends State<ShopSettingsScreen> {
  final shopCtrl = TextEditingController();
  final ownerCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final gstCtrl = TextEditingController();
  String logoPath = "";

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() async {
    var info = await ShopSettings.loadShopInfo();
    shopCtrl.text = info["shop_name"]!;
    ownerCtrl.text = info["owner"]!;
    phoneCtrl.text = info["phone"]!;
    addressCtrl.text = info["address"]!;
    gstCtrl.text = info["gst"]!;
    logoPath = info["logo"]!;
    setState(() {});
  }

  void save() async {
    await ShopSettings.saveShopInfo(
      shopName: shopCtrl.text,
      owner: ownerCtrl.text,
      phone: phoneCtrl.text,
      address: addressCtrl.text,
      gst: gstCtrl.text,
      logoPath: logoPath,
    );
    Navigator.pop(context);
  }

  pickLogo() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x != null) {
      setState(() => logoPath = x.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Shop Settings")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickLogo,
              child: CircleAvatar(
                radius: 45,
                backgroundColor: Colors.grey.shade300,
                backgroundImage:
                    logoPath.isEmpty ? null : FileImage(File(logoPath)),
                child: logoPath.isEmpty
                    ? const Icon(Icons.add_photo_alternate, size: 30)
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            field(shopCtrl, "Shop Name"),
            field(ownerCtrl, "Owner"),
            field(phoneCtrl, "Phone"),
            field(addressCtrl, "Address"),
            field(gstCtrl, "GSTIN"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: save,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  Widget field(TextEditingController c, label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
