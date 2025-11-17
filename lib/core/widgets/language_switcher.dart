import 'package:creator_shop_app/core/localization/app_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final notifier = ref.read(localeProvider.notifier);

    return Column(
      children: [
        ListTile(
          title: const Text("English"),
          trailing:
              locale.languageCode == "en" ? const Icon(Icons.check) : null,
          onTap: () => notifier.change("en"),
        ),
        ListTile(
          title: const Text("ភាសាខ្មែរ"),
          trailing:
              locale.languageCode == "km" ? const Icon(Icons.check) : null,
          onTap: () => notifier.change("km"),
        ),
      ],
    );
  }
}
