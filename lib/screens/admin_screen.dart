import 'package:flutter/material.dart';
import 'package:baby_shop_app/screens/admin_panel.dart';
import 'package:baby_shop_app/screens/admin_orders_screen.dart';
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: const Center(child: Text('Welcome to the Admin Panel')),
    );
  }
}
