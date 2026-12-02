import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../services/catalog_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onBook});
  final ValueChanged<String> onBook;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _catalog = CatalogService();
  late Future<List<PetService>> _services = _catalog.getServices();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  DateTime _endDate = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 1)),
  );
  String _selection = 'grooming';
  void _refresh() =>
      setState(() => _services = _catalog.getServices(refresh: true));
  PetService? _ofType(List<PetService> list, String type) {
    for (final service in list) {
      if (service.type == type) return service;
    }
    return null;
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (value != null) {
      setState(() {
        _date = value;
        _endDate = value.add(const Duration(days: 1));
      });
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async {
      _refresh();
      await _services;
    },
    child: FutureBuilder<List<PetService>>(
      future: _services,
      builder: (context, snapshot) {
        final services = snapshot.data ?? const <PetService>[];
        final grooming = _ofType(services, 'grooming');
        final boarding = _ofType(services, 'boarding');
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              color: const Color(0xfff4f3f1),
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo!',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('Selamat Datang di CarePet'),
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
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _refresh,
                    tooltip: 'Muat ulang',
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (snapshot.hasError)
              _errorCard(
                snapshot.error is ApiException
                    ? (snapshot.error as ApiException).message
                    : 'Katalog layanan gagal dimuat. Tarik layar ke bawah untuk mencoba lagi.',
              )
            else if (services.isEmpty)
              _errorCard('Layanan belum tersedia saat ini.')
            else ...[
              _serviceCard(
                title: 'Grooming',
                description: 'Mandi, pengeringan, dan perawatan bulu.',
                extra: 'Maksimal ${grooming?.capacity ?? 0} hewan per sesi.',
                onTap: () => _choose('grooming'),
              ),
              _serviceCard(
                title: 'Penitipan',
                description: 'Tempat menginap untuk hewan kesayangan.',
                extra:
                    'Kapasitas maksimal ${boarding?.capacity ?? 0} kandang per malam.',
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
                      label: Text('${_date.day}/${_date.month}/${_date.year}'),
                    ),
                  ],
                ),
              ),
              if (_selection == 'grooming' || _selection == 'combo')
                if (grooming != null)
                  _availabilityTile(service: grooming, endDate: null),
              if (_selection == 'boarding' || _selection == 'combo')
                if (boarding != null)
                  _availabilityTile(service: boarding, endDate: _endDate),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: FilledButton(
                  onPressed: () => widget.onBook(_selection),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: const Color(0xff2d2d2d),
                  ),
                  child: const Text('Cek Jadwal & Booking'),
                ),
              ),
            ],
          ],
        );
      },
    ),
  );

  void _choose(String value) {
    setState(() => _selection = value);
    widget.onBook(value);
  }

  Widget _serviceCard({
    required String title,
    required String description,
    required String extra,
    required VoidCallback onTap,
  }) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 7),
            Text(description, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 4),
            Text(
              extra,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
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
    required PetService service,
    required DateTime? endDate,
  }) => FutureBuilder<Availability>(
    future: _catalog.checkAvailability(
      service: service,
      date: _date,
      endDate: endDate,
    ),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting &&
          !snapshot.hasData) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: LinearProgressIndicator(),
        );
      }
      if (snapshot.hasError) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Kuota tidak dapat dimuat.',
          ),
        );
      }
      final data = snapshot.data;
      if (data == null) return const SizedBox.shrink();
      if (data.isBoarding) {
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
