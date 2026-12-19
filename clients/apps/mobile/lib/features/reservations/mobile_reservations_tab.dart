import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/mobile_l10n_helpers.dart';
import '../auth/customer_auth_sheet.dart';
import '../mobile_providers.dart';

class MobileReservationsTab extends ConsumerWidget {
  const MobileReservationsTab({required this.outlet, super.key});

  final OutletDto outlet;

  Future<void> _openBookingSheet(BuildContext context, WidgetRef ref) async {
    final customer = ref.read(authControllerProvider).profile?.customer;
    final created = await showModalBottomSheet<ReservationDto>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CreateReservationSheet(
        outlet: outlet,
        defaultName: customer?.fullName ?? '',
        defaultPhone: customer?.phone ?? '',
      ),
    );
    if (created != null && context.mounted) {
      ref.invalidate(customerReservationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            RamuLocalizations.of(context)
                .reservationBookedToast(created.guestName),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final isCustomer = auth.isAuthenticated && auth.profile!.isCustomer;

    if (!isCustomer) {
      return Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.signInRequiredTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(l10n.signInForReservationsPrompt),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => showCustomerAuthSheet(context),
                  child: Text(l10n.signIn),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final reservationsAsync = ref.watch(customerReservationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              Text(
                l10n.reservationsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _openBookingSheet(context, ref),
                icon: const Icon(Icons.event_seat, size: 18),
                label: Text(l10n.bookTableAction),
              ),
            ],
          ),
        ),
        Expanded(
          child: reservationsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text(l10n.errorGeneric(e.toString()))),
            data: (reservations) {
              if (reservations.isEmpty) {
                return RamuMascotEmptyState(
                  pose: RamuMascotPose.hostReserved,
                  message: l10n.noReservationsYet,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: reservations.length,
                itemBuilder: (context, idx) {
                  final r = reservations[idx];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: const Icon(Icons.table_restaurant_outlined),
                      title: Text('${r.guestName} • ${r.partySize}'),
                      subtitle: Text(
                        '${formatDateTime(r.reservedFor)}'
                        '${r.notes != null && r.notes!.isNotEmpty ? '\n${r.notes}' : ''}',
                      ),
                      trailing: Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(l10n.reservationStatusLabel(r.status)),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CreateReservationSheet extends ConsumerStatefulWidget {
  const _CreateReservationSheet({
    required this.outlet,
    required this.defaultName,
    required this.defaultPhone,
  });

  final OutletDto outlet;
  final String defaultName;
  final String defaultPhone;

  @override
  ConsumerState<_CreateReservationSheet> createState() =>
      _CreateReservationSheetState();
}

class _CreateReservationSheetState
    extends ConsumerState<_CreateReservationSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final TextEditingController _notesController = TextEditingController();
  int _partySize = 2;
  String? _selectedTableId;
  late DateTime _date;
  late TimeOfDay _time;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.defaultName);
    _phoneController = TextEditingController(text: widget.defaultPhone);
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _date = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    _time = const TimeOfDay(hour: 18, minute: 0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = RamuLocalizations.of(context);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.guestNameRequired);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final reservedFor = DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      );
      final payload = CreateReservationPayload(
        outletId: widget.outlet.id,
        diningTableId: _selectedTableId,
        guestName: name,
        guestPhone: _phoneController.text.trim(),
        partySize: _partySize,
        reservedFor: reservedFor,
        notes: _notesController.text.trim(),
      );
      final res = await ref
          .read(ramuApiClientProvider)
          .createCustomerReservation(payload);
      if (!mounted) return;
      setState(() => _submitting = false);
      Navigator.of(context).pop(res);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final tables =
        ref.watch(mobileOutletTablesProvider(widget.outlet.id)).valueOrNull ??
            const <DiningTableDto>[];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.newReservationTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.guestNameLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.guestPhoneLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(l10n.partySizeLabel),
                const Spacer(),
                IconButton(
                  onPressed: _partySize > 1
                      ? () => setState(() => _partySize--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$_partySize',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  onPressed: () => setState(() => _partySize++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (picked != null && mounted) {
                        setState(() => _date = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(formatShortDate(_date)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _time,
                      );
                      if (picked != null && mounted) {
                        setState(() => _time = picked);
                      }
                    },
                    icon: const Icon(Icons.schedule, size: 16),
                    label: Text(
                      '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
              ],
            ),
            if (tables.isNotEmpty) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: _selectedTableId,
                decoration: InputDecoration(
                  labelText: l10n.selectTable,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      l10n.noTableSelected,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final t in tables)
                    DropdownMenuItem<String?>(
                      value: t.id,
                      child: Text(
                        l10n.tableOptionLabel(t.tableCode, t.capacity),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (val) => setState(() => _selectedTableId = val),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: l10n.reservationNotesLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.confirm),
            ),
          ],
        ),
      ),
    );
  }
}
