import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/admin_l10n_helpers.dart';
import '../admin_providers.dart';

class AdminAuditView extends ConsumerStatefulWidget {
  const AdminAuditView({super.key});

  @override
  ConsumerState<AdminAuditView> createState() => _AdminAuditViewState();
}

class _AdminAuditViewState extends ConsumerState<AdminAuditView> {
  final TextEditingController _actionCtrl = TextEditingController();
  final TextEditingController _entityCtrl = TextEditingController();

  @override
  void dispose() {
    _actionCtrl.dispose();
    _entityCtrl.dispose();
    super.dispose();
  }

  void _applyFilter() {
    ref.read(adminAuditFilterProvider.notifier).state = AuditFilter(
      action: _actionCtrl.text.trim(),
      entityType: _entityCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final logsAsync = ref.watch(adminAuditLogsProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _actionCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.auditActionFilter,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _entityCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.auditEntityFilter,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              FilledButton(
                onPressed: _applyFilter,
                child: Text(l10n.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: logsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text(l10n.errorGeneric(e.toString()))),
              data: (logs) {
                if (logs.isEmpty) {
                  return RamuMascotEmptyState(
                    pose: RamuMascotPose.auditorScroll,
                    message: l10n.auditEmpty,
                    mascotSize: 92,
                  );
                }
                return ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, idx) {
                    final log = logs[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.verified_user_outlined),
                        title: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(log.action),
                            ),
                            Text(log.entityType),
                          ],
                        ),
                        subtitle: Text(
                          '${fmtDateTime(log.createdAt)}\n${log.payload}',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
