import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/theme_mode_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themeModeProvider);
    final controller = ref.read(themeModeProvider.notifier);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تنظیمات')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('نمایش برنامه', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(children: [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  groupValue: selected,
                  title: const Text('مطابق تنظیمات دستگاه'),
                  secondary: const Icon(Icons.brightness_auto_outlined),
                  onChanged: (value) => controller.setThemeMode(value!),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  groupValue: selected,
                  title: const Text('روشن'),
                  secondary: const Icon(Icons.light_mode_outlined),
                  onChanged: (value) => controller.setThemeMode(value!),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  groupValue: selected,
                  title: const Text('تاریک'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                  onChanged: (value) => controller.setThemeMode(value!),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            Text('درباره برنامه', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Card(
              child: ListTile(
                leading: Icon(Icons.widgets_outlined),
                title: Text('پارس ابزار'),
                subtitle: Text('جعبه ابزار دیجیتال جامع\nمحصولی از Alishams Digital Studio'),
                isThreeLine: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
