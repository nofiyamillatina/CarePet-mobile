import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';
import '../../domain/models/availability.dart';
import '../state/home_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onBook});
  final ValueChanged<String> onBook;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _state = HomeController();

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

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _state.selectedDate,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) _state.selectDate(date);
  }

  void _choose(String mode) {
    _state.selectService(mode);
    widget.onBook(mode);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => RefreshIndicator(
      onRefresh: () => _state.load(refresh: true),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [CarePetColors.prussian, CarePetColors.dusk],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: CarePetColors.ink.withValues(alpha: .16),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo!',
                        style: TextStyle(
                          fontSize: 14,
                          color: CarePetColors.alabaster.withValues(alpha: .8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Selamat datang di CarePet',
                        style: TextStyle(
                          fontSize: 22,
                          height: 1.2,
                          color: CarePetColors.alabaster,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Semua kebutuhan si manis, lebih terencana.',
                        style: TextStyle(
                          color: CarePetColors.alabaster.withValues(alpha: .85),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: CarePetColors.denim.withValues(alpha: .35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.pets,
                    color: CarePetColors.alabaster,
                    size: 30,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pilih layanan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
              ],
            ),
          ),
          if (_state.isLoading && _state.services.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (_state.error != null)
            _errorCard(_state.error!)
          else if (_state.services.isEmpty)
            _errorCard('Layanan belum tersedia saat ini.')
          else ...[
            _serviceCard(
              title: 'Grooming',
              description: 'Mandi, pengeringan, dan perawatan bulu.',
              extra:
                  'Maksimal ${_state.serviceOfType('grooming')?.capacity ?? 0} hewan per sesi.',
              onTap: () => _choose('grooming'),
            ),
            _serviceCard(
              title: 'Penitipan',
              description: 'Tempat menginap untuk hewan kesayangan.',
              extra:
                  'Kapasitas maksimal ${_state.serviceOfType('boarding')?.capacity ?? 0} kandang per malam.',
              onTap: () => _choose('boarding'),
            ),
            _serviceCard(
              title: 'Grooming + Penitipan',
              description: 'Dua layanan dalam satu pemesanan. Cek slot jam dan kandang sekaligus.',
              extra: 'Jadwal kedua layanan perlu tersedia.',
              onTap: () => _choose('combo'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Cek kuota mandiri',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      '${_state.selectedDate.day}/${_state.selectedDate.month}/${_state.selectedDate.year}',
                    ),
                  ),
                ],
              ),
            ),
            if (_state.selectedService == 'grooming' ||
                _state.selectedService == 'combo')
              _availabilityTile(
                future: _state.availabilityFor('grooming'),
                serviceType: 'grooming',
              ),
            if (_state.selectedService == 'boarding' ||
                _state.selectedService == 'combo')
              _availabilityTile(
                future: _state.availabilityFor('boarding'),
                serviceType: 'boarding',
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: FilledButton(
                onPressed: () => widget.onBook(_state.selectedService),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: CarePetColors.dusk,
                ),
                child: const Text('Cek Jadwal & Booking'),
              ),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _serviceCard({
    required String title,
    required String description,
    required String extra,
    required VoidCallback onTap,
  }) => Card(
    color: CarePetColors.alabaster,
    margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: CarePetColors.denim.withValues(alpha: .3)),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: CarePetColors.denim.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                title.contains('Penitipan')
                    ? Icons.hotel_outlined
                    : Icons.content_cut_rounded,
                color: CarePetColors.dusk,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(color: CarePetColors.dusk),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    extra,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CarePetColors.dusk,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: CarePetColors.denim),
          ],
        ),
      ),
    ),
  );

  Widget _errorCard(String message) => Padding(
    padding: const EdgeInsets.all(20),
    child: Card(
      child: Padding(padding: const EdgeInsets.all(16), child: Text(message)),
    ),
  );

  Widget _availabilityTile({
    required Future<Availability>? future,
    required String serviceType,
  }) => FutureBuilder<Availability>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: LinearProgressIndicator(),
        );
      }
      if (snapshot.hasError) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(snapshot.error.toString()),
        );
      }
      final data = snapshot.data;
      if (data == null) return const SizedBox.shrink();
      if (serviceType == 'boarding') {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Text(
            'Penitipan · ${data.remaining} dari ${data.capacity} kandang tersisa untuk tanggal yang dipilih.',
            style: const TextStyle(fontSize: 13),
          ),
        );
      }
      if (data.groomingSlots.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text('Belum ada sesi grooming tersedia.'),
        );
      }
      final free = data.groomingSlots.where((slot) => slot.available).length;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Grooming · $free sesi masih tersedia dari ${data.groomingSlots.length} sesi.',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: data.groomingSlots
                  .map(
                    (slot) => Chip(
                      label: Text(
                        '${slot.time} · ${slot.available ? '${slot.remaining} slot' : 'Penuh'}',
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      );
    },
  );
}
