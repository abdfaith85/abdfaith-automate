/// شاشة التكاملات: التكاملات الخمسة وحالة كل منها.
/// Integrations screen: the five integrations and each one's status.
/// Original code.
library;

import 'package:flutter/material.dart';

import '../models/integration.dart';
import '../services/api_client.dart';

class IntegrationsScreen extends StatefulWidget {
  const IntegrationsScreen({
    super.key,
    required this.api,
    required this.arabic,
  });

  final ApiClient api;
  final bool arabic;

  @override
  State<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends State<IntegrationsScreen> {
  List<Integration>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.api.listIntegrations();
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Color _statusColor(IntegrationStatus s) {
    return switch (s) {
      IntegrationStatus.connected => Colors.green,
      IntegrationStatus.demo => Colors.orange,
      IntegrationStatus.notConnected => Colors.red,
      IntegrationStatus.unknown => Colors.grey,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    final items = _items;
    if (_error != null) {
      return Center(child: Text(_error!, textDirection: TextDirection.ltr));
    }
    if (items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _statusColor(item.status).withOpacity(0.15),
                child: Icon(Icons.link,
                    color: _statusColor(item.status)),
              ),
              title: Text(item.name(ar)),
              subtitle: Text(item.description(ar)),
              trailing: Chip(
                label: Text(
                  ar ? item.status.labelAr() : item.status.labelEn(),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}

