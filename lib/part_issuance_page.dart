import 'package:flutter/material.dart';

class Item {
  final String itemName;
  final String itemNumber;
  final int itemQuantity;

  Item({
    required this.itemName,
    required this.itemNumber,
    required this.itemQuantity,
  });
}

class Request {
  final String staffId;
  final String staffName;
  final List<Item> reqList;
  final DateTime timestamp;

  Request({
    required this.staffId,
    required this.staffName,
    required this.reqList,
    required this.timestamp,
  });

  int get totalQuantity => reqList.fold(0, (sum, item) => sum + item.itemQuantity);
}

class PartIssuancePage extends StatefulWidget {
  @override
  _PartIssuancePageState createState() => _PartIssuancePageState();
}

class _PartIssuancePageState extends State<PartIssuancePage> {
  final TextEditingController _searchController = TextEditingController();
  List<Request> _requests = [];
  bool _showSuccessMessage = false;

  // Form controllers
  final _staffIdController = TextEditingController();
  final _staffNameController = TextEditingController();
  final _itemNameController = TextEditingController();
  final _itemNumberController = TextEditingController();
  final _itemQuantityController = TextEditingController();

  List<Item> _tempItems = [];

  // Get filtered requests based on search query
  List<Request> getFilteredRequests() {
    final keyword = _searchController.text.toLowerCase();
    if (keyword.isEmpty) return _requests;

    return _requests.where((request) {
      return request.staffId.toLowerCase().contains(keyword) ||
          request.staffName.toLowerCase().contains(keyword);
    }).toList();
  }

  bool get _isFormValid {
    return _staffIdController.text.isNotEmpty &&
        _staffNameController.text.isNotEmpty &&
        _tempItems.isNotEmpty;
  }

  void _addNewRequest() {
    _showSuccessMessage = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'New Request',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _staffIdController,
                  decoration: InputDecoration(
                    labelText: 'Staff ID',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setModalState(() {}),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _staffNameController,
                  decoration: InputDecoration(
                    labelText: 'Staff Name',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setModalState(() {}),
                ),
                SizedBox(height: 16),
                Text(
                  'Items Requested (${_tempItems.length})',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                if (_tempItems.isNotEmpty)
                  Column(
                    children: [
                      Container(
                        height: 150,
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _tempItems.length,
                          itemBuilder: (context, index) {
                            final item = _tempItems[index];
                            return Card(
                              child: ListTile(
                                leading: Text('${index + 1}'),
                                title: Text(item.itemName),
                                subtitle: Text(
                                  '${item.itemNumber} | Qty: ${item.itemQuantity}',
                                ),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _tempItems.removeAt(index);
                                    });
                                    setModalState(() {});
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 8),
                    ],
                  ),
                Divider(),
                Text(
                  'Add New Item',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _itemNameController,
                        decoration: InputDecoration(
                          labelText: 'Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _itemNumberController,
                        decoration: InputDecoration(
                          labelText: 'Number',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _itemQuantityController,
                        decoration: InputDecoration(
                          labelText: 'Quantity',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (_itemNameController.text.isNotEmpty &&
                        _itemNumberController.text.isNotEmpty &&
                        _itemQuantityController.text.isNotEmpty) {
                      setState(() {
                        _tempItems.add(
                          Item(
                            itemName: _itemNameController.text,
                            itemNumber: _itemNumberController.text,
                            itemQuantity: int.tryParse(_itemQuantityController.text) ?? 1,
                          ),
                        );
                        _itemNameController.clear();
                        _itemNumberController.clear();
                        _itemQuantityController.clear();
                      });
                      setModalState(() {});
                    }
                  },
                  child: Text('Add Item'),
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isFormValid ? _saveRequest : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFormValid
                          ? Theme.of(context).primaryColor
                          : Colors.grey[400],
                    ),
                    child: Text(
                      'SUBMIT REQUEST',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  void _saveRequest() {
    final newRequest = Request(
      staffId: _staffIdController.text,
      staffName: _staffNameController.text,
      reqList: List.from(_tempItems),
      timestamp: DateTime.now(),
    );

    setState(() {
      _requests.insert(0, newRequest);
      _showSuccessMessage = true;
      _tempItems.clear();
      _staffIdController.clear();
      _staffNameController.clear();
      Future.delayed(Duration(seconds: 2), () {
        if (mounted) setState(() => _showSuccessMessage = false);
      });
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredRequests = getFilteredRequests();

    return Scaffold(
      appBar: AppBar(
        title: Text('Stock Issuance'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _addNewRequest,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Search requests...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() {}),
                ),
              ),
              Expanded(
                child: filteredRequests.isEmpty
                    ? Center(
                  child: Text('No requests found'),
                )
                    : ListView.builder(
                  itemCount: filteredRequests.length,
                  itemBuilder: (context, index) {
                    final request = filteredRequests[index];
                    return Card(
                      margin: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  request.staffName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  request.staffId,
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              '${request.totalQuantity} items requested',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            Divider(),
                            Column(
                              children: request.reqList.map(
                                    (item) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4.0,
                                  ),
                                  child: Row(
                                    children: [
                                      Text('•'),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(item.itemName),
                                      ),
                                      Text('${item.itemNumber}'),
                                      SizedBox(width: 16),
                                      Text('x${item.itemQuantity}',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ).toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_showSuccessMessage)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Request submitted successfully!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _staffIdController.dispose();
    _staffNameController.dispose();
    _itemNameController.dispose();
    _itemNumberController.dispose();
    _itemQuantityController.dispose();
    super.dispose();
  }
}