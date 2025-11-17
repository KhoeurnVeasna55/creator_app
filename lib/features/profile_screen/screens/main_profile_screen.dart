import 'package:creator_shop_app/core/localization/app_localization.dart';
import 'package:creator_shop_app/features/auth_screen/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainProfileScreen extends ConsumerWidget {
  const MainProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    // final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.blue.shade100,
                child: const Icon(Icons.person, size: 32),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Guest User",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text("Welcome to Creator Shop!"),
                ],
              ),
            ],
          ),

          const SizedBox(height: 30),
          const Text(
            "Settings",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          ListTile(
            leading: const Icon(Icons.language),
            title: const Text("Language"),
            subtitle: Text(
              locale.languageCode == "en" ? "English" : "ភាសាខ្មែរ",
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguageBottomSheet(context, ref),
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("Privacy"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.info),
            title: const Text("About App"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('Sign-Out'),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageBottomSheet(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final notifier = ref.read(localeProvider.notifier);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              height: 4,
              width: 45,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              "Choose Language",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),
            const Divider(),

            ListTile(
              leading: Image.asset('assets/images/englishflag.png'),
              title: const Text("English"),
              trailing: locale.languageCode == "en"
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                notifier.change("en");
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: Image.asset('assets/images/cambodiaflage.png'),
              title: Text("ភាសាខ្មែរ"),
              trailing: locale.languageCode == "km"
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                notifier.change("km");
                Navigator.pop(context);
              },
            ),

            const SizedBox(height: 10),
          ],
        );
      },
    );
  }
}
