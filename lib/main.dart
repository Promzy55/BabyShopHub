import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/customer_home.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/admin_panel.dart';
import 'screens/admin_product_list.dart';
import 'screens/add_edit_product_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/user/user_profile_screen.dart';
import 'screens/user/edit_profile_screen.dart';
import 'screens/user/manage_addresses_screen.dart';
import 'screens/user/add_address_screen.dart';
import 'screens/user/manage_payment_methods_screen.dart';
import 'screens/user/add_payment_method_screen.dart';
import 'models/user_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const BabyShopApp());
}

class BabyShopApp extends StatelessWidget {
  const BabyShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BabyShopHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.pink, useMaterial3: true),
      home: const SplashScreen(),
      routes: {
        '/login': (_) => LoginScreen(),
        '/register': (_) => RegisterScreen(),
        '/home': (_) => CustomerHome(),
        '/cart': (_) => CartScreen(),
        '/checkout': (_) => CheckoutScreen(),
        '/admin': (_) => AdminPanel(),
        '/admin-products': (_) => AdminProductListScreen(),
        '/add-edit-product': (_) => AddEditProductScreen(isEdit: false),
        '/orders': (_) => OrdersScreen(),
        '/order-history': (_) => OrderHistoryScreen(),
        '/profile': (_) => UserProfileScreen(),
        '/edit-profile': (context) {
          final firebaseUser = FirebaseAuth.instance.currentUser;
          if (firebaseUser == null) {
            return const Scaffold(
              body: Center(
                child: Text("You must be logged in to edit profile"),
              ),
            );
          }
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(firebaseUser.uid)
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Scaffold(
                  body: Center(child: Text("User data not found")),
                );
              }
              final data = snapshot.data!.data() as Map<String, dynamic>;
              final appUser = AppUser.fromMap(data, firebaseUser.uid);
              return EditProfileScreen(user: appUser);
            },
          );
        },
        '/manage-addresses': (_) => ManageAddressesScreen(),
        '/add-address': (_) => AddAddressScreen(),
        '/manage-payments': (_) => ManagePaymentMethodsScreen(),
        '/add-payment': (_) => AddPaymentMethodScreen(),
      },
    );
  }
}
