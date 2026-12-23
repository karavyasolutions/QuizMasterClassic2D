import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../services/app_services.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/common.dart';

class CoinHistoryScreen extends StatelessWidget {
  const CoinHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coin History')),
      body: ListenableBuilder(
        listenable: Services.coins,
        builder: (context, _) {
          final c = Services.coins;
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const CoinIcon(size: 54),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Balance',
                            style: TextStyle(color: Colors.white70),
                          ),
                          Text(
                            '${c.balance}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Earned ${c.totalEarned}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Spent ${c.totalSpent}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: c.history.isEmpty
                    ? const EmptyState(
                        icon: Icons.receipt_long_rounded,
                        title: 'No transactions yet',
                        message: 'Watch an ad or claim your daily rewards to earn coins.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: c.history.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final t = c.history[i];
                          final col = t.isCredit
                              ? AppColors.success
                              : AppColors.error;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: context.cardColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: col.withValues(alpha: 0.12),
                                  child: Icon(
                                    t.isCredit
                                        ? Icons.south_west_rounded
                                        : Icons.north_east_rounded,
                                    color: col,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.reason,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: context.textColor,
                                        ),
                                      ),
                                      Text(
                                        DayUtils.formatDateTime(t.time),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: context.subtextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${t.isCredit ? '+' : ''}${t.amount}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                    color: col,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
