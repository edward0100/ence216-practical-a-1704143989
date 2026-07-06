import 'package:flutter/material.dart';
import '../models/book.dart';
import '../widgets/quantity_stepper.dart';

class BookstorePage extends StatefulWidget {
  const BookstorePage({super.key});

  @override
  State<BookstorePage> createState() => _BookstorePageState();
}

class _BookstorePageState extends State<BookstorePage> {
  final Map<int, int> _qty = {};
  final TextEditingController _searchController = TextEditingController();

  String _searchText = '';

  @override
  void initState() {
    super.initState();

    debugPrint("BookstorePage: initState()");

    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();

    debugPrint("BookstorePage: dispose()");

    super.dispose();
  }

  double get _total {
    double sum = 0;

    _qty.forEach((index, quantity) {
      sum += books[index].price * quantity;
    });

    return sum;
  }

  int get _totalItems {
    int total = 0;

    _qty.forEach((key, value) {
      total += value;
    });

    return total;
  }

  List<Book> get _filteredBooks {
    if (_searchText.isEmpty) {
      return books;
    }

    return books
        .where((book) =>
            book.title.toLowerCase().contains(_searchText.toLowerCase()))
        .toList();
  }

  void _changeQuantity(int index, int delta) {
    setState(() {
      final next = (_qty[index] ?? 0) + delta;

      if (next <= 0) {
        _qty.remove(index);
      } else {
        _qty[index] = next;
      }
    });
  }

  Future<void> _clearOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Clear Order?"),
        content: const Text(
          "All selected books will be removed.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Clear"),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _qty.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Order cleared"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("BookstorePage: build()");

    return Scaffold(
      backgroundColor: const Color(0xffF4F6FB),

      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "📚 GCTU Bookstore",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              "Order books & stationery",
              style: TextStyle(
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Badge(
              label: Text(_totalItems.toString()),
              isLabelVisible: _totalItems > 0,
              child: const Icon(Icons.shopping_cart),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: "Clear Order",
            onPressed: _qty.isEmpty ? null : _clearOrder,
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search books...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchText.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 10),
              itemCount: _filteredBooks.length,
              itemBuilder: (context, index) {
                final book = _filteredBooks[index];
                final originalIndex = books.indexOf(book);
                final quantity = _qty[originalIndex] ?? 0;

                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundColor:
                              Colors.indigo.withOpacity(.1),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.indigo,
                            size: 28,
                          ),
                        ),
                        title: Text(
                          book.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius:
                                  BorderRadius.circular(20),
                            ),
                            child: Text(
                              "GHS ${book.price.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: Colors.green.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        trailing: QuantityStepper(
                          quantity: quantity,
                          onIncrement: () =>
                              _changeQuantity(originalIndex, 1),
                          onDecrement: quantity == 0
                              ? null
                              : () =>
                                  _changeQuantity(originalIndex, -1),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black12,
            )
          ],
        ),
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Total Amount",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
                Text(
                  "GHS ${_total.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: _qty.isEmpty ? null : () {},
              icon: const Icon(Icons.shopping_bag),
              label: const Text("Checkout"),
            ),
          ],
        ),
      ),
    );
  }
}