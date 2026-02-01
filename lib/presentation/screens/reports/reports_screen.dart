/// Reports screen matching HTML mockup (code 1.html)
/// Features: Date range picker, summary cards, charts, transaction list
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';

/// Reports screen
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _selectedRange = 'This Month';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Collection Reports'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Range Picker Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDateRangeButton(context, isDark),
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  icon: const Icon(Icons.download, size: 20),
                  label: const Text('Download PDF'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    theme,
                    isDark,
                    title: 'Total Collection',
                    amount: 145800,
                    icon: Icons.currency_rupee,
                    color: AppColors.primary,
                    subtitle: '+12% from last month',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    theme,
                    isDark,
                    title: 'Online Payment',
                    amount: 85400,
                    icon: Icons.qr_code,
                    color: AppColors.tealAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    theme,
                    isDark,
                    title: 'Cash Collection',
                    amount: 60400,
                    icon: Icons.money,
                    color: AppColors.orangeAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Daily Collection Chart
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Collection Trend',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  AspectRatio(
                    aspectRatio: 1.7,
                    child: BarChart(
                      BarChartData(
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => AppColors.primary,
                            tooltipRoundedRadius: 8,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              return BarTooltipItem(
                                '₹${rod.toY.round()}',
                                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              );
                            },
                          ),
                          touchCallback: (FlTouchEvent event, barTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  barTouchResponse == null ||
                                  barTouchResponse.spot == null) {
                                _touchedIndex = -1;
                                return;
                              }
                              _touchedIndex = barTouchResponse.spot!.touchedBarGroupIndex;
                            });
                          },
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (double value, TitleMeta meta) {
                                const style = TextStyle(
                                  color: AppColors.textSecondaryLight,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                );
                                String text;
                                switch (value.toInt()) {
                                  case 0: text = 'Mon'; break;
                                  case 1: text = 'Tue'; break;
                                  case 2: text = 'Wed'; break;
                                  case 3: text = 'Thu'; break;
                                  case 4: text = 'Fri'; break;
                                  case 5: text = 'Sat'; break;
                                  case 6: text = 'Sun'; break;
                                  default: text = '';
                                }
                                return SideTitleWidget(
                                  meta: meta,
                                  space: 4,
                                  child: Text(text, style: style),
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: _getChartGroups(isDark),
                        gridData: const FlGridData(show: false),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Transactions List
            Text(
              'Recent Transactions',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildTransactionsList(theme, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeButton(BuildContext context, bool isDark) {
    return InkWell(
      onTap: () {
        // TODO: Show date range picker
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.dividerLight),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondaryLight),
            const SizedBox(width: 8),
            Text(
              _selectedRange,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: AppColors.textSecondaryLight),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    ThemeData theme,
    bool isDark, {
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.currency(amount),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<BarChartGroupData> _getChartGroups(bool isDark) {
    final values = [12500.0, 18200.0, 15600.0, 11400.0, 22500.0, 28400.0, 9500.0];
    return List.generate(7, (index) {
      final isTouched = index == _touchedIndex;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: values[index],
            color: isTouched 
                ? AppColors.primary 
                : (isDark ? AppColors.primary.withValues(alpha: 0.6) : AppColors.primary.withValues(alpha: 0.8)),
            width: 22,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: 30000,
              color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.1),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildTransactionsList(ThemeData theme, bool isDark) {
    // Mock transaction data
    final transactions = [
      {'name': 'Arun Kumar', 'stb': 'STB4582', 'amount': 450.0, 'method': 'UPI', 'time': 'Just now', 'id': 'TXN8823'},
      {'name': 'Priya Singh', 'stb': 'STB9921', 'amount': 1200.0, 'method': 'Cash', 'time': '1 hour ago', 'id': 'TXN8822'},
      {'name': 'Rahul Sharma', 'stb': 'STB1123', 'amount': 450.0, 'method': 'UPI', 'time': '2 hours ago', 'id': 'TXN8821'},
      {'name': 'Vikram Malhotra', 'stb': 'STB7734', 'amount': 600.0, 'method': 'Card', 'time': '5 hours ago', 'id': 'TXN8820'},
      {'name': 'Sneha Gupta', 'stb': 'STB3322', 'amount': 450.0, 'method': 'UPI', 'time': 'Yesterday', 'id': 'TXN8819'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: transactions.length,
        separatorBuilder: (context, index) => Divider(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
          height: 1,
        ),
        itemBuilder: (context, index) {
          final tx = transactions[index];
          final isCash = tx['method'] == 'Cash';
          
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: isCash 
                  ? AppColors.orangeAccent.withValues(alpha: 0.1) 
                  : AppColors.tealAccent.withValues(alpha: 0.1),
              child: Icon(
                isCash ? Icons.money : Icons.qr_code,
                color: isCash ? AppColors.orangeAccent : AppColors.tealAccent,
                size: 20,
              ),
            ),
            title: Text(
              tx['name'] as String,
              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${tx['stb']} • ${tx['method']}',
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '+${Formatters.currency(tx['amount'] as double)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
                Text(
                  tx['time'] as String,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondaryLight,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            onTap: () {
              // Show transaction details
            },
          );
        },
      ),
    );
  }
}
