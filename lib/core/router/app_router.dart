import 'package:go_router/go_router.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/product/product_detail_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/profile/profile_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, _) => const SplashScreen()),
    GoRoute(path: '/home', builder: (context, _) => const HomeScreen()),
    GoRoute(
      path: '/product/:id',
      builder: (context, state) => ProductDetailScreen(
        productId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(path: '/cart', builder: (context, _) => const CartScreen()),
    GoRoute(path: '/checkout', builder: (context, _) => const CheckoutScreen()),
    GoRoute(path: '/orders', builder: (context, _) => const OrdersScreen()),
    GoRoute(path: '/profile', builder: (context, _) => const ProfileScreen()),
  ],
);
