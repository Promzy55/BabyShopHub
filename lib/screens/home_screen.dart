import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:baby_shop_app/screens/customer_home.dart';
import 'package:baby_shop_app/screens/admin_screen.dart';
import 'admin_panel.dart';
import 'user/user_profile_screen.dart'; // make sure this import is correct

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = true;
  String _userRole = 'customer';

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          setState(() {
            _userRole =
                userDoc.data() != null &&
                    (userDoc.data() as Map<String, dynamic>).containsKey('role')
                ? userDoc['role']
                : 'customer';
            _isLoading = false;
          });
        } else {
          // Create user document if it doesn't exist
          await _firestore.collection('users').doc(user.uid).set({
            'email': user.email,
            'fullName': user.displayName ?? 'User',
            'role': 'customer',
            'createdAt': FieldValue.serverTimestamp(),
          });
          setState(() {
            _userRole = 'customer';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error checking user role: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.pink[300]!),
              ),
              SizedBox(height: 20),
              Text(
                'Loading user data...',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("BabyShopHub"),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: _userRole == 'admin' ? AdminPanel() : CustomerHome(),
    );
  }
}
