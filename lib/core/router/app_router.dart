import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/product/product_detail_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/profile/profile_screen.dart';

bool get _isLoggedIn => Supabase.instance.client.auth.currentUser != null;

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final protectedRoutes = ['/checkout', '/orders'];
    final isProtected = protectedRoutes.any((r) => state.matchedLocation.startsWith(r));
    if (isProtected && !_isLoggedIn) {
      return '/auth?returnTo=${state.matchedLocation}';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/',       builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/auth',   builder: (_, state) => AuthScreen(
      returnTo: state.uri.queryParameters['returnTo'],
    )),
    GoRoute(path: '/home',   builder: (_, __) => const HomeScreen()),
    GoRoute(
      path: '/product/:id',
      builder: (_, state) => ProductDetailScreen(
        productId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(path: '/cart',     builder: (_, __) => const CartScreen()),
    GoRoute(path: '/checkout', builder: (_, __) => const CheckoutScreen()),
    GoRoute(path: '/orders',   builder: (_, __) => const OrdersScreen()),
    GoRoute(path: '/profile',  builder: (_, __) => const ProfileScreen()),
  ],
);
