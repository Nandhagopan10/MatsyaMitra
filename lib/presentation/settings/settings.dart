import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _useMetric = true;
  bool _enableNotifications = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: theme.colorScheme.primary,
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Use metric units'),
              value: _useMetric,
              onChanged: (v) => setState(() => _useMetric = v),
            ),
            SwitchListTile(
              title: const Text('Enable notifications'),
              value: _enableNotifications,
              onChanged: (v) => setState(() => _enableNotifications = v),
            ),
            ListTile(
              leading: const Icon(Icons.map),
              title: const Text('Map settings'),
              onTap: () {},
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
