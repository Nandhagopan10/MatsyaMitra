import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../core/app_export.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: theme.colorScheme.primary,
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 48, child: Icon(Icons.person, size: 48)),
            SizedBox(height: 2.h),
            Text('Fisherman Name', style: theme.textTheme.headlineSmall),
            SizedBox(height: 1.h),
            Text('Location: Vizhinjam', style: theme.textTheme.bodyLarge),
            SizedBox(height: 2.h),
            ListTile(
              leading: Icon(Icons.email),
              title: Text('Email'),
              subtitle: Text('you@example.com'),
            ),
            ListTile(
              leading: Icon(Icons.phone),
              title: Text('Phone'),
              subtitle: Text('+91 98765 43210'),
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.settings),
                child: const Text('Edit Settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
