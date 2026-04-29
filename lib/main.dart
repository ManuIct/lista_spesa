import 'package:flutter/material.dart';

void main() => runApp(ShoppingApp());

class ShoppingApp extends StatefulWidget {
  const ShoppingApp({super.key});

  @override
  _ShoppingAppState createState() => _ShoppingAppState();
}

class _ShoppingAppState extends State<ShoppingApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode 
          ? ThemeData.dark(useMaterial3: true).copyWith(colorScheme: ColorScheme.dark(primary: Colors.deepPurpleAccent)) 
          : ThemeData.light(useMaterial3: true).copyWith(colorScheme: ColorScheme.light(primary: Colors.deepPurpleAccent)),
      home: ShoppingListScreen(
        isDarkMode: _isDarkMode,
        onThemeChanged: (val) => setState(() => _isDarkMode = val),
      ),
    );
  }
}

class ShoppingListScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const ShoppingListScreen({super.key, required this.isDarkMode, required this.onThemeChanged});

  @override
  _ShoppingListScreenState createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final List<Map<String, dynamic>> _items = []; 
  final TextEditingController _controller = TextEditingController();
  bool _isUrgent = false;

  void _addItem() {
    if (_controller.text.isNotEmpty) {
      setState(() {
        _items.insert(0, {'title': _controller.text, 'urgent': _isUrgent});
        _controller.clear();
        _isUrgent = false;
      });
    }
  }

  void _showAppInfo() {
    showAboutDialog(
      context: context,
      applicationName: 'La Mia Spesa',
      applicationVersion: '1.2.0',
      applicationIcon: Icon(Icons.shopping_bag_rounded, size: 50, color: Colors.deepPurpleAccent),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text("Un'app fluida e moderna per gestire i tuoi acquisti quotidiani senza distrazioni."),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('La Mia Spesa', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep_outlined),
            onPressed: () => setState(() => _items.clear()),
          )
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurpleAccent, Colors.blueAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.shopping_basket_rounded, size: 40, color: Colors.deepPurpleAccent),
              ),
              accountName: Text("Gestore Liste", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              accountEmail: Text("Prodotti attuali: ${_items.length}"),
            ),
            ListTile(
              leading: Icon(Icons.playlist_add_check_rounded),
              title: Text("Lista della spesa"),
              onTap: () => Navigator.pop(context),
            ),
            Divider(),
            SwitchListTile(
              secondary: Icon(Icons.dark_mode_rounded),
              title: Text("Modalità Notte"),
              value: widget.isDarkMode,
              onChanged: (val) {
                widget.onThemeChanged(val);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.info_outline_rounded),
              title: Text("Informazioni App"),
              onTap: () {
                Navigator.pop(context);
                _showAppInfo();
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Header con design moderno
          Container(
            padding: EdgeInsets.fromLTRB(20, 5, 20, 25),
            decoration: BoxDecoration(
              color: Theme.of(context).appBarTheme.backgroundColor ?? Colors.deepPurpleAccent,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 8))],
            ),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextField(
                    controller: _controller,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Cosa vuoi comprare?',
                      hintStyle: TextStyle(color: Colors.white70),
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: Icon(Icons.add_circle, color: Colors.white, size: 35),
                        onPressed: _addItem,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Alta priorità", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Switch(
                      value: _isUrgent,
                      activeThumbColor: Colors.orangeAccent,
                      onChanged: (val) => setState(() => _isUrgent = val),
                    ),
                  ],
                )
              ],
            ),
          ),
          // Lista con Card stilizzate
          Expanded(
            child: _items.isEmpty
                ? Center(child: Icon(Icons.shopping_cart_outlined, size: 100, color: Colors.grey.withOpacity(0.3)))
                : ListView.builder(
                    padding: EdgeInsets.only(top: 15, bottom: 20),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Dismissible(
                        key: UniqueKey(),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => setState(() => _items.removeAt(index)),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: 25),
                          color: Colors.redAccent,
                          child: Icon(Icons.delete_forever, color: Colors.white, size: 30),
                        ),
                        child: Card(
                          margin: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          elevation: 3,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          child: ListTile(
                            leading: Icon(
                              item['urgent'] ? Icons.warning_amber_rounded : Icons.radio_button_unchecked,
                              color: item['urgent'] ? Colors.red : Colors.deepPurpleAccent,
                            ),
                            title: Text(item['title'], style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17)),
                            subtitle: item['urgent'] ? Text("Urgente", style: TextStyle(color: Colors.red, fontSize: 12)) : null,
                            trailing: Icon(Icons.chevron_right, color: Colors.grey[300]),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}