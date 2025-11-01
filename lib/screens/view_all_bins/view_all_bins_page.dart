import 'package:flutter/material.dart';
import 'package:smart_bin1/services/thingspeak_service.dart';
import 'package:smart_bin1/models/thingspeak_feed.dart';
import 'package:intl/intl.dart';

class ViewAllBinsPage extends StatefulWidget {
  const ViewAllBinsPage({super.key});

  @override
  State<ViewAllBinsPage> createState() => _ViewAllBinsPageState();
}

class _ViewAllBinsPageState extends State<ViewAllBinsPage> {
  final ThingSpeakService _thingSpeakService = ThingSpeakService();
  late Future<List<ThingSpeakFeed>> _feedsFuture;

  Color _getFillLevelColor(double level) {
    if (level >= 80) {
      return Colors.red;
    } else if (level >= 50) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  @override
  void initState() {
    super.initState();
    _feedsFuture = _thingSpeakService.fetchFeeds();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Bins')),
      body: FutureBuilder<List<ThingSpeakFeed>>(
        future: _feedsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: \${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No data available.'));
          } else {
            final feeds = snapshot.data!;
            return ListView.builder(
              itemCount: feeds.length,
              itemBuilder: (context, index) {
                final feed = feeds[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8.0),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.blue,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bin ID: ${feed.field1 ?? feed.entryId.toString()}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Last Updated: ${DateFormat('MMM dd, yyyy HH:mm').format(feed.createdAt)}',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        LinearProgressIndicator(
                          value:
                              (double.tryParse(feed.field2 ?? '0') ?? 0) / 100,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getFillLevelColor(
                              double.tryParse(feed.field2 ?? '0') ?? 0,
                            ),
                          ),
                          minHeight: 10,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Fill Level: ${feed.field2 ?? '0'}%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
