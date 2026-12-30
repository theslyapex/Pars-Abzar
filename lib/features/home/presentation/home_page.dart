import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/network_status_controller.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _tools = [
    ('درصدگیری', Icons.percent_rounded, '/tools/percentage'),
    ('تبدیل واحد', Icons.swap_horiz_rounded, '/tools/converter'),
    ('محاسبه سن', Icons.cake_outlined, '/tools/age'),
    ('محاسبه وام', Icons.account_balance_wallet_outlined, '/tools/loan'),
    ('شاخص توده بدنی', Icons.monitor_weight_outlined, '/tools/bmi'),
    ('سود مرکب و سرمایه‌گذاری', Icons.trending_up_rounded, '/tools/compound-interest'),
    ('تبدیل ارز', Icons.currency_exchange_rounded, '/tools/currency'),
    ('مالیات و حقوق', Icons.receipt_long_rounded, '/tools/payroll'),
    ('چراغ‌قوه', Icons.flashlight_on_rounded, null),
    ('قطب‌نما', Icons.explore_outlined, null),
    ('اسکنر سند', Icons.document_scanner_outlined, null),
  ];

  Future<bool> _confirmExit(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('خروج از برنامه'),
        content: const Text('آیا می‌خواهید از برنامه خارج شوید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('خیر'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('بله'),
          ),
        ],
      ),
    );
    if (shouldExit == true) {
      await SystemNavigator.pop();
    }
    return false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final networkStatus = ref.watch(networkStatusProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: WillPopScope(
        onWillPop: () => _confirmExit(context),
        child: Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('پارس ابزار', style: TextStyle(fontWeight: FontWeight.w800)),
                Text('جعبه ابزار دیجیتال جامع', style: TextStyle(fontSize: 11)),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'درباره برنامه',
                onPressed: () => context.push('/about'),
                icon: const Icon(Icons.info_outline_rounded),
              ),
              IconButton(
                tooltip: 'تنظیمات',
                onPressed: () => context.push('/settings'),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                _NetworkStatusIndicator(status: networkStatus),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.primary, colors.primary.withValues(alpha: .76)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ابزارهای کاربردی،\nهمیشه همراهت',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          height: 1.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'یک جعبه ابزار کامل برای کارهای روزمره',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'ابزارهای پرکاربرد',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _tools.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.55,
                  ),
                  itemBuilder: (context, index) {
                    final item = _tools[index];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: item.$3 == null ? null : () => context.push(item.$3!),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(item.$2, color: colors.primary, size: 27),
                              Text(
                                item.$1,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'ابزارهای غیرفعال تا زمان پیاده‌سازی کامل در دسترس نیستند.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NetworkStatusIndicator extends StatelessWidget {
  const _NetworkStatusIndicator({required this.status});

  final NetworkStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (label, icon, color) = switch (status) {
      NetworkStatus.checking => (
          'در حال بررسی اتصال اینترنت…',
          Icons.sync_rounded,
          colors.onSurfaceVariant,
        ),
      NetworkStatus.online => (
          'اتصال اینترنت برقرار است',
          Icons.wifi_rounded,
          Colors.green.shade700,
        ),
      NetworkStatus.offline => (
          'اتصال اینترنت در دسترس نیست',
          Icons.wifi_off_rounded,
          colors.error,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
