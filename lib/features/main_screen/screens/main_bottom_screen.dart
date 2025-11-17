import 'package:creator_shop_app/features/main_screen/providers/main_bottom_provider.dart';
import 'package:creator_shop_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainBottomScreen extends ConsumerWidget {
  const MainBottomScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mainBottomProvider);
    final notifier = ref.read(mainBottomProvider.notifier);
    final tabs = notifier.screens;
    final trn = AppLocalizations.of(context)!;

    return Scaffold(
      body: IndexedStack(index: state.index, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: state.index,
        onTap: notifier.setIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2563eb),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        selectedIconTheme: IconThemeData(
          color: const Color(0xFF2563eb),
          size: 24,
        ),
        unselectedIconTheme: const IconThemeData(color: Colors.grey, size: 22),
        showUnselectedLabels: true,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(IconlyLight.home, weight: 19),

            label: trn.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(IconlyLight.heart, weight: 18),
            label: trn.wishlist,
          ),
          BottomNavigationBarItem(
            icon: Icon(IconlyLight.timeCircle, weight: 18),
            label: trn.history,
          ),
          BottomNavigationBarItem(
            icon: Icon(IconlyLight.profile, weight: 18),
            label: trn.profile,
          ),
        ],
      ),
    );
  }
}
