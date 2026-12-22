import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/command_log.dart';
import '../../shared/providers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final logs = ref.watch(logsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        backgroundColor: AppColors.bg,
      ),
      body: logs.isEmpty
          ? Center(
              child: Text(
                l10n.historyEmpty,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final CommandLog log = logs[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(log.deviceName),
                  subtitle: Text(
                    log.voiceText != null
                        ? l10n.historyViaVoice(log.action)
                        : l10n.historyManually(log.action),
                  ),
                  trailing: Text(
                    log.timestamp.toLocal().toString().split('.')[0],
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const Divider(),
              itemCount: logs.length,
            ),
    );
  }
}
