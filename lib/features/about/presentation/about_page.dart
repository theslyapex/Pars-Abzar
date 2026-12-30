import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('درباره پارس ابزار')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Icon(Icons.widgets_rounded,
                    size: 48, color: colors.onPrimaryContainer),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'پارس ابزار',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'جعبه ابزار دیجیتال جامع',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 28),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'پارس ابزار مجموعه‌ای از ابزارهای کاربردی روزمره، محاسباتی، فنی، فرهنگی و سرگرمی است که با هدف دسترسی ساده و سریع، در یک برنامه فارسی گردآوری می‌شود. ابزارهای اصلی تا حد امکان بدون اینترنت در دسترس خواهند بود.',
                  textAlign: TextAlign.justify,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.business_outlined),
                    title: Text('توسعه‌دهنده'),
                    subtitle: Text('Alishams Digital Studio'),
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.info_outline_rounded),
                    title: Text('نسخه برنامه'),
                    subtitle: Text('1.0.0 (نسخه توسعه)'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'ایده‌پردازی، طراحی و اجرا با دقت در جزئیات.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
