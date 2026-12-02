import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../services/pet_service.dart';

class PetFormScreen extends StatefulWidget {
  const PetFormScreen({super.key, this.pet});
  final Pet? pet;

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.pet?.name);
  late final _species = TextEditingController(text: widget.pet?.species);
  late final _breed = TextEditingController(text: widget.pet?.breed);
  late final _age = TextEditingController(text: widget.pet?.age?.toString());
  late final _notes = TextEditingController(text: widget.pet?.specialNotes);
  final _pets = PetApiService();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _species.dispose();
    _breed.dispose();
    _age.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final fields = <String, dynamic>{
      'name': _name.text.trim(),
      'species': _species.text.trim(),
      'breed': _breed.text.trim().isEmpty ? null : _breed.text.trim(),
      'age': _age.text.trim().isEmpty ? null : int.parse(_age.text.trim()),
    };
    if (widget.pet == null) {
      fields['special_notes'] = _notes.text.trim().isEmpty
          ? null
          : _notes.text.trim();
    } else if (_notes.text.trim().isNotEmpty) {
      // API update backend saat ini tidak menerima special_notes kosong/null.
      fields['special_notes'] = _notes.text.trim();
    }
    try {
      final pet = await _pets.save(existing: widget.pet, fields: fields);
      if (mounted) Navigator.pop(context, pet);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Isi data hewan')),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(
              'Nama hewan *',
              _name,
              validator: (value) => _required(value, 'Nama hewan'),
            ),
            _field(
              'Jenis hewan *',
              _species,
              hint: 'Contoh: Kucing atau Anjing',
              validator: (value) => _required(value, 'Jenis hewan'),
            ),
            _field('Ras', _breed),
            _field(
              'Umur (tahun)',
              _age,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                final age = int.tryParse(value.trim());
                return age == null || age < 0
                    ? 'Umur harus berupa angka bulat minimal 0.'
                    : null;
              },
            ),
            _field('Alergi / catatan khusus', _notes, maxLines: 4),
            if (widget.pet != null)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Catatan khusus kosong tidak dikirim saat edit karena aturan validasi API saat ini.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: const Color(0xff2d2d2d),
              ),
              child: _saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    ),
  );

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label wajib diisi.' : null;

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: hint ?? label),
          validator: validator,
        ),
      ],
    ),
  );
}
