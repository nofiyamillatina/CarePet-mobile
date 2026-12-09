import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/carepet_design.dart';
import '../../domain/models/booking_history_item.dart';
import '../state/booking_history_controller.dart';
import '../widgets/carepet_header.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.selectedTab,
    required this.onSelectTab,
    this.refreshSignal = 0,
  });

  final int selectedTab;
  final ValueChanged<int> onSelectTab;
  final int refreshSignal;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _state = BookingHistoryController();

  @override
  void initState() {
    super.initState();
    _state.load();
  }

  @override
  void didUpdateWidget(covariant HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSignal != widget.refreshSignal) {
      _state.load();
    }
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  Future<void> _confirmCancel(BookingHistoryItem item) async {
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
    final ok = await _state.cancelBooking(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Booking berhasil dibatalkan.'
              : (_state.error ?? 'Gagal membatalkan booking.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => Column(
      children: [
        CarePetHeader(
          title: 'Detail Booking',
          subtitle: 'Tarik untuk memperbarui status',
          selectedTab: widget.selectedTab,
          onSelectTab: widget.onSelectTab,
        ),
        Expanded(
          child: RefreshIndicator(onRefresh: _state.load, child: _body()),
        ),
      ],
    ),
  );

  Widget _body() {
    if (_state.isLoading && !_state.hasLoaded) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(
            height: 280,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2.2)),
          ),
        ],
      );
    }
    if (_state.error != null && _state.items.isEmpty) {
      return ListView(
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
                  size: 46,
                  color: CarePetColors.denim,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Detail booking belum dapat dimuat',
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
                  onPressed: _state.load,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ],
      );
    }
    if (_state.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 80),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: CarePetStyle.card(),
            child: const Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 46,
                  color: CarePetColors.denim,
                ),
                SizedBox(height: 12),
                Text(
                  'Belum ada riwayat booking',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: CarePetColors.ink,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Booking yang Anda ajukan dari Beranda akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: CarePetColors.denim),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final selected = _state.selectedItem ?? _state.items.first;
    final others = _state.items.where((i) => i.id != selected.id).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        if (_state.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: CarePetStyle.callout(),
              child: Text(
                'Pembaruan gagal: ${_state.error}',
                style: const TextStyle(fontSize: 12, color: CarePetColors.ink),
              ),
            ),
          ),
        _SelectedBookingDetail(
          item: selected,
          isCancelling: _state.isCancelling,
          onCancel: () => _confirmCancel(selected),
        ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Riwayat booking lainnya',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: CarePetColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in others)
            _BookingHistoryCard(
              item: item,
              onTap: () => _state.selectItem(item),
            ),
        ],
      ],
    );
  }
}

class _SelectedBookingDetail extends StatelessWidget {
  const _SelectedBookingDetail({
    required this.item,
    required this.isCancelling,
    required this.onCancel,
  });

