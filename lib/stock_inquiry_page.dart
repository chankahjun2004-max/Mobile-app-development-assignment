import 'package:flutter/material.dart';

// Define a Part model (optional for structure)
class Part {
  final String name;
  final String number;
  final String category;
  final int quantity;
  final String location;
  final double price;

  Part({
    required this.name,
    required this.number,
    required this.category,
    required this.quantity,
    required this.location,
    required this.price,
  });
}


// Dummy list of parts
final List<Part> dummyParts = [
  Part(name: 'Brake Pad', number: 'BP001', category: 'Brakes', quantity: 12, location: 'A1-Shelf3', price: 80.0),
  Part(name: 'Oil Filter', number: 'OF002', category: 'Engine', quantity: 5, location: 'B2-Shelf1', price: 25.0),
  Part(name: 'Spark Plug', number: 'SP003', category: 'Ignition', quantity: 18, location: 'C3-Shelf2', price: 15.0),
  Part(name: 'Air Filter', number: 'AF004', category: 'Engine', quantity: 0, location: 'B1-Shelf4', price: 30.0),
];

class StockInquiryPage extends StatefulWidget {
  @override
  _StockInquiryPageState createState() => _StockInquiryPageState();
}

class _StockInquiryPageState extends State<StockInquiryPage> {
  TextEditingController _searchController = TextEditingController();
  List<Part> _filteredParts = dummyParts;

  void _searchParts(String query) {
    setState(() {
      _filteredParts = dummyParts.where((part) {
        return part.name.toLowerCase().contains(query.toLowerCase()) ||
            part.number.toLowerCase().contains(query.toLowerCase()) ||
            part.category.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Stock Inquiry')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: _searchParts,
              decoration: InputDecoration(
                labelText: 'Search by Name, Number, or Category',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: _filteredParts.isEmpty
                  ? Center(child: Text('No matching parts found.'))
                  : ListView.builder(
                itemCount: _filteredParts.length,
                itemBuilder: (context, index) {
                  final part = _filteredParts[index];
                  return Card(
                    child: ListTile(
                      title: Text('${part.name} (${part.number})'),
                      subtitle: Text('Category: ${part.category}\nStock: ${part.quantity} | Location: ${part.location}'),
                      trailing: Text('RM${part.price.toStringAsFixed(2)}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}



