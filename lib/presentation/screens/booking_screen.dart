import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/carepet_design.dart';
import '../../domain/models/availability.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/pet.dart';
import '../state/booking_controller.dart';
import '../widgets/carepet_header.dart';
import 'pet_form_screen.dart';

typedef BookingDetailStateChanged = void Function(
  bool visible,
  VoidCallback? onBack,
);

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.selection,
    this.onViewHistory,
    this.onDetailStateChanged,
  });

  final String selection;
  final VoidCallback? onViewHistory;
  final BookingDetailStateChanged? onDetailStateChanged;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _state = BookingController();
  final _condition = TextEditingController();

  @override
  void initState() {
    super.initState();
    _state.load(selectedMode: widget.selection);
  }

  @override
  void didUpdateWidget(covariant BookingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selection != widget.selection) {
      _state.load(selectedMode: widget.selection);
    }
  }

  @override
  void dispose() {
    _state.dispose();
    _condition.dispose();
    super.dispose();
  }

  Future<void> _choosePet() async {
    final pet = await showModalBottomSheet<Pet>(
      context: context,
      backgroundColor: CarePetColors.white,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Pilih hewan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: CarePetColors.ink,
                ),
              ),
            ),
            ..._state.pets.map(
              (pet) => ListTile(
                leading: const CircleAvatar(
                  backgroundColor: CarePetColors.softCallout,
                  child: Icon(Icons.pets, color: CarePetColors.ink),
                ),
                title: Text(
                  pet.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  pet.subtitle.isEmpty ? pet.species : pet.subtitle,
                  style: const TextStyle(color: CarePetColors.denim),
                ),
                onTap: () => Navigator.pop(sheetContext, pet),
                trailing: IconButton(
                  tooltip: 'Edit hewan',
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: CarePetColors.dusk,
                  ),
                  onPressed: () async {
                    final result = await Navigator.push<Pet>(
                      sheetContext,
                      MaterialPageRoute(
                        builder: (_) => PetFormScreen(pet: pet),
                      ),
                    );
                    if (result != null && sheetContext.mounted) {
                      Navigator.pop(sheetContext, result);
                    }
                  },
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add, color: CarePetColors.dusk),
              title: const Text(
                'Tambah data hewan',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: CarePetColors.dusk,
                ),
              ),
              onTap: () async {
                final result = await Navigator.push<Pet>(
                  sheetContext,
                  MaterialPageRoute(builder: (_) => const PetFormScreen()),
                );
                if (result != null && sheetContext.mounted) {
                  Navigator.pop(sheetContext, result);
                }
              },
            ),
          ],
        ),
      ),
    );
    if (pet != null) _selectPet(pet);
  }

  Future<void> _addPet() async {
    final pet = await Navigator.push<Pet>(
      context,
      MaterialPageRoute(builder: (_) => const PetFormScreen()),
    );
    if (pet != null) _selectPet(pet);
  }

  void _selectPet(Pet pet) {
    _state.selectPet(pet);
    if (_condition.text.trim().isEmpty) _condition.text = pet.specialNotes;
  }

  Future<void> _pickGroomingDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _state.groomingDate,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) _state.setGroomingDate(date);
  }

  Future<void> _pickBoardingStart() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _state.boardingStart,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) _state.setBoardingDates(start: date);
  }

  Future<void> _pickBoardingEnd() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _state.boardingEnd.isBefore(_state.boardingStart)
          ? _state.boardingStart
          : _state.boardingEnd,
      firstDate: _state.boardingStart,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) _state.setBoardingDates(end: date);
  }

  Future<void> _submit() async {
    final receipt = await _state.submit(condition: _condition.text);
    if (receipt != null) _notifyDetailState(true);
    if (receipt == null && mounted && _state.error != null) {
      _showMessage(_state.error!);
    }
  }

  void _returnToForm() {
    _state.returnToForm();
    _notifyDetailState(false);
  }

  void _notifyDetailState(bool visible) {
    widget.onDetailStateChanged?.call(
      visible,
      visible ? _returnToForm : null,
    );
  }

  Future<void> _refreshBooking() async {
    await _state.refreshBookingDetails();
    if (mounted && _state.error != null) _showMessage(_state.error!);
  }

  Future<void> _cancelBooking() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan booking?'),
        content: const Text(
          'Kuota layanan akan dikembalikan secara otomatis setelah booking dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, batalkan'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await _state.cancelBooking();
    if (!mounted) return;
    if (ok) {
      _showMessage('Booking berhasil dibatalkan.');
    } else if (_state.error != null) {
      _showMessage(_state.error!);
    }
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) {
      final receipt = _state.receipt;
      if (receipt != null) {
        return _BookingDetailView(
          receipt: receipt,
          isBusy: _state.isSubmitting,
          onBack: _returnToForm,
          onViewHistory: widget.onViewHistory,
          onRefresh: _refreshBooking,
          onCancel: _cancelBooking,
        );
      }
      return Column(
        children: [
          const CarePetHeader(
            title: 'Ajukan booking',
            subtitle: 'Grooming & penitipan',
          ),
          if (widget.onViewHistory != null)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 16, 0),
                child: TextButton.icon(
                  onPressed: widget.onViewHistory,
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: const Text('Riwayat booking'),
                  style: TextButton.styleFrom(
                    foregroundColor: CarePetColors.dusk,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            ),
          Expanded(child: _body()),
        ],
      );
    },
  );

  Widget _body() {
    if (_state.isLoading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.2));
    }
    if (_state.error != null && _state.services.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _state.load(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 80),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: CarePetStyle.card(),
              child: Column(
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 44,
                    color: CarePetColors.denim,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Data booking gagal dimuat',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: CarePetColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _state.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: CarePetColors.denim,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => _state.load(refresh: true),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    if (_state.services.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _state.load(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 80),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: CarePetStyle.card(),
              child: Column(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 44,
                    color: CarePetColors.denim,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Belum ada layanan tersedia',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: CarePetColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Layanan yang bisa dipesan akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: CarePetColors.denim),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => _state.load(refresh: true),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _state.load(refresh: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _sectionTitle('1. Hewan & layanan'),
          const SizedBox(height: 10),
          _petPicker(),
          const SizedBox(height: 12),
          _modePicker(),
          if (_state.needsGrooming) ...[
            const SizedBox(height: 24),
            _sectionTitle('2. Jadwal grooming'),
            const SizedBox(height: 8),
            _dateButton(
              label: 'Pilih tanggal',
              value: _state.groomingDate,
              onTap: _pickGroomingDate,
            ),
            const SizedBox(height: 12),
            _groomingSlots(),
            _bookingFieldErrors(const ['schedule', 'time_slot', 'start_date']),
          ],
          if (_state.needsBoarding) ...[
            const SizedBox(height: 24),
            _sectionTitle(
              _state.needsGrooming
                  ? '3. Jadwal penitipan'
                  : '2. Jadwal penitipan',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _dateButton(
                    label: 'Masuk',
                    value: _state.boardingStart,
                    onTap: _pickBoardingStart,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _dateButton(
                    label: 'Keluar',
                    value: _state.boardingEnd,
                    onTap: _pickBoardingEnd,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _boardingNights(),
            _bookingFieldErrors(const ['schedule', 'start_date', 'end_date']),
          ],
          const SizedBox(height: 24),
          _sectionTitle(
            '${_state.needsGrooming && _state.needsBoarding
                ? '4'
                : _state.needsGrooming || _state.needsBoarding
                ? '3'
                : '2'}. Kondisi / penyakit hewan',
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _condition,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Contoh: Kulit sensitif, alergi terhadap pewangi.',
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: CarePetStyle.callout(),
            child: const Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: CarePetColors.dusk),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pembayaran dilakukan langsung di pet shop.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: CarePetColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _state.isSubmitting ? null : _submit,
            child: _state.isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: CarePetColors.white,
                    ),
                  )
                : const Text('Ajukan booking'),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: CarePetColors.ink,
    ),
  );

  Widget _bookingFieldErrors(List<String> keys) {
    final messages = _state.fieldErrors.entries
        .where((entry) => keys.any((key) => entry.key.contains(key)))
        .map((entry) => entry.value)
        .toSet();
    if (messages.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        messages.join('\n'),
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }

  Widget _petPicker() {
    if (_state.pets.isEmpty) {
      return OutlinedButton.icon(
        onPressed: _addPet,
        icon: const Icon(Icons.add),
        label: const Text('Tambah data hewan'),
      );
    }
    final pet = _state.selectedPet ?? _state.pets.first;
    return Container(
      decoration: CarePetStyle.card(),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: CarePetColors.softCallout,
          child: Icon(Icons.pets, color: CarePetColors.ink),
        ),
        title: Text(
          pet.name,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: CarePetColors.ink,
          ),
        ),
        subtitle: Text(
          pet.subtitle.isEmpty ? pet.species : pet.subtitle,
          style: const TextStyle(color: CarePetColors.denim),
        ),
        trailing: TextButton(onPressed: _choosePet, child: const Text('Ganti')),
      ),
    );
  }

  Widget _modePicker() {
    const items = [
      ('grooming', 'Grooming'),
      ('boarding', 'Penitipan'),
      ('combo', 'Gabungan'),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _modePill(
              value: items[i].$1,
              label: items[i].$2,
              selected: _state.mode == items[i].$1,
            ),
          ),
        ],
      ],
    );
  }

  Widget _modePill({
    required String value,
    required String label,
    required bool selected,
  }) => Material(
    color: selected ? CarePetColors.dusk : CarePetColors.white,
    borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
    child: InkWell(
      onTap: () => _state.setMode(value),
      borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(CarePetStyle.pillRadius),
          border: Border.all(
            color: selected ? CarePetColors.dusk : CarePetColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? CarePetColors.white : CarePetColors.ink,
          ),
        ),
      ),
    ),
  );

  Widget _dateButton({
    required String label,
    required DateTime value,
    required VoidCallback onTap,
  }) => InkWell(
    borderRadius: BorderRadius.circular(CarePetStyle.inputRadius),
    onTap: onTap,
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(
          Icons.calendar_month_outlined,
          color: CarePetColors.dusk,
        ),
      ),
      child: Text(
        DateFormat('dd MMM yyyy', 'id_ID').format(value),
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: CarePetColors.ink,
        ),
      ),
    ),
  );

  Widget _groomingSlots() => FutureBuilder<Availability>(
    future: _state.groomingAvailability,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const LinearProgressIndicator();
      }
      if (snapshot.hasError) {
        return Text(
          snapshot.error.toString(),
          style: const TextStyle(color: CarePetColors.dusk),
        );
      }
      final slots = snapshot.data?.groomingSlots ?? const <GroomingSlot>[];
      if (slots.isEmpty) {
        return const Text(
          'Tidak ada sesi pada tanggal ini.',
          style: TextStyle(color: CarePetColors.denim),
        );
      }
      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 520 ? 4 : 3;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slots.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 72,
            ),
            itemBuilder: (context, index) {
              final slot = slots[index];
              return _GroomingSlotCard(
                slot: slot,
                selected: _state.selectedTime == slot.time,
                onTap: slot.available
                    ? () => _state.selectTime(slot.time)
                    : null,
              );
            },
          );
        },
      );
    },
  );

  Widget _boardingNights() => FutureBuilder<List<NightAvailability>>(
    future: _state.boardingAvailability,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const LinearProgressIndicator();
      }
      if (snapshot.hasError) {
        return Text(
          snapshot.error.toString(),
          style: const TextStyle(color: CarePetColors.dusk),
        );
      }
      final nights = snapshot.data ?? const <NightAvailability>[];
      if (nights.isEmpty) {
        return const Text(
          'Pilih tanggal penitipan.',
          style: TextStyle(color: CarePetColors.denim),
        );
      }
      final nightCount = _state.boardingEnd
          .difference(_state.boardingStart)
          .inDays;
      final allAvailable = nights.every((n) => n.availability.remaining > 0);
      final summaryLine = nights
          .map(
            (n) =>
                '${DateFormat('dd MMM', 'id_ID').format(n.date)}: ${n.availability.remaining} kandang',
          )
          .join(' • ');
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: CarePetStyle.callout(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              summaryLine,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: CarePetColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$nightCount malam • ${allAvailable ? 'Tersedia di seluruh rentang' : 'Ada malam yang penuh'}',
              style: const TextStyle(fontSize: 12, color: CarePetColors.dusk),
            ),
          ],
        ),
      );
    },
  );
}

