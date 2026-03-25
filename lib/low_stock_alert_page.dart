import 'package:flutter/material.dart';
import 'inventory_adjustment_page.dart'; // Import to access inventoryParts

class LowStockAlertPage extends StatefulWidget {
  @override
  _LowStockAlertPageState createState() => _LowStockAlertPageState();
}

class _LowStockAlertPageState extends State<LowStockAlertPage> {
  List<Part> get lowStockParts {
    return inventoryParts.where((part) => part.quantity <= 5).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Low Stock Alerts'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Summary Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Icon(Icons.warning, size: 32, color: Colors.orange),
                        SizedBox(height: 8),
                        Text(
                          '${lowStockParts.length}',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                        Text('Low Stock Items'),
                      ],
                    ),
                    Column(
                      children: [
                        Icon(Icons.block, size: 32, color: Colors.red),
                        SizedBox(height: 8),
                        Text(
                          '${lowStockParts.where((p) => p.quantity == 0).length}',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                        Text('Out of Stock'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Low Stock List
            Expanded(
              child: lowStockParts.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, size: 64, color: Colors.green),
                    SizedBox(height: 16),
                    Text('All items are well stocked!',
                        style: TextStyle(fontSize: 18, color: Colors.green[600])),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: lowStockParts.length,
                itemBuilder: (context, index) {
                  final part = lowStockParts[index];
                  return _buildLowStockCard(part);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockCard(Part part) {
    bool isOutOfStock = part.quantity == 0;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: isOutOfStock ? Colors.red[100] : Colors.orange[100],
          child: Icon(
            isOutOfStock ? Icons.block : Icons.warning,
            color: isOutOfStock ? Colors.red : Colors.orange,
          ),
        ),
        title: Text(
          '${part.name} (${part.number})',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text('Category: ${part.category}'),
            Text('Location: ${part.location}'),
            Text('Price: RM${part.price.toStringAsFixed(2)}'),
            SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOutOfStock ? Colors.red[100] : Colors.orange[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Stock: ${part.quantity}',
                    style: TextStyle(
                      color: isOutOfStock ? Colors.red[800] : Colors.orange[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOutOfStock ? Colors.red[100] : Colors.orange[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isOutOfStock ? 'OUT OF STOCK' : 'LOW STOCK',
                    style: TextStyle(
                      color: isOutOfStock ? Colors.red[800] : Colors.orange[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: ElevatedButton.icon(
          onPressed: () {
            // Navigate to send inventory page (will be created next)
            Navigator.pushNamed(context, '/sendInventory');
          },
          icon: Icon(Icons.send, size: 16),
          label: Text('Request'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        isThreeLine: true,
      ),
    );
  }
}