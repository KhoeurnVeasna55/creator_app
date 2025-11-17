import 'package:creator_shop_app/core/routes/app_route_path.dart';
import 'package:creator_shop_app/features/auth_screen/screens/phone_numer_screen.dart';
import 'package:creator_shop_app/features/auth_screen/screens/sign_in_screen.dart';
import 'package:creator_shop_app/features/auth_screen/screens/sign_up_screen.dart';
import 'package:creator_shop_app/features/cart_screen/screens/cart_screen.dart';
import 'package:creator_shop_app/features/home_screen/screens/home_screen.dart';
import 'package:creator_shop_app/features/home_screen/screens/product_detail_screen.dart';
import 'package:creator_shop_app/features/main_screen/screens/main_bottom_screen.dart';
import 'package:creator_shop_app/features/test_offer_notification/offer_screen.dart';
import 'package:go_router/go_router.dart';

String? pendingNotificationRoute;

final goRouter = GoRouter(
  initialLocation: AppRoutePath.main,
  redirect: (context, state) {
    if (pendingNotificationRoute != null) {
      final route = pendingNotificationRoute;
      pendingNotificationRoute = null;
      return route;
    }
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutePath.root,
      redirect: (context, state) => AppRoutePath.main,
    ),
    GoRoute(
      path: AppRoutePath.main,
      builder: (context, state) => const MainBottomScreen(),
    ),
    GoRoute(
      path: AppRoutePath.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRoutePath.offer,
      builder: (context, state) => const OfferScreen(),
    ),

    GoRoute(
      path: AppRoutePath.productDetails,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ProductDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: AppRoutePath.signin,
      builder: (context, state) => const SignInScreen(),
    ),
    GoRoute(
      path: AppRoutePath.signup,
      builder: (context, state) {
        return const SignUpPage();
      },
    ),
    GoRoute(
      path: AppRoutePath.cart,
      builder: (context, state) {
        return const CartScreen();
      },
    ),
    GoRoute(
      path: AppRoutePath.phoneNumber,
      builder: (context, state) {
        return const PhoneNumberPage();
      },
    ),
  ],
);
