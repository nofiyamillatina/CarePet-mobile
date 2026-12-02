import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/api_client.dart';
import '../services/catalog_service.dart';
import '../services/pet_service.dart';
import 'pet_form_screen.dart';

class NightAvailability {
  const NightAvailability(this.date, this.availability);
  final DateTime date;
  final Availability availability;
}

class BookingReceipt {
  const BookingReceipt({
    required this.pet,
    required this.mode,
    required this.bookings,
    required this.groomingDate,
    required this.groomingTime,
    required this.boardingStart,
    required this.boardingEnd,
    required this.condition,
  });
  final Pet pet;
  final String mode;
  final List<Map<String, dynamic>> bookings;
  final DateTime groomingDate;
  final String? groomingTime;
  final DateTime boardingStart;
  final DateTime boardingEnd;
  final String condition;
}

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.selection});
  final String selection;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _petsApi = PetApiService();
  final _catalogApi = CatalogService();
  final _api = ApiClient();
  final _condition = TextEditingController();
  late String _mode = widget.selection;
  List<Pet> _pets = [];
  List<PetService> _services = [];
  Pet? _selectedPet;
  PetService? _groomingService;
  PetService? _boardingService;
  bool _loading = true;
  bool _submitting = false;
  String? _loadError;
  String? _selectedTime;
  DateTime _groomingDate = DateUtils.dateOnly(DateTime.now());
  DateTime _boardingStart = DateUtils.dateOnly(DateTime.now());
  DateTime _boardingEnd = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 1)),
  );
  Future<Availability>? _groomingAvailability;
  Future<List<NightAvailability>>? _boardingAvailability;
  BookingReceipt? _receipt;

  bool get _needsGrooming => _mode == 'grooming' || _mode == 'combo';
  bool get _needsBoarding => _mode == 'boarding' || _mode == 'combo';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant BookingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selection != widget.selection) {
      _mode = widget.selection;
      _receipt = null;
      _updateAvailabilityFutures();
    }
  }

  @override
  void dispose() {
    _condition.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _petsApi.list(),
        _catalogApi.getServices(),
      ]);
      if (!mounted) return;
      setState(() {
        _pets = results[0] as List<Pet>;
        _services = results[1] as List<PetService>;
        _selectedPet = _pets.isEmpty ? null : _pets.first;
        _groomingService = _findService('grooming');
        _boardingService = _findService('boarding');
        _loading = false;
        if (_pets.isEmpty) _loadError = null;
        _updateAvailabilityFutures();
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError =
              'Data booking gagal dimuat. Periksa koneksi lalu coba lagi.';
        });
      }
    }
  }

  PetService? _findService(String type) {
    for (final service in _services) {
      if (service.type == type) return service;
    }
    return null;
  }

  void _updateAvailabilityFutures({bool refresh = false}) {
    if (_groomingService != null && _needsGrooming) {
      _groomingAvailability = _catalogApi.checkAvailability(
        service: _groomingService!,
        date: _groomingDate,
        refresh: refresh,
      );
    } else {
      _groomingAvailability = null;
    }
    if (_boardingService != null && _needsBoarding) {
      _boardingAvailability = _loadBoardingNights(
        _boardingService!,
        _boardingStart,
        _boardingEnd,
        refresh: refresh,
      );
    } else {
      _boardingAvailability = null;
    }
  }

  Future<List<NightAvailability>> _loadBoardingNights(
    PetService service,
    DateTime start,
    DateTime end, {
    bool refresh = false,
  }) async {
    final nights = <DateTime>[];
    var day = DateUtils.dateOnly(start);
    final checkout = DateUtils.dateOnly(end);
    if (!checkout.isAfter(day)) {
      nights.add(day);
    } else {
      while (day.isBefore(checkout)) {
        nights.add(day);
        day = day.add(const Duration(days: 1));
      }
    }
    final results = await Future.wait(
      nights.map(
        (date) => _catalogApi
            .checkAvailability(service: service, date: date, refresh: refresh)
            .then((availability) => NightAvailability(date, availability)),
      ),
    );
    return results;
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
            ..._pets.map(
              (pet) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.pets)),
                title: Text(pet.name),
                subtitle: Text(pet.subtitle),
                onTap: () => Navigator.pop(sheetContext, pet),
                trailing: IconButton(
                  tooltip: 'Edit hewan',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final updated = await Navigator.push<Pet>(
                      sheetContext,
                      MaterialPageRoute(
                        builder: (_) => PetFormScreen(pet: pet),
                      ),
                    );
                    if (updated != null && sheetContext.mounted) {
                      Navigator.pop(sheetContext, updated);
                    }
                  },
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Tambah data hewan'),
              onTap: () async {
                final created = await Navigator.push<Pet>(
                  sheetContext,
                  MaterialPageRoute(builder: (_) => const PetFormScreen()),
                );
                if (created != null && sheetContext.mounted) {
                  Navigator.pop(sheetContext, created);
                }
              },
            ),
          ],
        ),
      ),
    );
    if (pet != null && mounted) {
      setState(() {
        final index = _pets.indexWhere((item) => item.id == pet.id);
        if (index < 0) {
          _pets = [..._pets, pet];
        } else {
          _pets[index] = pet;
        }
        _selectedPet = pet;
        if (_condition.text.trim().isEmpty) {
          _condition.text = pet.specialNotes;
        }
      });
    }
  }

  Future<void> _addFirstPet() async {
    final pet = await Navigator.push<Pet>(
      context,
      MaterialPageRoute(builder: (_) => const PetFormScreen()),
    );
    if (pet != null && mounted) {
      setState(() {
        _pets = [..._pets, pet];
        _selectedPet = pet;
        _condition.text = pet.specialNotes;
      });
    }
  }

  Future<void> _pickDate({required bool grooming}) async {
    final initial = grooming ? _groomingDate : _boardingStart;
    final value = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (value != null && mounted) {
      setState(() {
        if (grooming) {
          _groomingDate = value;
          _selectedTime = null;
        } else {
          _boardingStart = value;
          if (_boardingEnd.isBefore(value)) _boardingEnd = value;
        }
        _updateAvailabilityFutures();
      });
    }
  }

  Future<void> _pickCheckout() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _boardingEnd.isBefore(_boardingStart)
          ? _boardingStart
          : _boardingEnd,
      firstDate: _boardingStart,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (value != null && mounted) {
      setState(() {
        _boardingEnd = value;
        _updateAvailabilityFutures();
      });
    }
  }

  Future<void> _submit() async {
    final pet = _selectedPet;
    if (pet == null) {
      _message('Pilih atau simpan data hewan terlebih dahulu.');
      return;
    }
    if (_needsGrooming && _groomingService == null) {
      _message('Layanan grooming belum tersedia di server.');
      return;
    }
    if (_needsBoarding && _boardingService == null) {
      _message('Layanan penitipan belum tersedia di server.');
      return;
    }
    if (_needsGrooming && _selectedTime == null) {
      _message('Pilih jadwal grooming yang masih tersedia.');
      return;
    }
    if (_needsBoarding && _boardingEnd.isBefore(_boardingStart)) {
      _message('Tanggal keluar tidak boleh lebih awal dari tanggal masuk.');
      return;
    }

    setState(() => _submitting = true);
    try {
      if (_needsGrooming) {
        final fresh = await _catalogApi.checkAvailability(
          service: _groomingService!,
          date: _groomingDate,
          refresh: true,
        );
        final slot = fresh.groomingSlots.where(
          (item) => item.time == _selectedTime,
        );
        if (slot.isEmpty || !slot.first.available) {
          setState(() {
            _selectedTime = null;
            _groomingAvailability = Future.value(fresh);
          });
          _message('Sesi grooming baru saja penuh. Silakan pilih waktu lain.');
          return;
        }
      }

      if (_needsBoarding) {
        final freshNights = await _loadBoardingNights(
          _boardingService!,
          _boardingStart,
          _boardingEnd,
          refresh: true,
        );
        setState(() => _boardingAvailability = Future.value(freshNights));
        if (freshNights.any((night) => night.availability.remaining <= 0)) {
          _message('Kandang penuh pada salah satu malam yang dipilih.');
          return;
        }
      }

      final condition = _condition.text.trim();
      final items = <Map<String, dynamic>>[];
      if (_needsGrooming) {
        items.add({
          'service_id': _groomingService!.id,
          'start_date': DateFormat('yyyy-MM-dd').format(_groomingDate),
          'time_slot': _selectedTime,
          'animal_condition_reason': condition.isEmpty ? null : condition,
        });
      }
      if (_needsBoarding) {
        items.add({
          'service_id': _boardingService!.id,
          'start_date': DateFormat('yyyy-MM-dd').format(_boardingStart),
          'end_date': DateFormat('yyyy-MM-dd').format(_boardingEnd),
          'animal_condition_reason': condition.isEmpty ? null : condition,
        });
      }

      final result = await _api.post('/queues', {
        'pet_id': pet.id,
        'items': items,
      }, authenticated: true);
      final rawBookings = result['data'];
      if (rawBookings is! List || rawBookings.isEmpty) {
        throw const ApiException(
          'Booking terkirim, tetapi detail respons server tidak lengkap.',
        );
      }
      final bookings = rawBookings
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
      if (bookings.isEmpty) {
        throw const ApiException('Respons booking dari server tidak dikenali.');
      }
      CatalogService.invalidateAvailability();
      if (mounted) {
        setState(() {
          _receipt = BookingReceipt(
            pet: pet,
            mode: _mode,
            bookings: bookings,
            groomingDate: _groomingDate,
            groomingTime: _selectedTime,
            boardingStart: _boardingStart,
            boardingEnd: _boardingEnd,
            condition: condition,
          );
        });
      }
    } on ApiException catch (error) {
      if (mounted) _message(error.message);
    } catch (_) {
      if (mounted) {
        _message('Booking gagal dikirim. Periksa koneksi lalu coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _message(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  void _backToForm() {
    setState(() {
      _receipt = null;
      _selectedTime = null;
      _updateAvailabilityFutures(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_receipt case final receipt?) {
      return _BookingDetail(receipt: receipt, onBack: _backToForm);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan booking')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? _loadFailure()
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  const Text(
                    'CarePet  ·  Grooming & Penitipan',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 18),
                  _sectionTitle('1. Hewan & layanan'),
                  const SizedBox(height: 10),
                  _petPicker(),
                  const SizedBox(height: 12),
                  _modePicker(),
                  if (_needsGrooming) ...[
                    const SizedBox(height: 24),
                    _sectionTitle('2. Jadwal grooming'),
                    const SizedBox(height: 8),
                    _dateButton(
                      label: 'Tanggal grooming',
                      value: _groomingDate,
                      onTap: () => _pickDate(grooming: true),
                    ),
                    const SizedBox(height: 10),
                    _groomingSlots(),
                  ],
                  if (_needsBoarding) ...[
                    const SizedBox(height: 24),
                    _sectionTitle(
                      _needsGrooming
                          ? '3. Jadwal penitipan'
                          : '2. Jadwal penitipan',
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _dateButton(
                            label: 'Masuk',
                            value: _boardingStart,
                            onTap: () => _pickDate(grooming: false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _dateButton(
                            label: 'Keluar',
                            value: _boardingEnd,
                            onTap: _pickCheckout,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _boardingNights(),
                  ],
                  const SizedBox(height: 24),
                  _sectionTitle(
                    '${_needsGrooming && _needsBoarding
                        ? '4'
                        : _needsGrooming || _needsBoarding
                        ? '3'
                        : '2'}. Kondisi / penyakit hewan',
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _condition,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText:
                          'Contoh: Kulit sensitif, alergi terhadap pewangi.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _Notice(
                    text: 'Kuota diperiksa kembali saat pengajuan. Jika salah satu jadwal penuh, pilih jadwal lain.',
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 10, bottom: 16),
                    child: Text(
                      'Pembayaran dilakukan langsung di pet shop.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: const Color(0xff2d2d2d),
                    ),
                    child: _submitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Ajukan booking'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _loadFailure() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_loadError!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _reload, child: const Text('Coba lagi')),
        ],
      ),
    ),
  );

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    await _load();
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
  );

  Widget _petPicker() {
    if (_pets.isEmpty) {
      return OutlinedButton.icon(
        onPressed: _addFirstPet,
        icon: const Icon(Icons.add),
        label: const Text('Tambah data hewan'),
      );
    }
    final pet = _selectedPet ?? _pets.first;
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
    selected: {_mode},
    showSelectedIcon: false,
    onSelectionChanged: (selection) => setState(() {
      _mode = selection.first;
      _selectedTime = null;
      _updateAvailabilityFutures();
    }),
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

  Widget _groomingSlots() {
    final service = _groomingService;
    if (service == null) return const Text('Layanan grooming belum tersedia.');
    return FutureBuilder<Availability>(
      future: _groomingAvailability,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return Text(_apiError(snapshot.error));
        }
        final slots = snapshot.data?.groomingSlots ?? const <GroomingSlot>[];
        if (slots.isEmpty) {
          return const Text('Tidak ada sesi pada tanggal ini.');
        }
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: slots.map((slot) {
            final selected = _selectedTime == slot.time;
            return ChoiceChip(
              label: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(slot.time.replaceAll(':', '.')),
                  Text(
                    slot.available ? '${slot.remaining} slot' : 'Penuh',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
              selected: selected,
              onSelected: slot.available
                  ? (_) => setState(() => _selectedTime = slot.time)
                  : null,
            );
          }).toList(),
        );
      },
    );
  }

  Widget _boardingNights() => FutureBuilder<List<NightAvailability>>(
    future: _boardingAvailability,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const LinearProgressIndicator();
      }
      if (snapshot.hasError) return Text(_apiError(snapshot.error));
      final nights = snapshot.data ?? const <NightAvailability>[];
      if (nights.isEmpty) return const Text('Pilih tanggal penitipan.');
      final nightCount = _boardingEnd.difference(_boardingStart).inDays;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xfff1f1f1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...nights.map((night) {
              final data = night.availability;
              return Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '${DateFormat('dd MMM', 'id_ID').format(night.date)}: ${data.remaining} kandang tersisa${data.remaining == 0 ? ' · Penuh' : ''}',
                  style: TextStyle(
                    color: data.remaining == 0 ? Colors.red.shade700 : null,
                    fontWeight: data.remaining == 0 ? FontWeight.w600 : null,
                  ),
                ),
              );
            }),
            const SizedBox(height: 4),
            Text(
              '$nightCount malam · ketersediaan dicek untuk setiap malam.',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      );
    },
  );

  String _apiError(Object? error) => error is ApiException
      ? error.message
      : 'Kuota gagal dimuat. Periksa koneksi lalu coba lagi.';
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xfff1f1f1),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(text, style: const TextStyle(fontSize: 12)),
  );
}

