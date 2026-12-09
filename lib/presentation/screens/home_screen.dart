import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/carepet_design.dart';
import '../../domain/models/availability.dart';
import '../state/home_controller.dart';
import '../widgets/carepet_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.selectedTab,
    required this.onSelectTab,
    required this.onBook,
  });

  final int selectedTab;
  final ValueChanged<int> onSelectTab;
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
    builder: (context, _) => Column(
      children: [
        CarePetHeader(
          eyebrow: 'Halo!',
          title: 'Selamat datang di CarePet',
          subtitle: 'Semua kebutuhan si manis, lebih terencana.',
          selectedTab: widget.selectedTab,
          onSelectTab: widget.onSelectTab,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _state.load(refresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                const Text(
                  'Pilih layanan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: CarePetColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                if (_state.isLoading && _state.services.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    ),
                  )
                else if (_state.error != null && _state.services.isEmpty)
                  _stateCard(
                    icon: Icons.cloud_off_outlined,
                    title: 'Layanan belum dapat dimuat',
                    message: _state.error!,
                    onRetry: () => _state.load(refresh: true),
                  )
                else if (_state.services.isEmpty)
                  _stateCard(
                    icon: Icons.pets_outlined,
                    title: 'Layanan belum tersedia',
                    message: 'Belum ada layanan yang aktif saat ini.',
                    onRetry: () => _state.load(refresh: true),
                  )
                else ...[
                  _serviceCard(
                    title: 'Grooming',
                    description: 'Mandi, pengeringan, dan perawatan bulu.',
                    extra:
                        'Maksimal ${_state.serviceOfType('grooming')?.capacity ?? 0} hewan per sesi.',
                    icon: Icons.content_cut_rounded,
                    selected: _state.selectedService == 'grooming',
                    onTap: () => _choose('grooming'),
                  ),
                  const SizedBox(height: 10),
                  _serviceCard(
                    title: 'Penitipan',
                    description: 'Tempat menginap untuk hewan kesayangan.',
                    extra:
                        'Kapasitas maksimal ${_state.serviceOfType('boarding')?.capacity ?? 0} kandang per malam.',
                    icon: Icons.hotel_outlined,
                    selected: _state.selectedService == 'boarding',
                    onTap: () => _choose('boarding'),
                  ),
                  const SizedBox(height: 10),
                  _serviceCard(
                    title: 'Grooming + Penitipan',
                    description:
                        'Dua layanan dalam satu pemesanan. Cek slot jam dan kandang sekaligus.',
                    extra: 'Jadwal kedua layanan perlu tersedia.',
                    icon: Icons.auto_awesome_outlined,
                    selected: _state.selectedService == 'combo',
                    onTap: () => _choose('combo'),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Cek kuota mandiri',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: CarePetColors.ink,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: CarePetColors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: CarePetColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_month_outlined,
                                size: 16,
                                color: CarePetColors.dusk,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy',
                                  'id_ID',
                                ).format(_state.selectedDate),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: CarePetColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_state.selectedService == 'grooming' ||
                      _state.selectedService == 'combo')
                    _availabilityTile(
                      future: _state.availabilityFor('grooming'),
                      serviceType: 'grooming',
                    ),
                  if (_state.selectedService == 'boarding' ||
                      _state.selectedService == 'combo') ...[
                    if (_state.selectedService == 'combo')
                      const SizedBox(height: 10),
                    _availabilityTile(
                      future: _state.availabilityFor('boarding'),
                      serviceType: 'boarding',
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: () => widget.onBook(_state.selectedService),
                    child: const Text('Cek Jadwal & Booking'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _serviceCard({
    required String title,
    required String description,
    required String extra,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) => Container(
    decoration: CarePetStyle.card(
      borderColor: selected ? CarePetColors.dusk : CarePetColors.border,
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(CarePetStyle.cardRadius),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected
                    ? CarePetColors.dusk
                    : CarePetColors.softCallout,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected ? CarePetColors.white : CarePetColors.dusk,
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
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: CarePetColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: CarePetColors.dusk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    extra,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CarePetColors.denim,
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

  Widget _stateCard({
    required IconData icon,
    required String title,
    required String message,
    required VoidCallback onRetry,
  }) => Container(
    padding: const EdgeInsets.all(24),
    decoration: CarePetStyle.card(),
    child: Column(
      children: [
        Icon(icon, size: 44, color: CarePetColors.denim),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: CarePetColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: CarePetColors.denim),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Coba lagi'),
        ),
      ],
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
          padding: EdgeInsets.symmetric(vertical: 8),
          child: LinearProgressIndicator(),
        );
      }
      if (snapshot.hasError) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: CarePetStyle.callout(),
          child: Text(
            snapshot.error.toString(),
            style: const TextStyle(fontSize: 13, color: CarePetColors.ink),
          ),
        );
      }
      final data = snapshot.data;
      if (data == null) return const SizedBox.shrink();
      if (serviceType == 'boarding') {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: CarePetStyle.callout(),
          child: Text(
            'Penitipan · ${data.remaining} dari ${data.capacity} kandang tersisa untuk tanggal yang dipilih.',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: CarePetColors.ink,
            ),
          ),
        );
      }
      if (data.groomingSlots.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: CarePetStyle.callout(),
          child: const Text(
            'Belum ada sesi grooming tersedia.',
            style: TextStyle(fontSize: 13, color: CarePetColors.ink),
          ),
        );
      }
      final free = data.groomingSlots.where((slot) => slot.available).length;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: CarePetStyle.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Grooming · $free sesi tersedia dari ${data.groomingSlots.length} sesi.',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: CarePetColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: data.groomingSlots
                  .map(
                    (slot) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: slot.available
                            ? CarePetColors.softCallout
                            : CarePetColors.disabledSlot,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${slot.time} · ${slot.available ? '${slot.remaining} slot' : 'Penuh'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: slot.available
                              ? CarePetColors.ink
                              : CarePetColors.denim,
                        ),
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
