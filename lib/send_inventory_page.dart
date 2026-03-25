import 'package:flutter/material.dart';
import 'inventory_adjustment_page.dart';

class SendInventoryItem {
  final String partName;
  final String partNumber;
  final int quantity;
  final String status; // 'Pending', 'Received', 'Rejected', 'Returned'
  final DateTime timestamp;
  final String sentBy;

  SendInventoryItem({
    required this.partName,
    required this.partNumber,
    required this.quantity,
    required this.status,
    required this.timestamp,
    required this.sentBy,
  });
}

// Global list to store sent inventory items
List<SendInventoryItem> sentInventoryItems = [];

class SendInventoryPage extends StatefulWidget {
  @override
  _SendInventoryPageState createState() => _SendInventoryPageState();
}

class _SendInventoryPageState extends State<SendInventoryPage> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _partNameController = TextEditingController();
  final TextEditingController _partNumberController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  List<SendInventoryItem> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _filteredItems = List.from(sentInventoryItems);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _partNameController.dispose();
    _partNumberController.dispose();
    _quantityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _searchItems(String query) {
    setState(() {
      _filteredItems = sentInventoryItems.where((item) {
        return item.partName.toLowerCase().contains(query.toLowerCase()) ||
            item.partNumber.toLowerCase().contains(query.toLowerCase()) ||
            item.status.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  void _showSendDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Send Inventory'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _partNameController,
                  decoration: InputDecoration(
                    labelText: 'Part Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.inventory),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _partNumberController,
                  decoration: InputDecoration(
                    labelText: 'Part Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.confirmation_number),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.numbers),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _sendInventory,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              child: Text('Send'),
            ),
          ],
        );
      },
    );
  }

  void _sendInventory() {
    if (_partNameController.text.isEmpty ||
        _partNumberController.text.isEmpty ||
        _quantityController.text.isEmpty) {
      _showSnackBar('Please fill in all fields', Colors.red);
      return;
    }

    try {
      int quantity = int.parse(_quantityController.text);
      if (quantity <= 0) {
        _showSnackBar('Quantity must be greater than 0', Colors.red);
        return;
      }

      setState(() {
        sentInventoryItems.insert(0, SendInventoryItem(
          partName: _partNameController.text,
          partNumber: _partNumberController.text,
          quantity: quantity,
          status: 'Pending',
          timestamp: DateTime.now(),
          sentBy: 'Current User',
        ));
        _filteredItems = List.from(sentInventoryItems);
      });

      _partNameController.clear();
      _partNumberController.clear();
      _quantityController.clear();

      Navigator.of(context).pop();
      _showSnackBar('Inventory sent successfully', Colors.green);
    } catch (e) {
      _showSnackBar('Please enter a valid quantity', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Send Inventory'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(icon: Icon(Icons.send), text: 'Send Items'),
            Tab(icon: Icon(Icons.history), text: 'Send History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSendTab(),
          _buildHistoryTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showSendDialog,
        child: Icon(Icons.add),
        backgroundColor: Colors.teal,
      ),
    );
  }

  Widget _buildSendTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Sent',
                  '${sentInventoryItems.length}',
                  Icons.send,
                  Colors.blue,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Pending',
                  '${sentInventoryItems.where((i) => i.status == 'Pending').length}',
                  Icons.pending,
                  Colors.orange,
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          // Recent sent items
          Text(
            'Recent Sent Items',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 16),

          Expanded(
            child: sentInventoryItems.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.send, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No items sent yet',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                  SizedBox(height: 8),
                  Text('Tap the + button to send inventory',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                ],
              ),
            )
                : ListView.builder(
              itemCount: sentInventoryItems.take(10).length,
              itemBuilder: (context, index) {
                final item = sentInventoryItems[index];
                return _buildSentItemCard(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            onChanged: _searchItems,
            decoration: InputDecoration(
              labelText: 'Search sent items...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
          ),

          SizedBox(height: 16),

          // History List
          Expanded(
            child: _filteredItems.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No send history found',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                ],
              ),
            )
                : ListView.builder(
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                return _buildSentItemCard(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSentItemCard(SendInventoryItem item) {
    Color statusColor;
    IconData statusIcon;

    switch (item.status) {
      case 'Received':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'Rejected':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
      case 'Returned':
        statusColor = Colors.orange;
        statusIcon = Icons.keyboard_return;
        break;
      default:
        statusColor = Colors.blue;
        statusIcon = Icons.pending;
    }

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.1),
          child: Icon(statusIcon, color: statusColor),
        ),
        title: Text(
          '${item.partName} (${item.partNumber})',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text('Quantity: ${item.quantity}'),
            Text('Sent by: ${item.sentBy}'),
            Text(
              '${item.timestamp.day}/${item.timestamp.month}/${item.timestamp.year} '
                  '${item.timestamp.hour.toString().padLeft(2, '0')}:'
                  '${item.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            item.status,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        isThreeLine: true,
      ),
    );
  }
}