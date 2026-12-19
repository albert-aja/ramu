import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/admin_l10n_helpers.dart';
import '../admin_providers.dart';

enum _PromoTab { promos, rewards }

class AdminPromosRewardsView extends ConsumerStatefulWidget {
  const AdminPromosRewardsView({required this.outlets, super.key});

  final List<OutletDto> outlets;

  @override
  ConsumerState<AdminPromosRewardsView> createState() =>
      _AdminPromosRewardsViewState();
}

class _AdminPromosRewardsViewState
    extends ConsumerState<AdminPromosRewardsView> {
  _PromoTab _tab = _PromoTab.promos;

  Future<void> _addPromo() async {
    final l10n = RamuLocalizations.of(context);
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    var isGlobal = true;
    var outletId = widget.outlets.first.id;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(l10n.addPromoAction),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.promoTitleLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.promoBodyLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isGlobal,
                  title: Text(l10n.globalPromoToggle),
                  onChanged: (v) => setDlg(() => isGlobal = v),
                ),
                if (!isGlobal)
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: outletId,
                    decoration: InputDecoration(
                      labelText: l10n.selectOutlet,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      for (final o in widget.outlets)
                        DropdownMenuItem(
                          value: o.id,
                          child: Text(o.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => outletId = v);
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    final title = titleCtrl.text.trim();
    final body = bodyCtrl.text.trim();
    titleCtrl.dispose();
    bodyCtrl.dispose();
    if (ok != true || title.isEmpty || body.isEmpty || !mounted) return;
    try {
      await ref.read(ramuApiClientProvider).createPromo(
            outletId: isGlobal ? null : outletId,
            title: title,
            body: body,
            startsAt: DateTime.now().subtract(const Duration(minutes: 5)),
            endsAt: DateTime.now().add(const Duration(days: 30)),
          );
      ref.invalidate(adminPromosProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _addReward() async {
    final l10n = RamuLocalizations.of(context);
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final ptsCtrl = TextEditingController(text: '30');
    final discCtrl = TextEditingController(text: '10000');
    final stockCtrl = TextEditingController();
    var rewardType = 'discount_coupon';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(l10n.addRewardAction),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: codeCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.codeLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.nameLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: rewardType,
                    decoration: InputDecoration(
                      labelText: l10n.rewardTypeLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'discount_coupon',
                        child: Text('discount_coupon'),
                      ),
                      DropdownMenuItem(
                        value: 'free_item',
                        child: Text('free_item'),
                      ),
                      DropdownMenuItem(value: 'merch', child: Text('merch')),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => rewardType = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: ptsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.pointsCostLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  if (rewardType == 'discount_coupon') ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: discCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.discountValueLabel,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextField(
                    controller: stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.stockLimitLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    final code = codeCtrl.text.trim();
    final name = nameCtrl.text.trim();
    final pts = int.tryParse(ptsCtrl.text.trim()) ?? 0;
    final disc = double.tryParse(discCtrl.text.trim());
    final stock = int.tryParse(stockCtrl.text.trim());
    codeCtrl.dispose();
    nameCtrl.dispose();
    ptsCtrl.dispose();
    discCtrl.dispose();
    stockCtrl.dispose();

    if (ok != true || code.isEmpty || name.isEmpty || pts <= 0 || !mounted) {
      return;
    }
    try {
      await ref.read(ramuApiClientProvider).createReward(
            code: code,
            name: name,
            rewardType: rewardType,
            pointsCost: pts,
            discountType: rewardType == 'discount_coupon' ? 'fixed' : null,
            discountValue: rewardType == 'discount_coupon' ? disc : null,
            stockLimit: stock,
          );
      ref.invalidate(adminRewardsProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final promosAsync = ref.watch(adminPromosProvider);
    final rewardsAsync = ref.watch(adminRewardsProvider);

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
              SegmentedButton<_PromoTab>(
                segments: [
                  ButtonSegment(
                    value: _PromoTab.promos,
                    label: Text(l10n.promosTab),
                  ),
                  ButtonSegment(
                    value: _PromoTab.rewards,
                    label: Text(l10n.rewardsTab),
                  ),
                ],
                selected: <_PromoTab>{_tab},
                onSelectionChanged: (sel) => setState(() => _tab = sel.first),
              ),
              FilledButton.icon(
                onPressed: _tab == _PromoTab.promos ? _addPromo : _addReward,
                icon: const Icon(Icons.add),
                label: Text(
                  _tab == _PromoTab.promos
                      ? l10n.addPromoAction
                      : l10n.addRewardAction,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _tab == _PromoTab.promos
                ? promosAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) =>
                        Center(child: Text(l10n.errorGeneric(e.toString()))),
                    data: (promos) {
                      if (promos.isEmpty) {
                        return Center(child: Text(l10n.promosEmpty));
                      }
                      return ListView.builder(
                        itemCount: promos.length,
                        itemBuilder: (context, idx) {
                          final p = promos[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(p.title),
                              subtitle: Text(
                                '${p.isGlobal ? l10n.promoGlobalBadge : l10n.promoOutletBadge} • '
                                '${fmtDate(p.startsAt)} — ${p.body}',
                              ),
                              trailing: IconButton(
                                tooltip: l10n.deleteAction,
                                onPressed: () async {
                                  await ref
                                      .read(ramuApiClientProvider)
                                      .deletePromo(p.id);
                                  ref.invalidate(adminPromosProvider);
                                },
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  )
                : rewardsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) =>
                        Center(child: Text(l10n.errorGeneric(e.toString()))),
                    data: (rewards) {
                      if (rewards.isEmpty) {
                        return Center(child: Text(l10n.rewardsEmpty));
                      }
                      return ListView.builder(
                        itemCount: rewards.length,
                        itemBuilder: (context, idx) {
                          final r = rewards[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text('${r.name} (${r.code})'),
                              subtitle: Text(
                                '${r.rewardType} • ${l10n.pointsUnit(r.pointsCost)}'
                                '${r.stockRemaining != null ? ' • ${l10n.stockLeftLabel(r.stockRemaining!)}' : ''}',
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
