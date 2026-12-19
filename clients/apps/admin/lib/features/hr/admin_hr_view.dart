import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/admin_l10n_helpers.dart';
import '../admin_providers.dart';

enum _HrTab { staff, shifts }

class AdminHrView extends ConsumerStatefulWidget {
  const AdminHrView({
    required this.outlets,
    required this.defaultOutlet,
    super.key,
  });

  final List<OutletDto> outlets;
  final OutletDto defaultOutlet;

  @override
  ConsumerState<AdminHrView> createState() => _AdminHrViewState();
}

class _AdminHrViewState extends ConsumerState<AdminHrView> {
  _HrTab _tab = _HrTab.staff;

  Future<void> _addStaff() async {
    final l10n = RamuLocalizations.of(context);
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final rateCtrl = TextEditingController(text: '35000');
    final pinCtrl = TextEditingController();
    var role = 'barista';
    var payType = 'hourly';
    var outletId = widget.defaultOutlet.id;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(l10n.addStaffAction),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.nameLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.emailLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: role,
                    decoration: InputDecoration(
                      labelText: l10n.roleLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      for (final r in StaffRole.values)
                        DropdownMenuItem(
                          value: r.wireValue,
                          child: Text(l10n.staffRoleLabel(r)),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => role = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: payType,
                    decoration: InputDecoration(
                      labelText: l10n.payTypeLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'hourly', child: Text('hourly')),
                      DropdownMenuItem(value: 'monthly', child: Text('monthly')),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => payType = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: rateCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.payRateLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: pinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.optionalPinLabel,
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
    final name = nameCtrl.text.trim();
    final email = emailCtrl.text.trim();
    final rate = double.tryParse(rateCtrl.text.trim()) ?? 0;
    final pin = pinCtrl.text.trim();
    nameCtrl.dispose();
    emailCtrl.dispose();
    rateCtrl.dispose();
    pinCtrl.dispose();

    if (ok != true || name.isEmpty || email.isEmpty || !mounted) return;
    try {
      await ref.read(ramuApiClientProvider).createStaff(
            outletId: outletId,
            fullName: name,
            email: email,
            role: role,
            payType: payType,
            payRate: rate,
            pin: pin.isEmpty ? null : pin,
          );
      ref.invalidate(adminStaffProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.itemCreatedToast(name))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _scheduleShift(List<StaffProfileDto> staffList) async {
    if (staffList.isEmpty) return;
    final l10n = RamuLocalizations.of(context);
    var staffId = staffList.first.id;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day, 8);
    final end = DateTime(now.year, now.month, now.day, 16);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(l10n.scheduleShiftAction),
          content: SizedBox(
            width: 360,
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: staffId,
              decoration: InputDecoration(
                labelText: l10n.selectStaffLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                for (final s in staffList)
                  DropdownMenuItem(
                    value: s.id,
                    child: Text(s.fullName, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setDlg(() => staffId = v);
              },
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
    if (ok != true || !mounted) return;
    try {
      await ref.read(ramuApiClientProvider).createShift(
            staffId: staffId,
            outletId: widget.defaultOutlet.id,
            scheduledStart: start,
            scheduledEnd: end,
          );
      ref.invalidate(adminShiftsProvider);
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
    final staffAsync = ref.watch(adminStaffProvider);
    final shiftsAsync = ref.watch(adminShiftsProvider);
    final staffList = staffAsync.valueOrNull ?? const <StaffProfileDto>[];
    final staffNameById = <String, String>{
      for (final s in staffList) s.id: s.fullName,
    };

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
              SegmentedButton<_HrTab>(
                segments: [
                  ButtonSegment(
                    value: _HrTab.staff,
                    label: Text(l10n.hrTabStaff),
                  ),
                  ButtonSegment(
                    value: _HrTab.shifts,
                    label: Text(l10n.hrTabShifts),
                  ),
                ],
                selected: <_HrTab>{_tab},
                onSelectionChanged: (sel) => setState(() => _tab = sel.first),
              ),
              if (_tab == _HrTab.staff)
                FilledButton.icon(
                  onPressed: _addStaff,
                  icon: const Icon(Icons.person_add_outlined),
                  label: Text(l10n.addStaffAction),
                )
              else
                FilledButton.icon(
                  onPressed: () => _scheduleShift(staffList),
                  icon: const Icon(Icons.schedule),
                  label: Text(l10n.scheduleShiftAction),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _tab == _HrTab.staff
                ? staffAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) =>
                        Center(child: Text(l10n.errorGeneric(e.toString()))),
                    data: (list) {
                      if (list.isEmpty) {
                        return Center(child: Text(l10n.staffEmpty));
                      }
                      return ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, idx) {
                          final s = list[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(s.fullName),
                              subtitle: Text(
                                '${s.email} • ${l10n.staffRoleLabel(s.role)} • ${s.payType} '
                                '${CurrencyFormatter.formatMoney(s.payRate, widget.defaultOutlet.currencyCode)}',
                              ),
                              trailing: s.hasPin
                                  ? Chip(label: Text(l10n.pinConfiguredBadge))
                                  : null,
                            ),
                          );
                        },
                      );
                    },
                  )
                : shiftsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) =>
                        Center(child: Text(l10n.errorGeneric(e.toString()))),
                    data: (shifts) {
                      if (shifts.isEmpty) {
                        return Center(child: Text(l10n.shiftsEmpty));
                      }
                      return ListView.builder(
                        itemCount: shifts.length,
                        itemBuilder: (context, idx) {
                          final sh = shifts[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(
                                staffNameById[sh.staffId] ?? sh.staffId,
                              ),
                              subtitle: Text(
                                '${fmtDateTime(sh.scheduledStart)} – ${fmtDateTime(sh.scheduledEnd)} • ${sh.status}',
                              ),
                              trailing: switch (sh.status) {
                                'scheduled' => FilledButton.tonal(
                                    onPressed: () async {
                                      await ref
                                          .read(ramuApiClientProvider)
                                          .clockInShift(sh.id);
                                      ref.invalidate(adminShiftsProvider);
                                    },
                                    child: Text(l10n.clockInAction),
                                  ),
                                'clocked_in' => FilledButton(
                                    onPressed: () async {
                                      await ref
                                          .read(ramuApiClientProvider)
                                          .clockOutShift(sh.id);
                                      ref.invalidate(adminShiftsProvider);
                                    },
                                    child: Text(l10n.clockOutAction),
                                  ),
                                _ => Chip(label: Text(sh.status)),
                              },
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