class _GroomingSlotCard extends StatelessWidget {
  const _GroomingSlotCard({
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final GroomingSlot slot;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final disabled = !slot.available;
    final background = disabled
        ? CarePetColors.disabledSlot
        : selected
        ? CarePetColors.dusk
        : CarePetColors.white;
    final foreground = disabled
        ? CarePetColors.denim
        : selected
        ? CarePetColors.white
        : CarePetColors.ink;
    final borderColor = disabled
        ? CarePetColors.border
        : selected
        ? CarePetColors.dusk
        : CarePetColors.border;
    final availability = disabled ? 'Penuh' : '${slot.remaining} slot';

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(CarePetStyle.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CarePetStyle.cardRadius),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CarePetStyle.cardRadius),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                slot.time,
                style: TextStyle(
                  color: foreground,
                  fontSize: 16,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                availability,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingDetailView extends StatelessWidget {
  const _BookingDetailView({
    required this.receipt,
    required this.isBusy,
    required this.onBack,
    required this.onRefresh,
    required this.onCancel,
    this.onViewHistory,
  });

  final BookingReceipt receipt;
  final bool isBusy;
  final VoidCallback onBack;
  final VoidCallback? onViewHistory;
  final Future<void> Function() onRefresh;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final status = receipt.bookings.first.status;
    final statusTitle = switch (status) {
      'In Progress' => 'Menunggu konfirmasi admin',
      'approved' || 'Approved' => 'Booking disetujui admin',
      'checked_in' || 'Checked-in' => 'Hewan sudah check-in',
      'complete' || 'completed' || 'Completed' => 'Booking selesai',
      'rejected' || 'Rejected' => 'Booking ditolak',
      'cancelled' || 'Cancelled' => 'Booking dibatalkan',
      _ => 'Status booking: $status',
    };
    final statusDescription = switch (status) {
      'In Progress' =>
        'Pengajuan diterima dan menunggu konfirmasi admin. Kuota sementara ditahan untuk booking ini.',
      'approved' || 'Approved' => 'Admin telah menyetujui pengajuan booking ini.',
      'checked_in' || 'Checked-in' =>
        'Hewan telah check-in dan sedang ditangani pet shop.',
      'complete' || 'completed' || 'Completed' =>
        'Layanan untuk booking ini telah selesai.',
      'rejected' || 'Rejected' =>
        'Pengajuan ditolak dan kuota telah dikembalikan.',
      'cancelled' || 'Cancelled' =>
        'Booking dibatalkan dan kuota layanan telah dikembalikan.',
      _ => 'Tarik ke bawah untuk memperbarui status booking.',
    };
    final serviceLabel = switch (receipt.mode) {
      'combo' => 'Grooming + Penitipan',
      'boarding' => 'Penitipan',
      _ => 'Grooming',
    };
    final condition = receipt.bookings.first.animalConditionReason.isNotEmpty
        ? receipt.bookings.first.animalConditionReason
        : receipt.condition;
    final adminNote = RegExp(r'\[Check-in\]\s*(.*)').firstMatch(condition)?.group(1);
    final rejectionReason = receipt.bookings.first.rejectionReason;

    return Column(
      children: [
        CarePetHeader(
          title: 'Detail Booking',
          subtitle: 'Tarik untuk memperbarui status',
          onBack: onBack,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: CarePetColors.dusk,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: CarePetColors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    statusTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: CarePetColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    statusDescription,
                    style: const TextStyle(
                      fontSize: 13,
                      color: CarePetColors.dusk,
                    ),
                  ),
                  if (rejectionReason.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Alasan admin: $rejectionReason',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: CarePetColors.ink,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: CarePetStyle.card(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KODE BOOKING',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                            color: CarePetColors.denim,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          receipt.displayCode,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            color: CarePetColors.ink,
                          ),
                        ),
                        const Divider(height: 24),
                        Text(
                          '${receipt.pet.name} · ${receipt.pet.subtitle.isEmpty ? receipt.pet.species : receipt.pet.subtitle}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: CarePetColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          serviceLabel,
                          style: const TextStyle(color: CarePetColors.dusk),
                        ),
                        if (receipt.mode != 'boarding') ...[
                          const SizedBox(height: 6),
                          Text(
                            'Grooming: ${DateFormat('dd MMM yyyy', 'id_ID').format(receipt.groomingDate)}, ${receipt.groomingTime ?? '-'}',
                            style: const TextStyle(color: CarePetColors.ink),
                          ),
                        ],
                        if (receipt.mode != 'grooming') ...[
                          const SizedBox(height: 6),
                          Text(
                            'Penitipan: ${DateFormat('dd MMM yyyy', 'id_ID').format(receipt.boardingStart)} – ${DateFormat('dd MMM yyyy', 'id_ID').format(receipt.boardingEnd)} (${receipt.boardingEnd.difference(receipt.boardingStart).inDays} malam)',
                            style: const TextStyle(color: CarePetColors.ink),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Catatan kondisi hewan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: CarePetColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: CarePetStyle.card(),
                    child: Text(
                      condition.isEmpty ? 'Tidak ada catatan.' : condition,
                      style: const TextStyle(color: CarePetColors.ink),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Catatan admin',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: CarePetColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: CarePetStyle.callout(),
                    child: Text(
                      adminNote?.isNotEmpty == true
                          ? adminNote!
                          : 'Catatan admin akan muncul setelah hewan check-in. Tarik layar ke bawah untuk memperbarui status.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: CarePetColors.ink,
                      ),
                    ),
                  ),
                  if (status == 'In Progress') ...[
                    const SizedBox(height: 18),
                    OutlinedButton(
                      onPressed: isBusy ? null : onCancel,
                      child: isBusy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Batalkan booking'),
                    ),
                  ],
                  if (onViewHistory != null) ...[
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        onBack();
                        onViewHistory?.call();
                      },
                      child: const Text('Lihat Riwayat Booking'),
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: onBack,
                    child: const Text('Buat booking baru'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
