import 'package:flutter/material.dart';
import '../core/api.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List items = [];
  Future<void> load() async {
    final res = await ApiClient.instance.dio.get('/notifications');
    setState(() => items = res.data);
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: load,
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (c, i) => ListTile(
          title: Text(items[i]['title'] ?? ''),
          subtitle: Text(items[i]['body'] ?? ''),
        ),
      ),
    );
  }
}
