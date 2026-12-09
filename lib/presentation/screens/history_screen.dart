import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/carepet_design.dart';
import '../../domain/models/booking_history_item.dart';
import '../state/booking_history_controller.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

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
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Riwayat Booking')),
      body: RefreshIndicator(
        onRefresh: _state.load,
        child: _body(),
      ),
    ),
  );

  Widget _body() {
    if (_state.isLoading && !_state.hasLoaded) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(
            height: 280,
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }
    if (_state.error != null && _state.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 120),
          const Icon(
            Icons.cloud_off_outlined,
            size: 52,
            color: CarePetColors.dusk,
          ),
          const SizedBox(height: 16),
          const Text(
            'Riwayat belum dapat dimuat',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(_state.error!, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          Center(
            child: FilledButton.icon(
              onPressed: _state.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ),
          const SizedBox(height: 150),
        ],
      );
    }
    if (_state.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 120),
          Icon(
            Icons.receipt_long_outlined,
            size: 52,
            color: CarePetColors.denim,
          ),
          SizedBox(height: 16),
          Text(
            'Belum ada riwayat booking',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          Text(
            'Booking yang Anda ajukan akan muncul di sini.',
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 180),
        ],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        if (_state.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Pembaruan gagal: ${_state.error}',
              style: const TextStyle(color: CarePetColors.dusk),
            ),
          ),
        for (final item in _state.items) _BookingHistoryCard(item: item),
      ],
    );
  }
}

class _BookingHistoryCard extends StatelessWidget {
  const _BookingHistoryCard({required this.item});

  final BookingHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final date = item.startDate == null
        ? 'Tanggal tidak tersedia'
        : DateFormat('d MMMM yyyy', 'id_ID').format(item.startDate!);
    final dateLabel = item.endDate != null &&
            item.startDate != null &&
            !DateUtils.isSameDay(item.startDate, item.endDate)
        ? '$date – ${DateFormat('d MMMM yyyy', 'id_ID').format(item.endDate!)}'
        : date;
    final timeLabel = item.timeSlot == null ? '—' : item.timeSlot!;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: CarePetColors.denim.withValues(alpha: .3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.petName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _StatusPill(status: item.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              item.serviceName,
              style: const TextStyle(color: CarePetColors.dusk),
            ),
            const Divider(height: 22),
            _DetailRow(icon: Icons.calendar_today_outlined, label: dateLabel),
            const SizedBox(height: 8),
            _DetailRow(icon: Icons.schedule_outlined, label: timeLabel),
          ],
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
      Icon(icon, size: 17, color: CarePetColors.denim),
      const SizedBox(width: 8),
      Expanded(child: Text(label)),
    ],
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (status.toLowerCase()) {
      'in progress' => ('Menunggu', Icons.hourglass_top_rounded),
      'approved' => ('Disetujui', Icons.check_circle_outline),
      'checked_in' => ('Sedang diproses', Icons.pets_outlined),
      'complete' || 'completed' => ('Selesai', Icons.task_alt_rounded),
      'rejected' => ('Ditolak', Icons.cancel_outlined),
      _ => (status, Icons.info_outline),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CarePetColors.denim.withValues(alpha: .2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: CarePetColors.dusk),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
