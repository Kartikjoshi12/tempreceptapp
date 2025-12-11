import 'package:shared_preferences/shared_preferences.dart';

class ShopSettings {
  static Future<void> saveShopInfo({
    required String shopName,
    required String owner,
    required String phone,
    required String address,
    required String gst,
    required String logoPath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("shop_name", shopName);
    prefs.setString("owner", owner);
    prefs.setString("phone", phone);
    prefs.setString("address", address);
    prefs.setString("gst", gst);
    prefs.setString("logo", logoPath);
  }

  static Future<Map<String, String>> loadShopInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      "shop_name": prefs.getString("shop_name") ?? "My Shop",
      "owner": prefs.getString("owner") ?? "",
      "phone": prefs.getString("phone") ?? "",
      "address": prefs.getString("address") ?? "",
      "gst": prefs.getString("gst") ?? "",
      "logo": prefs.getString("logo") ?? "",
    };
  }

  static Future<int> getInvoiceNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("invoice_number") ?? 1;
  }

  static Future<void> saveInvoiceNumber(int number) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt("invoice_number", number);
  }
}
