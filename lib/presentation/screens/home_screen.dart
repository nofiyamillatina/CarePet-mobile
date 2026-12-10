import 'package:flutter/material.dart';
import '../../core/carepet_design.dart';
import '../state/home_controller.dart';
import '../widgets/carepet_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onBook, this.controller});

  final ValueChanged<String> onBook;
  final HomeController? controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _state;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _state = widget.controller ?? HomeController();
    if (_ownsController) _state.load();
  }

  @override
  void dispose() {
    if (_ownsController) _state.dispose();
    super.dispose();
  }

  void _choose(String mode) => _state.selectService(mode);

  void _continueToBooking() {
    final selected = _state.selectedService;
    if (selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih layanan terlebih dahulu.')),
      );
      return;
    }
    widget.onBook(selected);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => Column(
      children: [
        const CarePetHeader(
          eyebrow: 'Halo!',
          title: 'Selamat datang di CarePet',
          subtitle: 'Semua kebutuhan si manis, lebih terencana.',
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _state.load(refresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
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
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: _continueToBooking,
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

}
