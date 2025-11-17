import 'package:creator_shop_app/features/home_screen/screens/home_screen.dart';
import 'package:creator_shop_app/features/profile_screen/screens/main_profile_screen.dart';
import 'package:creator_shop_app/features/wish_list_screen/screens/wishlist_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainBottomState {
  final int index;
  const MainBottomState({this.index = 0});

  MainBottomState copyWith({int? index}) =>
      MainBottomState(index: index ?? this.index);
}

class MainBottomNotifier extends StateNotifier<MainBottomState> {
  MainBottomNotifier() : super(const MainBottomState());
  final List<Widget> screens = const [
    HomeScreen(),
    WishlistScreen(),
    Placeholder(),
    MainProfileScreen(),
  ];

  void setIndex(int newIndex) => state = state.copyWith(index: newIndex);
}

final mainBottomProvider =
    StateNotifierProvider<MainBottomNotifier, MainBottomState>(
      (ref) => MainBottomNotifier(),
    );
