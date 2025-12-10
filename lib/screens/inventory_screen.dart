// lib/screens/inventory_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/part_model.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventoryProvider = Provider.of<AppProvider>(context);
    final inventory = inventoryProvider.inventory;

    return Scaffold(
      body: inventory.isEmpty
          ? const Center(child: Text('Inventaris kosong. Tambahkan suku cadang baru.'))
          : ListView.builder(
              itemCount: inventory.length,
              itemBuilder: (context, index) {
                final part = inventory[index];
                return PartItemCard(part: part);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (ctx) => const AddPartScreen(),
          ));
        },
        label: const Text('Tambah Stok'),
        icon: const Icon(Icons.add_shopping_cart),
        backgroundColor: Colors.pink,
      ),
    );
  }
}

class PartItemCard extends StatelessWidget {
  final Part part;
  const PartItemCard({required this.part, super.key});
  
  // Helper untuk menentukan warna stok
  Color get _stockColor {
    if (part.stock < 10) return Colors.red;
    if (part.stock < 30) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    // Helper untuk menampilkan total harga yang lebih rapi
    String formatCurrency(double amount) {
      // (Menggunakan helper sederhana seperti sebelumnya)
      return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      )}';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _stockColor,
          child: Text(
            part.stock.toString(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(part.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kode SKU: ${part.sku}'),
            Text('Harga Jual: ${formatCurrency(part.price)}'),
          ],
        ),
        trailing: const Icon(Icons.edit),
        onTap: () {
          // TODO: Navigasi ke Edit Part Screen
        },
      ),
    );
  }
}

// --- SCREEN UNTUK MENAMBAH SUKU CADANG BARU ---

class AddPartScreen extends StatefulWidget {
  const AddPartScreen({super.key});

  @override
  State<AddPartScreen> createState() => _AddPartScreenState();
}

class _AddPartScreenState extends State<AddPartScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _stockController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _savePart() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AppProvider>(context, listen: false);

      provider.addPartToInventory(
        _nameController.text,
        _skuController.text,
        int.parse(_stockController.text),
        double.parse(_priceController.text),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Suku Cadang berhasil ditambahkan!')),
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Suku Cadang'),
        backgroundColor: Colors.pink,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Detail Barang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Suku Cadang (ex: Oli Mesin)'),
                validator: (value) => value!.isEmpty ? 'Nama wajib diisi' : null,
              ),
              TextFormField(
                controller: _skuController,
                decoration: const InputDecoration(labelText: 'Kode SKU/Barcode'),
                validator: (value) => value!.isEmpty ? 'Kode SKU wajib diisi' : null,
              ),
              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(labelText: 'Stok Awal'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty || int.tryParse(value) == null ? 'Masukkan angka stok yang valid' : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Harga Jual (Rp)'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty || double.tryParse(value) == null ? 'Masukkan harga jual yang valid' : null,
              ),
              
              const SizedBox(height: 40),

              ElevatedButton.icon(
                onPressed: _savePart,
                icon: const Icon(Icons.inventory_2),
                label: const Text('SIMPAN INVENTARIS'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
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