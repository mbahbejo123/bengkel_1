// lib/widgets/add_to_job_modal.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/part_model.dart';
import '../models/service_model.dart';
import '../providers/app_provider.dart';

// --- MODAL TAMBAH SUKU CADANG ---

class AddPartToJobModal extends StatefulWidget {
  final AppProvider provider;
  final String jobId;

  const AddPartToJobModal({required this.provider, required this.jobId, super.key});

  @override
  State<AddPartToJobModal> createState() => _AddPartToJobModalState();
}

class _AddPartToJobModalState extends State<AddPartToJobModal> {
  Part? _selectedPart;
  final _quantityController = TextEditingController(text: '1');
  final _formKey = GlobalKey<FormState>();

  void _savePart() {
    if (_formKey.currentState!.validate() && _selectedPart != null) {
      final quantity = int.parse(_quantityController.text);
      
      if (_selectedPart!.stock < quantity) {
        // Tampilkan error jika stok tidak cukup
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stok ${_selectedPart!.name} tidak cukup (Sisa: ${_selectedPart!.stock})')),
        );
        return;
      }
      
      widget.provider.addPartToJobCard(widget.jobId, _selectedPart!, quantity);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_selectedPart!.name} x$quantity ditambahkan! Stok berkurang.')),
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableParts = widget.provider.inventory.where((p) => p.stock > 0).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16, right: 16, top: 16
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tambah Suku Cadang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),

            DropdownButtonFormField<Part>(
              decoration: const InputDecoration(labelText: 'Pilih Suku Cadang'),
              value: _selectedPart,
              items: availableParts.map((Part part) {
                return DropdownMenuItem<Part>(
                  value: part,
                  child: Text('${part.name} (Stok: ${part.stock})'),
                );
              }).toList(),
              onChanged: (Part? newValue) {
                setState(() {
                  _selectedPart = newValue;
                });
              },
              validator: (value) => value == null ? 'Wajib memilih suku cadang' : null,
            ),

            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Kuantitas'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value!.isEmpty || int.tryParse(value) == null || int.parse(value) <= 0) {
                  return 'Masukkan kuantitas yang valid';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _savePart,
              child: const Text('Simpan Suku Cadang'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// --- MODAL TAMBAH JASA ---

class AddServiceToJobModal extends StatefulWidget {
  final AppProvider provider;
  final String jobId;

  const AddServiceToJobModal({required this.provider, required this.jobId, super.key});

  @override
  State<AddServiceToJobModal> createState() => _AddServiceToJobModalState();
}

class _AddServiceToJobModalState extends State<AddServiceToJobModal> {
  Service? _selectedService;
  final _formKey = GlobalKey<FormState>();

  void _saveService() {
    if (_formKey.currentState!.validate() && _selectedService != null) {
      widget.provider.addServiceToJobCard(widget.jobId, _selectedService!);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_selectedService!.name} ditambahkan!')),
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableServices = widget.provider.availableServices;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tambah Jasa', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),

            DropdownButtonFormField<Service>(
              decoration: const InputDecoration(labelText: 'Pilih Jasa'),
              value: _selectedService,
              items: availableServices.map((Service service) {
                return DropdownMenuItem<Service>(
                  value: service,
                  child: Text('${service.name} (Rp ${service.price.toStringAsFixed(0)})'),
                );
              }).toList(),
              onChanged: (Service? newValue) {
                setState(() {
                  _selectedService = newValue;
                });
              },
              validator: (value) => value == null ? 'Wajib memilih jasa' : null,
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveService,
              child: const Text('Simpan Jasa'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}