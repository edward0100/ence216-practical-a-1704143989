import 'package:flutter/material.dart';
import 'pages/bookstore_page.dart';

void main() {
  runApp(const GCTUBookstoreApp());
}

class GCTUBookstoreApp extends StatelessWidget {
  const GCTUBookstoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GCTU Bookstore',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const BookstorePage(),
    );
  }
}