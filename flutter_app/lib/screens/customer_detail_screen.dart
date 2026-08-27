import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/app_provider.dart';
import '../models/customer.dart';
import '../models/service_record.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/status_chip.dart';
import '../widgets/empty_state.dart';
import 'service_detail_screen.dart';
import 'new_service_screen.dart';

class CustomerDetailScreen extends StatelessWidget {
  final String customerId;
  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final c = p.customerById(customerId);
    if (c == null) {
      return Scaffold(appBar: AppBar(title: const Text('Customer')),
        body: const Center(child: Text('Customer not found')));
    }
    final records = p.records.where((r) => r.customerId == c.id).toList();
    final stats = p.customerStats(c.id);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outstanding = (stats['outstanding'] as double?) ?? 0;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Header ───────────────────────────────
          SliverAppBar(
            pinned: true, expandedHeight: 180,
            backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: isDark
                        ? [AppColors.darkBackground, AppColors.darkSurface]
                        : [const Color(0xFFEEF2FF), AppColors.background],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 16, offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name, style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5,
                              )),
                              const SizedBox(height: 4),
                              Text(c.customerId, style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primary,
                              )),
                            ],
                          )),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(onPressed: () => Share.share(_shareText(c, records, stats)),
                icon: Icon(Icons.share_rounded, color: cs.onSurface, size: 20)),
            ],
          ),

          // ─── Info Cards ──────────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              _infoTile('Phone', c.phone, Icons.phone_rounded, AppColors.primary, cs, isDark),
              const SizedBox(width: 10),
              _infoTile('Repairs', '${stats['total']}', Icons.build_rounded, AppColors.accent, cs, isDark),
              const SizedBox(width: 10),
              _infoTile('Outstanding', Fmt.currency(outstanding), Icons.payments_rounded,
                  outstanding > 0 ? AppColors.danger : AppColors.success, cs, isDark),
            ]),
          )),

          // ─── Contact Actions ─────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              Expanded(child: _actionBtn('Call', Icons.phone_rounded, AppColors.success, () {})),
              const SizedBox(width: 10),
              Expanded(child: _actionBtn('New Repair', Icons.add_rounded, AppColors.primary, () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const NewServiceScreen()));
              })),
            ]),
          )),

          // ─── Records Header ──────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text('Service History (${records.length})', style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface,
            )),
          )),

          // ─── Records ─────────────────────────────
          if (records.isEmpty)
            SliverToBoxAdapter(child: EmptyState(
              icon: Icons.build_circle_outlined,
              title: 'No service records',
              subtitle: 'This customer has no repair history yet.',
              actionLabel: 'Add Repair',
              onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewServiceScreen())),
            ))
          else
            SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) => _recordTile(records[i], cs, isDark),
              childCount: records.length,
            )),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  String _shareText(Customer c, List<ServiceRecord> records, Map<String,dynamic> stats) {
    final buf = StringBuffer()
      ..writeln('CITY MOBILE — Customer Profile')
      ..writeln('─' * 30)
      ..writeln('ID: ${c.customerId}')
      ..writeln('Name: ${c.name}')
      ..writeln('Phone: ${c.phone}')
      ..writeln('Repairs: ${stats['total']}')
      ..writeln('Outstanding: ${Fmt.currency((stats['outstanding'] as double?) ?? 0)}');
    return buf.toString();
  }

  Widget _infoTile(String label, String value, IconData icon, Color color, ColorScheme cs, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5), width: 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.3)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }

  Widget _actionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }

  Widget _recordTile(ServiceRecord r, ColorScheme cs, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5), width: 0.5),
      ),
      child: Row(children: [
        Container(
          width: 4, height: 40,
          decoration: BoxDecoration(
            color: AppColors.statusColor(r.status),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(r.orderNumber, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(height: 3),
          Text('${r.serviceUsed} · ${Fmt.date(r.dateTaken)}', style: TextStyle(
            fontSize: 12, color: cs.onSurfaceVariant,
          ), maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
        const SizedBox(width: 8),
        StatusChip(status: r.status, compact: true),
      ]),
    );
  }
}
