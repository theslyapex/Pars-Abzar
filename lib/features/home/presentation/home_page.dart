import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _tools = [
    ('تبدیل واحد', Icons.swap_horiz_rounded),
    ('درصدگیری', Icons.percent_rounded),
    ('محاسبه سن', Icons.cake_outlined),
    ('چراغ‌قوه', Icons.flashlight_on_rounded),
    ('قطب‌نما', Icons.explore_outlined),
    ('اسکنر سند', Icons.document_scanner_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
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
                    Text('ابزارهای کاربردی،\nهمیشه همراهت', style: TextStyle(
                      color: Colors.white, fontSize: 23, height: 1.5,
                      fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('یک جعبه ابزار کامل برای کارهای روزمره',
                      style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text('ابزارهای پرکاربرد', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _tools.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12,
                  childAspectRatio: 1.55,
                ),
                itemBuilder: (context, index) {
                  final item = _tools[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(item.$2, color: colors.primary, size: 27),
                          Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              const Text('نسخه آغازین در حال توسعه است.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
