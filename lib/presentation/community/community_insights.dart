import 'package:flutter/material.dart';

class CommunityInsightsPage extends StatelessWidget {
  const CommunityInsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Insights'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Community Insights',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'This screen will show community-submitted reports, trends, and tips.',
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: const [
                  ListTile(
                    leading: Icon(Icons.forum),
                    title: Text('Tide observations near Pier 4'),
                    subtitle: Text('Shared by: fisher_raj · 2h ago'),
                  ),
                  ListTile(
                    leading: Icon(Icons.trending_up),
                    title: Text('Best bait trends this week'),
                    subtitle: Text('Shared by: marina_maya · yesterday'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
