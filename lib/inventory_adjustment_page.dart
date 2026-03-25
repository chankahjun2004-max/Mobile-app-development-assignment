import 'package:flutter/material.dart';
import 'send_inventory_page.dart';

// Reusing the Part model from stock_inquiry_page.dart
class Part {
  final String name;
  final String number;
  final String category;
  int quantity; // Made mutable for adjustments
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

// Adjustment record model
class AdjustmentRecord {
  final String partNumber;
  final String partName;
  final int previousQuantity;
  final int newQuantity;
  final int adjustmentAmount;
  final String reason;
  final DateTime timestamp;
  final String adjustedBy;

  AdjustmentRecord({
    required this.partNumber,
    required this.partName,
    required this.previousQuantity,
    required this.newQuantity,
    required this.adjustmentAmount,
    required this.reason,
    required this.timestamp,
    required this.adjustedBy,
  });
}

// Dummy data - in real app this would come from a database
List<Part> inventoryParts = [
  Part(name: 'Brake Pad', number: 'BP001', category: 'Brakes', quantity: 12, location: 'A1-Shelf3', price: 80.0),
  Part(name: 'Oil Filter', number: 'OF002', category: 'Engine', quantity: 5, location: 'B2-Shelf1', price: 25.0),
  Part(name: 'Spark Plug', number: 'SP003', category: 'Ignition', quantity: 18, location: 'C3-Shelf2', price: 15.0),
  Part(name: 'Air Filter', number: 'AF004', category: 'Engine', quantity: 0, location: 'B1-Shelf4', price: 30.0),
  Part(name: 'Transmission Oil', number: 'TO005', category: 'Transmission', quantity: 8, location: 'D2-Shelf1', price: 45.0),
  Part(name: 'Battery', number: 'BT006', category: 'Electrical', quantity: 3, location: 'E1-Shelf2', price: 120.0),
];

List<AdjustmentRecord> adjustmentHistory = [];

class InventoryAdjustmentPage extends StatefulWidget {
  @override
  _InventoryAdjustmentPageState createState() => _InventoryAdjustmentPageState();
}

class _InventoryAdjustmentPageState extends State<InventoryAdjustmentPage> with TickerProviderStateMixin {
  late TabController _tabController;
  TextEditingController _searchController = TextEditingController();
  List<SendInventoryItem> _filteredSentItems = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _filteredSentItems = List.from(sentInventoryItems);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _searchSentItems(String query) {
    setState(() {
      _filteredSentItems = sentInventoryItems.where((item) {
        return item.partName.toLowerCase().contains(query.toLowerCase()) ||
            item.partNumber.toLowerCase().contains(query.toLowerCase()) ||
            item.status.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  void _processInventoryAction(SendInventoryItem sentItem, String action) {
    if (action == 'Receive') {
      // Direct confirmation for receive
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Receive Inventory'),
            content: Text('Are you sure you want to receive ${sentItem.partName} (${sentItem.partNumber})?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  _confirmAction(sentItem, action, '');
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text('Confirm'),
              ),
            ],
          );
        },
      );
    } else {
      // Show reason input dialog for reject/return
      _showReasonDialog(sentItem, action);
    }
  }

  void _showReasonDialog(SendInventoryItem sentItem, String action) {
    final TextEditingController reasonController = TextEditingController();
    String selectedReason = action == 'Reject' ? 'Quality Issue' : 'Wrong Item';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('$action Inventory'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Item: ${sentItem.partName} (${sentItem.partNumber})'),
                    Text('Quantity: ${sentItem.quantity}'),
                    SizedBox(height: 16),

                    // Predefined reasons dropdown
                    DropdownButtonFormField<String>(
                      value: selectedReason,
                      decoration: InputDecoration(
                        labelText: 'Reason for $action',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: action == 'Reject'
                          ? [
                        DropdownMenuItem(value: 'Quality Issue', child: Text('Quality Issue')),
                        DropdownMenuItem(value: 'Damaged in Transit', child: Text('Damaged in Transit')),
                        DropdownMenuItem(value: 'Wrong Specification', child: Text('Wrong Specification')),
                        DropdownMenuItem(value: 'Expired/Old Stock', child: Text('Expired/Old Stock')),
                        DropdownMenuItem(value: 'Duplicate Order', child: Text('Duplicate Order')),
                        DropdownMenuItem(value: 'Other', child: Text('Other (specify below)')),
                      ]
                          : [
                        DropdownMenuItem(value: 'Wrong Item', child: Text('Wrong Item')),
                        DropdownMenuItem(value: 'Incorrect Quantity', child: Text('Incorrect Quantity')),
                        DropdownMenuItem(value: 'Not Needed', child: Text('Not Needed')),
                        DropdownMenuItem(value: 'Sender Request', child: Text('Sender Request')),
                        DropdownMenuItem(value: 'Storage Full', child: Text('Storage Full')),
                        DropdownMenuItem(value: 'Other', child: Text('Other (specify below)')),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          selectedReason = value!;
                        });
                      },
                    ),

                    SizedBox(height: 16),

                    // Additional reason text field
                    TextField(
                      controller: reasonController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: selectedReason == 'Other' ? 'Please specify reason' : 'Additional notes (optional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.note),
                        hintText: 'Enter detailed reason or notes...',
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
                  onPressed: () {
                    String finalReason = selectedReason;
                    if (reasonController.text.isNotEmpty) {
                      finalReason = selectedReason == 'Other'
                          ? reasonController.text
                          : '$selectedReason - ${reasonController.text}';
                    }

                    if (selectedReason == 'Other' && reasonController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please specify the reason'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    _confirmAction(sentItem, action, finalReason);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: action == 'Reject' ? Colors.red : Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Confirm $action'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmAction(SendInventoryItem sentItem, String action, String reason) {
    setState(() {
      // Update the sent item status
      final index = sentInventoryItems.indexWhere((item) =>
      item.partName == sentItem.partName &&
          item.partNumber == sentItem.partNumber &&
          item.timestamp == sentItem.timestamp);

      if (index != -1) {
        sentInventoryItems[index] = SendInventoryItem(
          partName: sentItem.partName,
          partNumber: sentItem.partNumber,
          quantity: sentItem.quantity,
          status: action == 'Receive' ? 'Received' :
          action == 'Reject' ? 'Rejected' : 'Returned',
          timestamp: sentItem.timestamp,
          sentBy: sentItem.sentBy,
        );
      }

      // If received, update inventory quantity
      if (action == 'Receive') {
        final partIndex = inventoryParts.indexWhere((part) =>
        part.name == sentItem.partName && part.number == sentItem.partNumber);

        if (partIndex != -1) {
          final previousQuantity = inventoryParts[partIndex].quantity;
          inventoryParts[partIndex].quantity += sentItem.quantity;

          // Add to adjustment history
          adjustmentHistory.insert(0, AdjustmentRecord(
            partNumber: sentItem.partNumber,
            partName: sentItem.partName,
            previousQuantity: previousQuantity,
            newQuantity: inventoryParts[partIndex].quantity,
            adjustmentAmount: sentItem.quantity,
            reason: 'Received from Send Inventory',
            timestamp: DateTime.now(),
            adjustedBy: 'Current User',
          ));
        } else {
          // If part doesn't exist, create new part
          final newPart = Part(
            name: sentItem.partName,
            number: sentItem.partNumber,
            category: 'General', // Default category
            quantity: sentItem.quantity,
            location: 'TBD', // To be determined
            price: 0.0, // Default price
          );

          inventoryParts.add(newPart);

          // Add to adjustment history
          adjustmentHistory.insert(0, AdjustmentRecord(
            partNumber: sentItem.partNumber,
            partName: sentItem.partName,
            previousQuantity: 0,
            newQuantity: sentItem.quantity,
            adjustmentAmount: sentItem.quantity,
            reason: 'New Part Received from Send Inventory',
            timestamp: DateTime.now(),
            adjustedBy: 'Current User',
          ));
        }
      } else {
        // Add rejection/return to history with detailed reason
        String historyReason = action == 'Reject'
            ? 'Inventory Rejected: ${reason.isEmpty ? 'No reason provided' : reason}'
            : 'Inventory Returned: ${reason.isEmpty ? 'No reason provided' : reason}';

        adjustmentHistory.insert(0, AdjustmentRecord(
          partNumber: sentItem.partNumber,
          partName: sentItem.partName,
          previousQuantity: 0,
          newQuantity: 0,
          adjustmentAmount: 0,
          reason: historyReason,
          timestamp: DateTime.now(),
          adjustedBy: 'Current User',
        ));
      }

      _filteredSentItems = List.from(sentInventoryItems);
    });

    String message = action == 'Receive' ? 'Inventory received successfully' :
    action == 'Reject' ? 'Inventory rejected' : 'Inventory returned';
    Color color = action == 'Receive' ? Colors.green :
    action == 'Reject' ? Colors.red : Colors.orange;

    _showSnackBar(message, color);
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
        title: Text('Inventory Adjustment'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(icon: Icon(Icons.inbox), text: 'Incoming Items'),
            Tab(icon: Icon(Icons.history), text: 'Adjustment History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildIncomingItemsTab(),
          _buildAdjustmentHistoryTab(),
        ],
      ),
    );
  }

  Widget _buildIncomingItemsTab() {
    final pendingItems = sentInventoryItems.where((item) => item.status == 'Pending').toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            onChanged: _searchSentItems,
            decoration: InputDecoration(
              labelText: 'Search incoming items...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
          ),

          SizedBox(height: 16),

          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Pending',
                  '${pendingItems.length}',
                  Icons.pending,
                  Colors.orange,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Total Items',
                  '${pendingItems.fold(0, (sum, item) => sum + item.quantity)}',
                  Icons.inventory,
                  Colors.blue,
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          // Incoming Items List
          Expanded(
            child: pendingItems.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No pending incoming items',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                ],
              ),
            )
                : ListView.builder(
              itemCount: pendingItems.length,
              itemBuilder: (context, index) {
                final item = pendingItems[index];
                return _buildIncomingItemCard(item);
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

  Widget _buildIncomingItemCard(SendInventoryItem item) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Colors.blue[100],
          child: Icon(Icons.inbox, color: Colors.blue),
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.keyboard_return, color: Colors.orange),
              onPressed: () => _processInventoryAction(item, 'Return'),
              tooltip: 'Return',
            ),
            IconButton(
              icon: Icon(Icons.cancel, color: Colors.red),
              onPressed: () => _processInventoryAction(item, 'Reject'),
              tooltip: 'Reject',
            ),
            ElevatedButton.icon(
              onPressed: () => _processInventoryAction(item, 'Receive'),
              icon: Icon(Icons.check, size: 16),
              label: Text('Receive'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildAdjustmentHistoryTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // History Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        '${adjustmentHistory.length}',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                      ),
                      Text('Total Actions'),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        '${adjustmentHistory.where((a) => a.reason.contains('Received')).length}',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      Text('Received'),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        '${adjustmentHistory.where((a) => a.reason.contains('Rejected') || a.reason.contains('Returned')).length}',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                      Text('Rejected/Returned'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 16),

          // History List
          Expanded(
            child: adjustmentHistory.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No adjustment history yet',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                ],
              ),
            )
                : ListView.builder(
              itemCount: adjustmentHistory.length,
              itemBuilder: (context, index) {
                final record = adjustmentHistory[index];
                return _buildAdjustmentHistoryCard(record);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustmentHistoryCard(AdjustmentRecord record) {
    bool isReceived = record.reason.contains('Received');
    bool isRejected = record.reason.contains('Rejected');
    bool isReturned = record.reason.contains('Returned');

    Color cardColor;
    IconData cardIcon;

    if (isReceived) {
      cardColor = Colors.green;
      cardIcon = Icons.check_circle;
    } else if (isRejected) {
      cardColor = Colors.red;
      cardIcon = Icons.cancel;
    } else if (isReturned) {
      cardColor = Colors.orange;
      cardIcon = Icons.keyboard_return;
    } else {
      cardColor = Colors.blue;
      cardIcon = Icons.info;
    }

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cardColor.withOpacity(0.1),
          child: Icon(cardIcon, color: cardColor),
        ),
        title: Text('${record.partName} (${record.partNumber})'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isReceived)
              Text('${record.previousQuantity} → ${record.newQuantity}')
            else
              Text('No quantity change'),
            Text('Reason: ${record.reason}'),
            Text('By: ${record.adjustedBy}'),
            Text(
              '${record.timestamp.day}/${record.timestamp.month}/${record.timestamp.year} '
                  '${record.timestamp.hour.toString().padLeft(2, '0')}:'
                  '${record.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: cardColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isReceived ? '+${record.adjustmentAmount}' :
            isRejected ? 'REJECTED' :
            isReturned ? 'RETURNED' : '0',
            style: TextStyle(
              color: cardColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        isThreeLine: true,
      ),
    );
  }
}