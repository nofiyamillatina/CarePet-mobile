import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/carepet_design.dart';
import '../../domain/models/availability.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/pet.dart';
import '../state/booking_controller.dart';
import 'pet_form_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.selection});
  final String selection;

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
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            ..._state.pets.map(
              (pet) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.pets)),
                title: Text(pet.name),
                subtitle: Text(pet.subtitle),
                onTap: () => Navigator.pop(sheetContext, pet),
                trailing: IconButton(
                  tooltip: 'Edit hewan',
                  icon: const Icon(Icons.edit_outlined),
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
              leading: const Icon(Icons.add),
              title: const Text('Tambah data hewan'),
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
    if (receipt == null && mounted && _state.error != null) {
      _showMessage(_state.error!);
    }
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
          'Backend belum menyediakan endpoint pembatalan oleh pemilik akun. Status booking dan kuota tidak akan berubah.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _state.cancelBooking();
    if (mounted && _state.error != null) _showMessage(_state.error!);
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) {
      final receipt = _state.receipt;
      if (receipt != null) {
        return _BookingDetail(
          receipt: receipt,
          onBack: _state.returnToForm,
          onRefresh: _refreshBooking,
          onCancel: _cancelBooking,
        );
      }
      if (_state.isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (_state.error != null && _state.services.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Ajukan booking')),
          body: RefreshIndicator(
            onRefresh: () => _state.load(refresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: 320,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_state.error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => _state.load(refresh: true),
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      if (_state.services.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Ajukan booking')),
          body: RefreshIndicator(
            onRefresh: () => _state.load(refresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: 320,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              color: CarePetColors.denim.withValues(alpha: .2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.calendar_month_outlined,
                              size: 38,
                              color: CarePetColors.dusk,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Belum ada layanan tersedia',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: CarePetColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Layanan yang bisa dipesan akan muncul di sini. Coba muat ulang beberapa saat lagi.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: CarePetColors.dusk,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Tarik layar ke bawah untuk memperbarui.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: CarePetColors.denim,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return _bookingForm();
    },
  );

  Widget _bookingForm() => Scaffold(
    appBar: AppBar(title: const Text('Ajukan booking')),
    body: RefreshIndicator(
      onRefresh: () => _state.load(refresh: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [CarePetColors.prussian, CarePetColors.dusk],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  color: CarePetColors.alabaster,
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rencanakan kunjungan',
                        style: TextStyle(
                          color: CarePetColors.alabaster,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Grooming & penitipan',
                        style: TextStyle(
                          color: CarePetColors.alabaster,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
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
              label: 'Tanggal grooming',
              value: _state.groomingDate,
              onTap: _pickGroomingDate,
            ),
            const SizedBox(height: 10),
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
            const SizedBox(height: 8),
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
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _state.isSubmitting ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: CarePetColors.dusk,
            ),
            child: _state.isSubmitting
                ? const CircularProgressIndicator(
                    color: CarePetColors.alabaster,
                  )
                : const Text('Ajukan booking'),
          ),
        ],
      ),
    ),
  );

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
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
        style: TextStyle(color: Theme.of(context).colorScheme.error),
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
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.pets)),
        title: Text(pet.name),
        subtitle: Text(pet.subtitle.isEmpty ? pet.species : pet.subtitle),
        trailing: TextButton(onPressed: _choosePet, child: const Text('Ganti')),
      ),
    );
  }

  Widget _modePicker() => SegmentedButton<String>(
    segments: const [
      ButtonSegment(value: 'grooming', label: Text('Grooming')),
      ButtonSegment(value: 'boarding', label: Text('Penitipan')),
      ButtonSegment(value: 'combo', label: Text('Gabungan')),
    ],
    selected: {_state.mode},
    showSelectedIcon: false,
    onSelectionChanged: (selection) => _state.setMode(selection.first),
  );

  Widget _dateButton({
    required String label,
    required DateTime value,
    required VoidCallback onTap,
  }) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: onTap,
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_month),
      ),
      child: Text(DateFormat('dd MMM yyyy', 'id_ID').format(value)),
    ),
  );

  Widget _groomingSlots() => FutureBuilder<Availability>(
    future: _state.groomingAvailability,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const LinearProgressIndicator();
      }
      if (snapshot.hasError) return Text(snapshot.error.toString());
      final slots = snapshot.data?.groomingSlots ?? const <GroomingSlot>[];
      if (slots.isEmpty) return const Text('Tidak ada sesi pada tanggal ini.');
      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 520
              ? 4
              : constraints.maxWidth >= 350
              ? 3
              : 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slots.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 78,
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
      if (snapshot.hasError) return Text(snapshot.error.toString());
      final nights = snapshot.data ?? const <NightAvailability>[];
      if (nights.isEmpty) return const Text('Pilih tanggal penitipan.');
      final nightCount = _state.boardingEnd
          .difference(_state.boardingStart)
          .inDays;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CarePetColors.alabaster,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...nights.map(
              (night) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '${DateFormat('dd MMM', 'id_ID').format(night.date)}: ${night.availability.remaining} kandang tersisa${night.availability.remaining == 0 ? ' · Penuh' : ''}',
                  style: TextStyle(
                    color: night.availability.remaining == 0
                        ? CarePetColors.dusk
                        : null,
                    fontWeight: night.availability.remaining == 0
                        ? FontWeight.w600
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$nightCount malam · ketersediaan dicek untuk setiap malam.',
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
        ? CarePetColors.canvas
        : selected
        ? CarePetColors.dusk
        : CarePetColors.alabaster;
    final foreground = disabled
        ? CarePetColors.dusk.withValues(alpha: .6)
        : selected
        ? CarePetColors.alabaster
        : CarePetColors.ink;
    final borderColor = disabled
        ? CarePetColors.denim.withValues(alpha: .25)
        : selected
        ? CarePetColors.prussian
        : CarePetColors.denim.withValues(alpha: .55);
    final availability = disabled
        ? 'Penuh'
        : '${slot.remaining} slot tersedia';

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                slot.time,
                style: TextStyle(
                  color: foreground,
                  fontSize: 17,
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

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: CarePetColors.alabaster,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(text, style: const TextStyle(fontSize: 12)),
  );
}

class _BookingDetail extends StatelessWidget {
  const _BookingDetail({
    required this.receipt,
    required this.onBack,
    required this.onRefresh,
    required this.onCancel,
  });
  final BookingReceipt receipt;
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final bookingIds = receipt.bookings
        .map((booking) => booking.id)
        .whereType<int>()
        .join(', ');
    final status = receipt.bookings.first.status;
    final statusTitle = switch (status) {
      'In Progress' => 'Menunggu konfirmasi admin',
      'approved' => 'Booking disetujui admin',
      'checked_in' => 'Hewan sudah check-in',
      'complete' => 'Booking selesai',
      'rejected' => 'Booking ditolak',
      _ => 'Status booking: $status',
    };
    final statusDescription = switch (status) {
      'In Progress' => 'Pengajuan diterima, belum disetujui. Kuota sementara ditahan untuk booking ini.',
      'approved' => 'Admin telah menyetujui pengajuan booking ini.',
      'checked_in' => 'Hewan telah check-in dan sedang ditangani pet shop.',
      'complete' => 'Layanan untuk booking ini telah selesai.',
      'rejected' => 'Pengajuan ditolak. Backend mengembalikan kuota ketika admin menolak booking.',
      _ => 'Status ini berasal dari respons pengajuan booking.',
    };
    final serviceLabel = switch (receipt.mode) {
      'combo' => 'Grooming + penitipan',
      'boarding' => 'Penitipan',
      _ => 'Grooming',
    };
    final condition = receipt.bookings.first.animalConditionReason.isNotEmpty
        ? receipt.bookings.first.animalConditionReason
        : receipt.condition;
    final adminNote = RegExp(r'\[Check-in\]\s*(.*)')
        .firstMatch(condition)
        ?.group(1);
    final rejectionReason = receipt.bookings.first.rejectionReason;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Booking')),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(label: Text(status)),
            ),
            const SizedBox(height: 12),
            Text(
              statusTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(statusDescription),
            if (status == 'rejected' && rejectionReason.isNotEmpty)
              Text('Alasan admin: $rejectionReason'),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'KODE BOOKING',
                      style: TextStyle(fontSize: 11, color: CarePetColors.dusk),
                    ),
                    Text(
                      bookingIds.isEmpty ? 'Belum tersedia' : '#$bookingIds',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${receipt.pet.name} · ${receipt.pet.subtitle.isEmpty ? receipt.pet.species : receipt.pet.subtitle}',
                    ),
                    Text(serviceLabel),
                    if (receipt.mode != 'boarding')
                      Text(
                        'Grooming: ${DateFormat('dd MMM yyyy', 'id_ID').format(receipt.groomingDate)}, ${receipt.groomingTime ?? '-'}',
                      ),
                    if (receipt.mode != 'grooming')
                      Text(
                        'Penitipan: ${DateFormat('dd MMM yyyy', 'id_ID').format(receipt.boardingStart)} – ${DateFormat('dd MMM yyyy', 'id_ID').format(receipt.boardingEnd)} (${receipt.boardingEnd.difference(receipt.boardingStart).inDays} malam)',
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Catatan kondisi hewan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(condition.isEmpty ? 'Tidak ada catatan.' : condition),
            const SizedBox(height: 14),
            const Text(
              'Catatan admin',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            _Notice(
              text: status == 'checked_in' || status == 'complete'
                  ? (adminNote?.isNotEmpty == true
                        ? adminNote!
                        : 'Belum ada catatan admin. Backend menyimpan catatan check-in bersama catatan kondisi hewan.')
                  : 'Catatan admin akan muncul setelah hewan check-in. Tarik layar ke bawah untuk memperbarui status jika API detail booking tersedia.',
            ),
            if (status == 'In Progress') ...[
              const SizedBox(height: 14),
              const _Notice(
                text: 'Pembatalan berlaku saat status In Progress. Backend belum menyediakan endpoint pembatalan oleh pet owner. Kuota dikembalikan otomatis saat admin menolak booking.',
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onCancel,
                child: const Text('Batalkan booking'),
              ),
            ],
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onBack,
              child: const Text('Kembali ke formulir booking'),
            ),
          ],
        ),
      ),
    );
  }
}
