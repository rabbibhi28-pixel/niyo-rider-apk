import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'NEXT_PUBLIC_SUPABASE_URL=https://wcnenndwvglgsykwelvd.supabase.co',
    anonKey: 'NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=sb_publishable_T3jzSrLIM_8uTHY3KWDhNw_TR7M8Bvt',
  );
  runApp(NiyoRiderApp());
}

class NiyoRiderApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Niyo Rider',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: RiderHome(),
    );
  }
}

class RiderHome extends StatefulWidget {
  @override
  _RiderHomeState createState() => _RiderHomeState();
}

class _RiderHomeState extends State<RiderHome> {
  bool isOnline = false;
  List orders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    final res = await Supabase.instance.client
        .from('orders')
        .select()
        .eq('status', 'new')
        .order('created_at', ascending: false);
    setState(() { orders = res; });
  }

  Future<void> acceptOrder(String id) async {
    await Supabase.instance.client
        .from('orders')
        .update({'status': 'accepted'})
        .eq('id', id);
    loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Niyo Rider')),
      body: Column(
        children: [
          SwitchListTile(
            title: Text(isOnline ? 'ONLINE' : 'OFFLINE'),
            value: isOnline,
            onChanged: (v) => setState(() => isOnline = v),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (c, i) {
                final o = orders[i];
                return Card(
                  child: ListTile(
                    title: Text(o['customer_name'] ?? 'Order'),
                    subtitle: Text('Total: ${o['total_amount'] ?? ''}'),
                    trailing: ElevatedButton(
                      child: Text('Accept'),
                      onPressed: () => acceptOrder(o['id'].toString()),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.refresh),
        onPressed: loadOrders,
      ),
    );
  }
}
