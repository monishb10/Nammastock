import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../models/bill_category_model.dart';
import '../../models/bill_image_model.dart';
import '../../models/cash_flow_model.dart';
import '../../screens/bill/bill_category_detail_screen.dart';
import '../../screens/bill/my_bills_screen.dart';
import '../../screens/bill/scan_bill_screen.dart';
import '../../screens/bill/select_bill_category_screen.dart';
import '../../screens/cash_flow/cash_flow_details_screen.dart';
import '../../screens/cash_flow/cash_flow_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/my_lists/my_lists_screen.dart';
import '../../screens/my_lists/shopping_list_detail_screen.dart';
import '../../screens/placeholder_screen.dart';
import '../../screens/regular/regular_list_screen.dart';
import '../../screens/vendors/category_detail_screen.dart';
import '../../screens/vendors/create_category_screen.dart';
import '../../screens/vendors/make_list_screen.dart';
import '../../screens/vendors/vendors_list_screen.dart';
import '../../services/auth_service.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const vendorList = '/vendors';
  static const regularList = '/regular-list';
  static const myList = '/my-list';
  static const bills = '/bills';
  static const myBills = '/my-bills';
  static const selectBillCategory = '/select-bill-category';
  static const billCategoryDetail = '/bill-category';
  static const billImageViewer = '/bill-image';
  static const cashFlow = '/cash-flow';
  static const cashFlowDetails = '/cash-flow-details';
  static const profile = '/profile';
  static const settings = '/settings';
  static const createCategory = '/create-category';
  static const categoryDetail = '/categories/:categoryId';
  static const makeList = '/make-list/:categoryId';
  static const shoppingListDetail = '/shopping-list/:listId';
}

abstract final class AppRouteNames {
  static const login = 'login';
  static const dashboard = 'dashboard';
  static const vendorList = 'vendorList';
  static const regularList = 'regularList';
  static const myList = 'myList';
  static const bills = 'bills';
  static const myBills = 'myBills';
  static const selectBillCategory = 'selectBillCategory';
  static const billCategoryDetail = 'billCategoryDetail';
  static const billImageViewer = 'billImageViewer';
  static const cashFlow = 'cashFlow';
  static const cashFlowDetails = 'cashFlowDetails';
  static const profile = 'profile';
  static const settings = 'settings';
  static const createCategory = 'createCategory';
  static const categoryDetail = 'categoryDetail';
  static const makeList = 'makeList';
  static const shoppingListDetail = 'shoppingListDetail';
}

final AuthService _authService = AuthService();

class _AuthStateNotifier extends ChangeNotifier {
  _AuthStateNotifier(Stream<Object?> authStateChanges) {
    _subscription = authStateChanges.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final GoRouter appRouter = GoRouter(
  initialLocation: _authService.currentUser != null ? AppRoutes.dashboard : AppRoutes.login,
  refreshListenable: _AuthStateNotifier(_authService.authStateChanges()),
  redirect: (context, state) {
    final currentUser = _authService.currentUser;
    final loggingIn = state.uri.path == AppRoutes.login;

    if (currentUser == null) {
      return loggingIn ? null : AppRoutes.login;
    }

    return loggingIn ? AppRoutes.dashboard : null;
  },
  routes: [
    GoRoute(
      name: AppRouteNames.login,
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      name: AppRouteNames.dashboard,
      path: AppRoutes.dashboard,
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      name: AppRouteNames.vendorList,
      path: AppRoutes.vendorList,
      builder: (context, state) => const VendorsListScreen(),
    ),
    GoRoute(
      name: AppRouteNames.createCategory,
      path: AppRoutes.createCategory,
      builder: (context, state) => const CreateCategoryScreen(),
    ),
    GoRoute(
      name: AppRouteNames.categoryDetail,
      path: AppRoutes.categoryDetail,
      builder: (context, state) {
        final categoryId = state.pathParameters['categoryId'] ?? '';
        return CategoryDetailScreen(categoryId: categoryId);
      },
    ),
    GoRoute(
      name: AppRouteNames.makeList,
      path: AppRoutes.makeList,
      builder: (context, state) {
        final categoryId = state.pathParameters['categoryId'] ?? '';
        return MakeListScreen(categoryId: categoryId);
      },
    ),
    GoRoute(
      name: AppRouteNames.regularList,
      path: AppRoutes.regularList,
      builder: (context, state) => const RegularListScreen(),
    ),
    GoRoute(
      name: AppRouteNames.myList,
      path: AppRoutes.myList,
      builder: (context, state) => const MyListsScreen(),
    ),
    GoRoute(
      name: AppRouteNames.shoppingListDetail,
      path: AppRoutes.shoppingListDetail,
      builder: (context, state) {
        final listId = state.pathParameters['listId'] ?? '';
        return ShoppingListDetailScreen(listId: listId);
      },
    ),
    GoRoute(
      name: AppRouteNames.bills,
      path: AppRoutes.bills,
      builder: (context, state) => const ScanBillScreen(),
    ),
    GoRoute(
      name: AppRouteNames.myBills,
      path: AppRoutes.myBills,
      builder: (context, state) => MyBillsScreen(returnToDashboard: state.extra == true),
    ),
    GoRoute(
      name: AppRouteNames.selectBillCategory,
      path: AppRoutes.selectBillCategory,
      builder: (context, state) => SelectBillCategoryScreen(scannedImagePath: state.extra as String?),
    ),
    GoRoute(
      name: AppRouteNames.billCategoryDetail,
      path: AppRoutes.billCategoryDetail,
      builder: (context, state) {
        final extra = state.extra;
        final category = extra is Map<String, Object?>
          ? extra['category'] as BillCategoryModel?
          : extra as BillCategoryModel?;
        if (category == null) {
          return const PlaceholderScreen(title: 'Bill Category');
        }
        return BillCategoryDetailScreen(
          category: category,
          returnToMyBills: extra is Map<String, Object?> && extra['fromScan'] == true,
        );
      },
    ),
    GoRoute(
      name: AppRouteNames.billImageViewer,
      path: AppRoutes.billImageViewer,
      builder: (context, state) {
        final image = state.extra as BillImageModel?;
        if (image == null) {
          return const PlaceholderScreen(title: 'Bill Image');
        }
        return BillImageFullScreen(imageUrl: image.imageUrl);
      },
    ),
    GoRoute(
      name: AppRouteNames.cashFlow,
      path: AppRoutes.cashFlow,
      builder: (context, state) => const CashFlowScreen(),
    ),
    GoRoute(
      name: AppRouteNames.cashFlowDetails,
      path: AppRoutes.cashFlowDetails,
      builder: (context, state) {
        final entry = state.extra as CashFlowModel?;
        if (entry == null) {
          return const PlaceholderScreen(title: 'Cash Flow');
        }
        return CashFlowDetailsScreen(entry: entry);
      },
    ),
    GoRoute(
      name: AppRouteNames.profile,
      path: AppRoutes.profile,
      builder: (context, state) => const PlaceholderScreen(title: 'Profile'),
    ),
    GoRoute(
      name: AppRouteNames.settings,
      path: AppRoutes.settings,
      builder: (context, state) => const PlaceholderScreen(title: 'Settings'),
    ),
  ],
);
