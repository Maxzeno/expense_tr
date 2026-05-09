import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/expense_entry.dart';
import '../utils/expense_calculations.dart';
import '../utils/expense_display.dart';
import '../widgets/app_section_card.dart';
import '../widgets/empty_state_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    required this.expenses,
    required this.isLoading,
    required this.upcomingCount,
    required this.onExportCsv,
    required this.onExportPdf,
    required this.onClearData,
    super.key,
  });

  final List<ExpenseEntry> expenses;
  final bool isLoading;
  final int upcomingCount;
  final Future<void> Function() onExportCsv;
  final Future<void> Function() onExportPdf;
  final Future<void> Function() onClearData;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }

    final now = DateTime.now();
    final total = monthlyTotal(expenses, now);
    final recurring = monthlyRecurringCommitment(expenses);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -50,
            right: -20,
            child: Container(
              width: 170,
              height: 170,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x15F47A4D),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Manage local data, export reports, and keep a backup of your expenses.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.ink, Color(0xFF29415E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _SettingsStat(
                          label: 'Saved',
                          value: '${expenses.length}',
                        ),
                        _SettingsStat(
                          label: 'Upcoming 30d',
                          value: '$upcomingCount',
                        ),
                        _SettingsStat(
                          label: 'This month',
                          value: formatNaira(total),
                        ),
                        _SettingsStat(
                          label: 'Recurring',
                          value: formatNaira(recurring),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppSectionCard(
                    title: 'Export data',
                    subtitle:
                        'Create portable reports from the expenses saved on this device',
                    child: Column(
                      children: [
                        _ActionTile(
                          key: const Key('exportCsvButton'),
                          icon: Icons.table_view_rounded,
                          title: 'Export as CSV',
                          subtitle:
                              'Spreadsheet-friendly export for Excel, Sheets, or Numbers',
                          onTap: onExportCsv,
                        ),
                        const SizedBox(height: 12),
                        _ActionTile(
                          key: const Key('exportPdfButton'),
                          icon: Icons.picture_as_pdf_rounded,
                          title: 'Export as PDF',
                          subtitle:
                              'A printable snapshot of your saved expenses',
                          onTap: onExportPdf,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppSectionCard(
                    title: 'Storage',
                    subtitle:
                        'Everything here is stored locally on this device',
                    child: expenses.isEmpty
                        ? const EmptyStateCard(
                            icon: Icons.devices_outlined,
                            title: 'No local expense data',
                            message:
                                'Add your first expense from Home, then export it here as CSV or PDF.',
                            compact: true,
                          )
                        : Column(
                            children: [
                              _InfoRow(
                                label: 'Saved expenses',
                                value: '${expenses.length}',
                              ),
                              _InfoRow(
                                label: 'Categories',
                                value: '${categoryCount(expenses)}',
                              ),
                              _InfoRow(
                                label: 'Upcoming in 30 days',
                                value: '$upcomingCount',
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  key: const Key('clearDataButton'),
                                  onPressed: onClearData,
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                  ),
                                  label: const Text('Clear all local data'),
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsStat extends StatelessWidget {
  const _SettingsStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.panel,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.teal),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_outward_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
