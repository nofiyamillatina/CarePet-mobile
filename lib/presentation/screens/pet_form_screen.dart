import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';
import '../../domain/models/pet.dart';
import '../state/pet_form_controller.dart';

class PetFormScreen extends StatefulWidget {
  const PetFormScreen({super.key, this.pet});
  final Pet? pet;

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _state = PetFormController();
  late final _name = TextEditingController(text: widget.pet?.name);
  late final _species = TextEditingController(text: widget.pet?.species);
  late final _breed = TextEditingController(text: widget.pet?.breed);
  late final _age = TextEditingController(text: widget.pet?.age?.toString());
  late final _notes = TextEditingController(text: widget.pet?.specialNotes);

  @override
  void dispose() {
    _state.dispose();
    _name.dispose();
    _species.dispose();
    _breed.dispose();
    _age.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _state.clearFieldErrors();
    final pet = await _state.save(
      existing: widget.pet,
      name: _name.text,
      species: _species.text,
      breed: _breed.text,
      age: _age.text,
      specialNotes: _notes.text,
    );
    if (!mounted) return;
    if (pet != null) {
      Navigator.pop(context, pet);
    } else if (_state.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_state.error!)));
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Isi data hewan')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [CarePetColors.prussian, CarePetColors.dusk],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.pets, size: 32, color: CarePetColors.alabaster),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Kenali teman berbulu Anda',
                        style: TextStyle(
                          color: CarePetColors.alabaster,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _field(
                'Nama hewan *',
                _name,
                validator: (value) => _required(value, 'Nama hewan'),
                field: 'name',
              ),
              _field(
                'Jenis hewan *',
                _species,
                hint: 'Contoh: Kucing atau Anjing',
                validator: (value) => _required(value, 'Jenis hewan'),
                field: 'species',
              ),
              _field('Ras', _breed, field: 'breed'),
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
                field: 'age',
              ),
              _field(
                'Alergi / catatan khusus',
                _notes,
                maxLines: 4,
                field: 'special_notes',
              ),
              if (widget.pet != null)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Catatan khusus kosong tidak dikirim saat edit karena aturan validasi API saat ini.',
                    style: TextStyle(fontSize: 12, color: CarePetColors.dusk),
                  ),
                ),
              FilledButton(
                onPressed: _state.isSaving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: CarePetColors.dusk,
                ),
                child: _state.isSaving
                    ? const CircularProgressIndicator(
                        color: CarePetColors.alabaster,
                      )
                    : const Text('Simpan'),
              ),
            ],
          ),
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
    String? field,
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
          onChanged: field == null
              ? null
              : (_) => _state.clearFieldError(field),
          forceErrorText: field == null ? null : _state.fieldErrors[field],
        ),
      ],
    ),
  );
}
