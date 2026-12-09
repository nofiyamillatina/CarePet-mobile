import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';
import '../../domain/models/pet.dart';
import '../state/pet_form_controller.dart';
import '../widgets/carepet_header.dart';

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_state.error!)));
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => Scaffold(
      body: Column(
        children: [
          CarePetHeader(
            title: 'Isi data hewan',
            subtitle: 'Kenali teman berbulu Anda',
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: CarePetStyle.card(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _field(
                          'Nama hewan *',
                          _name,
                          validator: (value) =>
                              _required(value, 'Nama hewan'),
                          field: 'name',
                        ),
                        _field(
                          'Jenis hewan *',
                          _species,
                          hint: 'Contoh: Kucing atau Anjing',
                          validator: (value) =>
                              _required(value, 'Jenis hewan'),
                          field: 'species',
                        ),
                        _field(
                          'Ras',
                          _breed,
                          hint: 'Opsional (misal: Persia, Golden Retriever)',
                          field: 'breed',
                        ),
                        _field(
                          'Umur (tahun)',
                          _age,
                          hint: 'Opsional',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return null;
                            }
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
                          hint: 'Misal: kulit sensitif / alergi pewangi',
                          maxLines: 3,
                          field: 'special_notes',
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _state.isSaving ? null : _save,
                    child: _state.isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: CarePetColors.white,
                            ),
                          )
                        : const Text('Simpan'),
                  ),
                ],
              ),
            ),
          ),
        ],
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
    bool isLast = false,
  }) => Padding(
    padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: CarePetColors.ink,
          ),
        ),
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
