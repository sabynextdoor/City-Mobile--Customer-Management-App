import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/service_record.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/status_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';
import 'service_detail_screen.dart';
import 'new_service_screen.dart';

class ServiceRecordsScreen extends StatefulWidget {
  const ServiceRecordsScreen({super.key});
  @override
  State<ServiceRecordsScreen> createState() => _ServiceRecordsScreenState();
}

class _ServiceRecordsScreenState extends State<ServiceRecordsScreen> {
  final _searchCtrl = TextEditingController();
  String _statusFilter = 'All';
  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<ServiceRecord> _filtered(List<ServiceRecord> all) {
    final q = _searchCtrl.text.toLowerCase();
    var list = all.where((r) {
      final matchStatus = _statusFilter == 'All' || r.status == _statusFilter;
      final matchSearch = q.isEmpty || r.orderNumber.toLowerCase().contains(q) ||
          r.customerName.toLowerCase().contains(q) ||
          r.customerPhone.contains(q) ||
          r.serviceUsed.toLowerCase().contains(q);
      return matchStatus && matchSearch;
    }).toList();
    list.sort((a,b) => b.dateTaken.compareTo(a.dateTaken));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final records = _filtered(p.records);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statuses = ['All','Received','In Service','Ready','Completed','Cancelled'];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
        child: Row(children: [
          Expanded(child: Text('Repairs', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(isDark ? 0.15 : 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${p.records.length} total', style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary,
            )),
          ),
        ]),
      ),
      // Search
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: TextField(
          controller: _searchCtrl, onChanged: (_) => setState(() {}),
          style: TextStyle(fontSize: 14, color: cs.onSurface),
          decoration: InputDecoration(
            hintText: 'Search order, customer, service...',
            prefixIcon: Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
            suffixIcon: _searchCtrl.text.isNotEmpty ? IconButton(
              icon: Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
              onPressed: () { _searchCtrl.clear(); setState(() {}); },
            ) : null,
          ),
        ),
      ),
      // Status filter
      SizedBox(
        height: 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: statuses.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (ctx, i) {
            final f = statuses[i];
            final sel = _statusFilter == f;
            return GestureDetector(
              onTap: () => setState(() => _statusFilter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: sel
                      ? (f == 'All' ? AppColors.primary : AppColors.statusColor(f)).withOpacity(isDark ? 0.15 : 0.08)
                      : (isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant),
                  borderRadius: BorderRadius.circular(20),
                  border: sel ? Border.all(
                    color: (f == 'All' ? AppColors.primary : AppColors.statusColor(f)).withOpacity(0.3),
                    width: 1,
                  ) : null,
                ),
                child: Text(f, style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: sel
                      ? (f == 'All' ? AppColors.primary : AppColors.statusColor(f))
                      : cs.onSurfaceVariant,
                )),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 12),
      // List
      Expanded(child: p.loading
          ? ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: 4,
              itemBuilder: (_, __) => const SkeletonCard(),
            )
          : records.isEmpty
              ? EmptyState(
                  icon: Icons.handyman_outlined,
                  title: 'No repairs found',
                  subtitle: _searchCtrl.text.isNotEmpty || _statusFilter != 'All'
                      ? 'Try adjusting your filters'
                      : 'Create your first repair to get started.',
                  actionLabel: 'Add Repair',
                  onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewServiceScreen())),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => p.loadAll(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: records.length,
                    itemBuilder: (ctx, i) => _RepairTile(record: records[i]),
                  ),
                )),
    ]);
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
      margin: const EdgeInsets.only(bottom: 8),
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.statusColor(record.status)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(record.orderNumber, style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface,
                    )),
                    const SizedBox(width: 8),
                    StatusChip(status: record.status, compact: true),
                  ]),
                  const SizedBox(height: 4),
                  Text(record.customerName, style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500, color: cs.onSurfaceVariant,
                  ), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(record.serviceUsed, style: TextStyle(
                    fontSize: 12, color: AppColors.textMuted,
                  ), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              )),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Fmt.currency(record.paymentAmount), style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.3,
                  )),
                  const SizedBox(height: 2),
                  Text(Fmt.shortDate(record.dateTaken), style: TextStyle(
                    fontSize: 11, color: AppColors.textMuted,
                  )),
                  const SizedBox(height: 2),
                  Text(record.paymentStatus, style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w600,
                    color: AppColors.paymentColor(record.paymentStatus),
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
