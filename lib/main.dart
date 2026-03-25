import 'package:flutter/material.dart';
import 'stock_inquiry_page.dart';
import 'part_issuance_page.dart';
import 'inventory_adjustment_page.dart';
import 'low_stock_alert_page.dart';
import 'send_inventory_page.dart';

void main() {
  runApp(InventoryApp());
}

class InventoryApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventory Management',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      home: InventoryDashboard(),
      routes: {
        '/stockInquiry': (context) => StockInquiryPage(),
        '/partIssuance': (context) => PartIssuancePage(),
        '/inventoryAdjustment': (context) => InventoryAdjustmentPage(),
        '/lowStockAlert': (context) => LowStockAlertPage(),
        '/sendInventory': (context) => SendInventoryPage(),
      },
    );
  }
}

class InventoryDashboard extends StatefulWidget {
  @override
  _InventoryDashboardState createState() => _InventoryDashboardState();
}

class _InventoryDashboardState extends State<InventoryDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _bottomPages = [
    Center(child: Text('Inventory Page')),
    Center(child: Text('Driver Requests Page')),
    Center(child: Text('Incoming Stock Page')),
    Center(child: Text('History Page')),
    Center(child: Text('Profile Page')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal.shade600,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.inventory_2_outlined, size: 28, color: Colors.white),
                SizedBox(width: 10),
                Text('Inventory', style: TextStyle(fontSize: 20)),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.notifications_none, color: Colors.white),
                  onPressed: () {},
                ),
                IconButton(
                  icon: Icon(Icons.account_circle, color: Colors.white),
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [
                  _buildModuleButton(context, icon: Icons.search, label: 'Check Inventory', route: '/stockInquiry'),
                  _buildModuleButton(context, icon: Icons.outbox, label: 'Issue Parts', route: '/partIssuance'),
                  _buildModuleButton(context, icon: Icons.send, label: 'Send Inventory', route: '/sendInventory'),
                  _buildModuleButton(context, icon: Icons.move_to_inbox, label: 'Receive Inventory', route: '/inventoryAdjustment'),
                  _buildModuleButton(context, icon: Icons.warning, label: 'Low Stock Alert', route: '/lowStockAlert'),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: _bottomPages[_selectedIndex],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Inventory'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Request Item'),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: 'Ship Item'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildModuleButton(BuildContext context, {required IconData icon, required String label, required String route}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(16),
        backgroundColor: Colors.teal.shade600,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 5,
      ),
      onPressed: () => Navigator.pushNamed(context, route),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40),
          SizedBox(height: 10),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}