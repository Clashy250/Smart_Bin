import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_bin1/models/thingspeak_feed.dart';
import 'package:smart_bin1/screens/analytics/analytics_page.dart';
import 'package:smart_bin1/screens/view_all_bins/view_all_bins_page.dart';
import 'package:smart_bin1/services/thingspeak_service.dart';
import 'map_view.dart';
import '../bins/add_bin_page.dart';
import '../users/add_user_page.dart';
import '../../services/auth_service.dart';
import '../landing/landing_page.dart';

class DashboardPage extends StatefulWidget {
  final String userName;
  final String email;

  const DashboardPage({super.key, required this.userName, required this.email});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<ThingSpeakFeed>> _feeds;

  @override
  void initState() {
    super.initState();
    _feeds = ThingSpeakService().fetchFeeds();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.email == 'admin@smartbin.com';
    final screenSize = MediaQuery.of(context).size;

    final greeting = isAdmin
        ? "Welcome back, Admin!"
        : "Good morning, ${widget.userName}!";

    // NOTE: Hardcoded 'metrics' and 'alerts' variables removed for cleanup.

    // Define quickActions with proper typing
    final List<Map<String, dynamic>> quickActions = [
      if (isAdmin) ...[
        {
          "title": "View All Bins",
          "icon": Icons.view_list,
          "color": Colors.blue,
          "page": const ViewAllBinsPage(),
        },
        {
          "title": "Analytics",
          "icon": Icons.analytics,
          "color": Colors.purple,
          "page": const AnalyticsPage(),
        },
        {
          "title": "Add Bin",
          "icon": Icons.add_location_alt,
          "color": Colors.teal,
          "page": const AddBinPage(),
        },
        {
          "title": "Add User",
          "icon": Icons.person_add,
          "color": Colors.indigo,
          "page": const AddUserPage(),
        },
        {"title": "Schedule", "icon": Icons.schedule, "color": Colors.green},
        {
          "title": "Map View",
          "icon": Icons.map,
          "color": Colors.red,
          "page": MapViewPage(title: 'All Smart Bins', bins: _feeds),
        },
      ] else ...[
        {"title": "My Bins", "icon": Icons.delete, "color": Colors.blue},
        {
          "title": "Report Issue",
          "icon": Icons.report_problem,
          "color": Colors.orange,
        },
        {"title": "Schedule", "icon": Icons.schedule, "color": Colors.green},
        {
          "title": "Map View",
          "icon": Icons.map,
          "color": Colors.red,
          "page": MapViewPage(title: 'My Assigned Bins', bins: _feeds),
        },
      ],
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          // App Bar with gradient
          SliverAppBar(
            expandedHeight: screenSize.height * 0.2,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.blue.shade600, Colors.green.shade600],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(screenSize.width * 0.05),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  greeting,
                                  style: TextStyle(
                                    fontSize:
                                        _getResponsiveFontSize(screenSize) *
                                        1.2,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "Here's your waste management overview",
                                  style: TextStyle(
                                    fontSize:
                                        _getResponsiveFontSize(screenSize) *
                                        0.8,
                                    color: Colors.white.withAlpha(
                                      (0.9 * 255).round(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            CircleAvatar(
                              backgroundColor: Colors.white,
                              child: Icon(
                                isAdmin
                                    ? Icons.admin_panel_settings
                                    : Icons.person,
                                color: Colors.blue.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () {
                  Provider.of<AuthService>(context, listen: false).logout();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LandingPage(),
                    ),
                  );
                },
              ),
            ],
          ),

          // Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(screenSize.width * 0.04),
              child: Column(
                children: [
                  // NEW REPORT CARD
                  SizedBox(height: screenSize.height * 0.02),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: screenSize.width * 0.05,
                        vertical: screenSize.height * 0.015,
                      ),
                      leading: Icon(
                        Icons.insert_chart_outlined,
                        color: Colors.teal,
                        size: screenSize.width * 0.08,
                      ),
                      title: Text(
                        "Report",
                        style: TextStyle(
                          fontSize:
                              _getResponsiveFontSize(screenSize) * 1.2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                          "View detailed status, historical data, and overall system report."),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: _getResponsiveFontSize(screenSize) * 0.8,
                        color: Colors.grey,
                      ),
                      onTap: () {
                        // Assuming the Report card should navigate to the Analytics page.
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AnalyticsPage(),
                          ),
                        );
                      },
                    ),
                  ),

                  // Quick Actions
                  SizedBox(height: screenSize.height * 0.04),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenSize.width * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Quick Actions",
                          style: TextStyle(
                            fontSize: _getResponsiveFontSize(screenSize) * 1.1,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: screenSize.height * 0.02),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: screenSize.width < 600 ? 2 : 4,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            childAspectRatio: 2.5,
                          ),
                          itemCount: quickActions.length,
                          itemBuilder: (context, index) {
                            final action = quickActions[index];
                            return ElevatedButton.icon(
                              onPressed: () {
                                if (action.containsKey('page')) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => action['page'],
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                action['icon'] as IconData,
                                size: _getResponsiveFontSize(screenSize) * 0.9,
                              ),
                              label: Text(
                                action['title'] as String,
                                style: TextStyle(
                                  fontSize:
                                      _getResponsiveFontSize(screenSize) * 0.8,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: action['color'] as Color,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 3,
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenSize.width * 0.03,
                                  vertical: screenSize.height * 0.02,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenSize.height * 0.04),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getResponsiveFontSize(Size screenSize) {
    if (screenSize.width < 350) {
      return 14;
    } else if (screenSize.width < 600) {
      return 16;
    } else if (screenSize.width < 900) {
      return 18;
    } else {
      return 20;
    }
  }

  // NOTE: Helper methods _getAlertColor, _getAlertIconColor, and _buildMetricsGrid have been removed.
}