import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/service_record.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../brand/city_badge.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_chip.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/empty_state.dart';
import '../motion/premium_widgets.dart';
import 'service_detail_screen.dart';
import 'search_screen.dart';
import 'new_service_screen.dart';
import 'customers_screen.dart';
import 'recharge_screen.dart';
import 'service_records_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final s = p.stats;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (p.loading) {
      return const SkeletonDashboard();
    }

    final readyCount = s['readyForPickup'] ?? 0;
    final outstanding = (s['outstandingPayments'] ?? 0).toDouble();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => p.loadAll(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          // ─── Header ──────────────────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(children: [
              const CityBadge(size: 48, radius: 14, glow: 0),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('City Mobile', style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800,
                    color: cs.onSurface, letterSpacing: -0.5,
                  )),
                  const SizedBox(height: 2),
                  Text('${_greeting()} · ${Fmt.date(DateTime.now().toIso8601String())}', style: TextStyle(
                    fontSize: 13, color: cs.onSurfaceVariant,
                  )),
                ],
              )),
            ]),
          )),

          // ─── Search ──────────────────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: PressableScale(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5), width: 0.5),
                ),
                child: Row(children: [
                  const Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
                  const SizedBox(width: 10),
                  Text('Search customers, repairs, recharges...', style: TextStyle(
                    fontSize: 14, color: AppColors.textMuted,
                  )),
                ]),
              ),
            ),
          )),

          // ─── Quick Actions ───────────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              _QuickAction(label: 'Repair', icon: Icons.handyman_rounded, color: AppColors.primary,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewServiceScreen()))),
              const SizedBox(width: 10),
              _QuickAction(label: 'Customer', icon: Icons.person_add_alt_1_rounded, color: AppColors.accent,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomersScreen()))),
              const SizedBox(width: 10),
              _QuickAction(label: 'Recharge', icon: Icons.sim_card_rounded, color: AppColors.success,
                onTap: () => _openRecharge(context)),
            ]),
          )),

          // ─── Stats Grid ──────────────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: GridView.count(
              crossAxisCount: 2, shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12, mainAxisSpacing: 12,
              childAspectRatio: 1.55,
              children: [
                StatCard(label: 'Customers', value: '${s['totalCustomers'] ?? 0}', icon: Icons.people_rounded, color: AppColors.primary),
                StatCard(label: 'Active Repairs', value: '${s['activeServices'] ?? 0}', icon: Icons.pending_actions_rounded, color: AppColors.warning),
                StatCard(label: 'Completed', value: '${s['completedServices'] ?? 0}', icon: Icons.check_circle_rounded, color: AppColors.success),
                StatCard(label: 'Revenue', value: Fmt.currency((s['totalRevenue'] ?? 0).toDouble()), icon: Icons.account_balance_wallet_rounded, color: AppColors.accent),
              ],
            ),
          )),

          // ─── Ready for Pickup alert ──────────────────
          if (readyCount > 0)
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _AlertCard(
                icon: Icons.inventory_2_rounded,
                color: AppColors.info,
                label: 'Ready for Pickup',
                value: '$readyCount ${readyCount == 1 ? 'repair' : 'repairs'} waiting',
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const ServiceRecordsScreen(),
                )),
              ),
            )),

          // ─── Outstanding Alert ────────────────────────
          if (outstanding > 0)
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _AlertCard(
                icon: Icons.account_balance_wallet_rounded,
                color: AppColors.warning,
                label: 'Pending Payments',
                value: Fmt.currency(outstanding),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const ServiceRecordsScreen(),
                )),
              ),
            )),

          // ─── Section Header ──────────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Row(children: [
              Text('Recent Repairs', style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface,
              )),
              const Spacer(),
              if (p.records.isNotEmpty)
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => const ServiceRecordsScreen(),
                  )),
                  child: Text('View All', style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary,
                  )),
                ),
            ]),
          )),

          // ─── Records List ────────────────────────────
          if (p.records.isEmpty)
            SliverToBoxAdapter(child: EmptyState(
              icon: Icons.handyman_outlined,
              title: 'No repairs yet',
              subtitle: 'Add your first repair order to start tracking customers and payments.',
              actionLabel: 'Add Repair',
              onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewServiceScreen())),
            ))
          else
            SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) => StaggerIn(index: i, child: _RepairTile(record: p.records[i])),
              childCount: p.records.length > 10 ? 10 : p.records.length,
            )),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _openRecharge(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const RechargeScreen()));
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.94,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.12 : 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
          ),
          child: Column(children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ]),
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;
  const _AlertCard({required this.icon, required this.color, required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceVariant : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
        ),
        child: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.15 : 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.3)),
            ],
          )),
          Icon(Icons.chevron_right_rounded, color: color, size: 20),
        ]),
      ),
    );
  }
}

class _RepairTile extends StatelessWidget {
  final ServiceRecord record;
  const _RepairTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Material(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => ServiceDetailScreen(recordId: record.id),
          )),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? Colors.black : AppColors.primary).withOpacity(isDark ? 0.2 : 0.03),
                  blurRadius: 8, offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: AppColors.statusColor(record.status).withOpacity(isDark ? 0.15 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    record.customerName.isNotEmpty ? record.customerName[0].toUpperCase() : '?',
                    style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700,
                      color: AppColors.statusColor(record.status),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(record.customerName, style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface,
                    ), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    StatusChip(status: record.status, compact: true),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(record.serviceUsed, style: TextStyle(
                      fontSize: 12, color: cs.onSurfaceVariant,
                    ), maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (record.deviceModel.isNotEmpty) ...[
                      Text(' · ', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      Text(record.deviceModel, style: TextStyle(
                        fontSize: 12, color: cs.onSurfaceVariant,
                      ), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ]),
                ],
              )),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Fmt.currency(record.paymentAmount), style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface,
                    letterSpacing: -0.3,
                  )),
                  const SizedBox(height: 2),
                  Text(Fmt.shortDate(record.dateTaken), style: TextStyle(
                    fontSize: 11, color: AppColors.textMuted,
                  )),
                ],
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
