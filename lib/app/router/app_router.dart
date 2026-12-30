import 'package:go_router/go_router.dart';
import '../../features/about/presentation/about_page.dart';
import '../../features/calculator/presentation/age_page.dart';
import '../../features/currency/presentation/currency_converter_page.dart';
import '../../features/payroll/presentation/payroll_page.dart';
import '../../features/calculator/presentation/compound_interest_page.dart';
import '../../features/calculator/presentation/bmi_page.dart';
import '../../features/calculator/presentation/percentage_page.dart';
import '../../features/calculator/presentation/loan_page.dart';
import '../../features/unit_converter/presentation/unit_converter_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/splash/presentation/splash_page.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/tools/payroll',
      builder: (context, state) => const PayrollPage(),
    ),
    GoRoute(
      path: '/tools/currency',
      builder: (context, state) => const CurrencyConverterPage(),
    ),
    GoRoute(
      path: '/tools/percentage',
      builder: (context, state) => const PercentagePage(),
    ),
    GoRoute(
      path: '/tools/compound-interest',
      builder: (context, state) => const CompoundInterestPage(),
    ),
    GoRoute(
      path: '/tools/bmi',
      builder: (context, state) => const BmiPage(),
    ),
    GoRoute(
      path: '/tools/loan',
      builder: (context, state) => const LoanPage(),
    ),
    GoRoute(
      path: '/tools/converter',
      builder: (context, state) => const UnitConverterPage(),
    ),
    GoRoute(
      path: '/tools/age',
      builder: (context, state) => const AgePage(),
    ),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
    GoRoute(path: '/about', builder: (context, state) => const AboutPage()),
  ],
);
