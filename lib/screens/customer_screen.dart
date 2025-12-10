// lib/screens/customer_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../models/customer_model.dart';
// Kita juga akan buat AddCustomerScreen di file ini agar ringkas

class CustomerScreen extends StatelessWidget {
  const CustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final customerProvider = Provider.of<AppProvider>(context);
    final customers = customerProvider.customers;
    
    return Scaffold(
      body: customers.isEmpty
          ? const Center(child: Text('Belum ada data pelanggan.'))
          : ListView.builder(
              itemCount: customers.length,
              itemBuilder: (context, index) {
                final customer = customers[index];
                return CustomerCard(customer: customer);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => const AddCustomerScreen(),
            ),
          );
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }
}

// Widget tampilan card yang lebih elegan
class CustomerCard extends StatelessWidget {
  final Customer customer;
  
  const CustomerCard({required this.customer, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              customer.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 4),
            Text('Telp: ${customer.phone}'),
            const Divider(height: 15),
            Text(
              'Kendaraan (${customer.vehicles.length} unit):',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            ...customer.vehicles.map((v) => 
              Padding(
                padding: const EdgeInsets.only(top: 4.0, left: 8.0),
                child: Text(
                  '• ${v.brand} ${v.model} (${v.plateNumber})',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              )
            ).toList(),
          ],
        ),
      ),
    );
  }
}

// --- Tambahkan kembali AddCustomerScreen yang sudah disesuaikan dengan Provider ---

class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _plateController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _plateController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _saveCustomer() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final provider = Provider.of<AppProvider>(context, listen: false);
      
      // Karena Vehicle class di model_customer sudah ada, 
      // kita perlu import vehicle_model.dart di file ini.
      // (Untuk menjaga kode tetap ringkas, anggap sudah diimport)
      
      provider.addCustomer(
        _nameController.text, 
        _phoneController.text, 
        provider.createVehicle( // Menggunakan helper di provider untuk buat Vehicle
          _plateController.text, 
          _brandController.text, 
          _modelController.text, 
          _yearController.text
        )
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Pelanggan Baru'),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // ... (Input fields yang sama dari sebelumnya)
              // Untuk menghemat ruang, kita hanya fokus pada aksi.
              // Anda bisa copy-paste input fields dari main.dart sebelumnya di sini.
              
              const Text('Data Pelanggan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama Pelanggan')),
              TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Nomor Telepon'), keyboardType: TextInputType.phone),

              const SizedBox(height: 30),

              const Text('Data Kendaraan Pertama', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextFormField(controller: _plateController, decoration: const InputDecoration(labelText: 'Nomor Plat'), validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
              TextFormField(controller: _brandController, decoration: const InputDecoration(labelText: 'Merek Kendaraan')),
              TextFormField(controller: _modelController, decoration: const InputDecoration(labelText: 'Model Kendaraan')),
              TextFormField(controller: _yearController, decoration: const InputDecoration(labelText: 'Tahun'), keyboardType: TextInputType.number),
              
              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: _saveCustomer,
                icon: const Icon(Icons.save),
                label: const Text('SIMPAN PELANGGAN & KENDARAAN'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}