  final BookingHistoryItem item;
  final bool isCancelling;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final normalized = item.status.toLowerCase();
    final statusTitle = switch (normalized) {
      'in progress' => 'Menunggu konfirmasi admin',
      'approved' => 'Booking disetujui admin',
      'checked_in' || 'checked-in' => 'Hewan sudah check-in',
      'complete' || 'completed' => 'Booking selesai',
      'rejected' => 'Booking ditolak',
      'cancelled' => 'Booking dibatalkan',
      _ => 'Status booking: ${item.status}',
    };
    final date = item.startDate == null
        ? 'Tanggal tidak tersedia'
        : DateFormat('dd MMM yyyy', 'id_ID').format(item.startDate!);
    final dateLabel =
        item.endDate != null &&
            item.startDate != null &&
            !DateUtils.isSameDay(item.startDate, item.endDate)
        ? '$date – ${DateFormat('dd MMM yyyy', 'id_ID').format(item.endDate!)} (${item.endDate!.difference(item.startDate!).inDays} malam)'
        : date;
    final adminNote = RegExp(
      r'\[Check-in\]\s*(.*)',
    ).firstMatch(item.animalConditionReason)?.group(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _StatusPill(status: item.status),
        ),
        const SizedBox(height: 10),
        Text(
          statusTitle,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: CarePetColors.ink,
          ),
        ),
        if (normalized == 'rejected' && item.rejectionReason.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Alasan admin: ${item.rejectionReason}',
            style: const TextStyle(fontSize: 13, color: CarePetColors.dusk),
          ),
        ],
        const SizedBox(height: 14),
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
                item.displayCode,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: CarePetColors.ink,
                ),
              ),
              const Divider(height: 24),
              Text(
                item.petSubtitle.isEmpty
                    ? item.petName
                    : '${item.petName} · ${item.petSubtitle}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: CarePetColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.serviceName,
                style: const TextStyle(color: CarePetColors.dusk),
              ),
              const SizedBox(height: 10),
              _DetailRow(icon: Icons.calendar_today_outlined, label: dateLabel),
              if (item.timeSlot != null) ...[
                const SizedBox(height: 6),
                _DetailRow(
                  icon: Icons.schedule_outlined,
                  label: 'Sesi ${item.timeSlot}',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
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
          padding: const EdgeInsets.all(14),
          decoration: CarePetStyle.card(),
          child: Text(
            item.animalConditionReason.isEmpty
                ? 'Tidak ada catatan.'
                : item.animalConditionReason,
            style: const TextStyle(color: CarePetColors.ink),
          ),
        ),
        const SizedBox(height: 14),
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
          padding: const EdgeInsets.all(14),
          decoration: CarePetStyle.callout(),
          child: Text(
            (normalized == 'checked_in' ||
                    normalized == 'checked-in' ||
                    normalized == 'complete' ||
                    normalized == 'completed')
                ? (adminNote?.isNotEmpty == true
                      ? adminNote!
                      : 'Hewan sedang/telah ditangani oleh tim CarePet.')
                : 'Catatan operasional admin akan tampil setelah hewan check-in.',
            style: const TextStyle(fontSize: 13, color: CarePetColors.ink),
          ),
        ),
        if (item.status == 'In Progress') ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: isCancelling ? null : onCancel,
            child: isCancelling
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Batalkan booking'),
          ),
        ],
      ],
    );
  }
}

class _BookingHistoryCard extends StatelessWidget {
  const _BookingHistoryCard({required this.item, required this.onTap});

  final BookingHistoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = item.startDate == null
        ? 'Tanggal tidak tersedia'
        : DateFormat('d MMM yyyy', 'id_ID').format(item.startDate!);
    final dateLabel =
        item.endDate != null &&
            item.startDate != null &&
            !DateUtils.isSameDay(item.startDate, item.endDate)
        ? '$date – ${DateFormat('d MMM yyyy', 'id_ID').format(item.endDate!)}'
        : date;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: CarePetStyle.card(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CarePetStyle.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayCode,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: CarePetColors.dusk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.petName} · ${item.serviceName}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: CarePetColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.timeSlot == null
                          ? dateLabel
                          : '$dateLabel · ${item.timeSlot}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: CarePetColors.denim,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusPill(status: item.status),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 16, color: CarePetColors.denim),
      const SizedBox(width: 8),
      Expanded(
        child: Text(label, style: const TextStyle(color: CarePetColors.ink)),
      ),
    ],
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status.toLowerCase()) {
      'in progress' => (
        'In Progress',
        CarePetColors.softCallout,
        CarePetColors.ink,
      ),
      'approved' => ('Approved', CarePetColors.dusk, CarePetColors.white),
      'checked_in' ||
      'checked-in' => ('Checked-in', CarePetColors.prussian, CarePetColors.white),
      'complete' ||
      'completed' => ('Completed', CarePetColors.ink, CarePetColors.white),
      'rejected' => (
        'Rejected',
        CarePetColors.disabledSlot,
        CarePetColors.dusk,
      ),
      'cancelled' => (
        'Cancelled',
        CarePetColors.disabledSlot,
        CarePetColors.denim,
      ),
      _ => (status, CarePetColors.softCallout, CarePetColors.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