class _BookingDetail extends StatefulWidget {
  const _BookingDetail({required this.receipt, required this.onBack});
  final BookingReceipt receipt;
  final VoidCallback onBack;

  @override
  State<_BookingDetail> createState() => _BookingDetailState();
}

class _BookingDetailState extends State<_BookingDetail> {
  Future<void> _refresh() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Status belum dapat diperbarui karena API detail booking belum tersedia.',
        ),
      ),
    );
  }

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan booking?'),
        content: const Text(
          'Backend belum menyediakan endpoint pembatalan oleh pemilik. Booking tidak akan diubah dan kuota tetap ditahan.',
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
    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembatalan belum dilakukan. Hubungi pet shop untuk bantuan.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _BookingDetailView(
    receipt: widget.receipt,
    onBack: widget.onBack,
    onRefresh: _refresh,
    onCancel: _cancel,
  );
}

class _BookingDetailView extends StatelessWidget {
  const _BookingDetailView({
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
        .map((booking) => booking['id'])
        .where((id) => id != null)
        .join(', ');
    final status =
        receipt.bookings.first['status']?.toString() ?? 'In Progress';
    final modeLabel = switch (receipt.mode) {
      'combo' => 'Grooming + penitipan',
      'boarding' => 'Penitipan',
      _ => 'Grooming',
    };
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
    final serverCondition = receipt.bookings.first['animal_condition_reason'];
    final condition = serverCondition?.toString() ?? receipt.condition;
    final rejectionReason = receipt.bookings.first['rejection_reason']
        ?.toString();
    final checkInMatch = RegExp(r'\[Check-in\]\s*(.*)').firstMatch(condition);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Booking')),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Chip(label: Text(status)),
            const SizedBox(height: 12),
            Text(
              statusTitle,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(statusDescription),
            if (status == 'rejected' && rejectionReason?.isNotEmpty == true)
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
                      style: TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                    Text(
                      bookingIds.isEmpty ? 'Belum tersedia' : '#$bookingIds',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('${receipt.pet.name} · ${receipt.pet.subtitle}'),
                    Text(modeLabel),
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
                  ? (checkInMatch?.group(1)?.isNotEmpty == true
                        ? checkInMatch!.group(1)!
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
