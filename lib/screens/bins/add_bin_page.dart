import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_bin1/models/thingspeak_feed.dart';
import 'package:smart_bin1/models/registered_bin.dart';
import 'package:smart_bin1/services/thingspeak_service.dart';

class AddBinPage extends StatefulWidget {
  const AddBinPage({super.key});

  @override
  State<AddBinPage> createState() => _AddBinPageState();
}

class _AddBinPageState extends State<AddBinPage> {
  final ThingSpeakService _service = ThingSpeakService();
  late Future<List<ThingSpeakFeed>> _feedsFuture;
  bool _saving = false;
  Set<String> _registeredIds = {};
  String? _selectedId;

  static const _prefsKey = 'registered_bins';

  @override
  void initState() {
    super.initState();
    _feedsFuture = _service.fetchFeeds();
    _loadRegisteredIds();
  }

  Future<void> _loadRegisteredIds() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_prefsKey) ?? [];
    final ids = <String>{};
    for (var s in existing) {
      try {
        final Map<String, dynamic> m = json.decode(s);
        final id = (m['id'] as String?) ?? '';
        if (id.isNotEmpty) ids.add(id);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() => _registeredIds = ids);
  }

  Future<void> _saveRegisteredBin(RegisteredBin bin) async {
    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_prefsKey) ?? [];
    // encode as JSON strings
    existing.add(json.encode(bin.toJson()));
    await prefs.setStringList(_prefsKey, existing);
    if (!mounted) return;
    // update local registered ids
    setState(() {
      _saving = false;
      _registeredIds.add(bin.id);
      // clear selection if it was the one added
      if (_selectedId == bin.id) _selectedId = null;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Bin ${bin.id} saved')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Bin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location),
            onPressed: (_saving || _selectedId == null)
                ? null
                : () async {
                    // find the selected feed and add
                    final feeds = await _feedsFuture;
                    if (!mounted) return;
                    final feedMap = <String, ThingSpeakFeed>{};
                    for (var f in feeds) {
                      final id =
                          (f.field1 != null && f.field1!.trim().isNotEmpty)
                          ? f.field1!.trim()
                          : f.entryId.toString();
                      feedMap[id] = f;
                    }
                    final id = _selectedId!;
                    final f = feedMap[id];
                    if (f == null) return;
                    final lat = double.tryParse(f.field4 ?? '0') ?? 0;
                    final lng = double.tryParse(f.field5 ?? '0') ?? 0;
                    if (lat == 0 && lng == 0) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Invalid coordinates, cannot add.'),
                        ),
                      );
                      return;
                    }
                    if (_registeredIds.contains(id)) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Bin $id is already registered'),
                        ),
                      );
                      return;
                    }
                    final bin = RegisteredBin(
                      id: id,
                      latitude: lat,
                      longitude: lng,
                      addedAt: DateTime.now(),
                    );
                    await _saveRegisteredBin(bin);
                  },
          ),
        ],
      ),
      body: FutureBuilder<List<ThingSpeakFeed>>(
        future: _feedsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: \\${snapshot.error}'));
          }

          final feeds = snapshot.data ?? [];
          // group by bin id (field1 or entryId)
          final Map<String, ThingSpeakFeed> latestByBin = {};
          for (var f in feeds) {
            final id = (f.field1 != null && f.field1!.trim().isNotEmpty)
                ? f.field1!.trim()
                : f.entryId.toString();
            latestByBin[id] = f;
          }

          final items = latestByBin.entries.toList();

          if (items.isEmpty) {
            return const Center(
              child: Text('No bins found in ThingSpeak feed'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final id = items[index].key;
              final f = items[index].value;
              final lat = double.tryParse(f.field4 ?? '0') ?? 0;
              final lng = double.tryParse(f.field5 ?? '0') ?? 0;
              final already = _registeredIds.contains(id);
              final selected = _selectedId == id;
              return Card(
                child: ListTile(
                  selected: selected,
                  selectedTileColor: Colors.green.shade50,
                  onTap: () {
                    if (already) return; // don't select already added
                    setState(() => _selectedId = id == _selectedId ? null : id);
                  },
                  title: Text(
                    'Bin ID: $id',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text('Latitude: $lat'),
                      Text('Longitude: $lng'),
                    ],
                  ),
                  trailing: already
                      ? Chip(label: Text('Added'))
                      : (selected
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              )
                            : null),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
