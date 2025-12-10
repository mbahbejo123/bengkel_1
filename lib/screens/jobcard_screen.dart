// lib/screens/jobcard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/jobcard_model.dart';
import '../models/customer_model.dart';
// Import layar detail yang baru dibuat
import 'jobcard_detail_screen.dart'; // PASTIkan nama file ini benar

class JobCardScreen extends StatefulWidget {
  const JobCardScreen({super.key});

  @override
  State<JobCardScreen> createState() => _JobCardScreenState();
}

class _JobCardScreenState extends State<JobCardScreen> {
  // Status default yang ditampilkan
  JobStatus _selectedStatus = JobStatus.inProgress;

  // Helper untuk mendapatkan warna berdasarkan status
  Color _getStatusColor(JobStatus status) {
    switch (status) {
      case JobStatus.waiting:
        return Colors.orange;
      case JobStatus.inProgress:
        return Colors.blue;
      case JobStatus.completed:
        return Colors.green;
      case JobStatus.paid:
        return Colors.teal;
    }
  }

  // Helper untuk mendapatkan teks status
  String _getStatusText(JobStatus status) {
    switch (status) {
      case JobStatus.waiting:
        return 'MENUNGGU';
      case JobStatus.inProgress:
        return 'DALAM PROSES';
      case JobStatus.completed:
        return 'SELESAI';
      case JobStatus.paid:
        return 'LUNAS';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Menggunakan Consumer atau Provider.of (disini menggunakan Provider.of karena ini stateful widget)
    final jobProvider = Provider.of<AppProvider>(context);
    
    // Filter job cards berdasarkan status yang dipilih
    final filteredJobs = jobProvider.jobCards
        .where((job) => job.status == _selectedStatus)
        .toList();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: JobStatusFilter(
          selectedStatus: _selectedStatus,
          onStatusSelected: (status) {
            setState(() {
              _selectedStatus = status;
            });
          },
        ),
      ),
      body: filteredJobs.isEmpty
          ? Center(
              child: Text(
                'Tidak ada pekerjaan dengan status ${_getStatusText(_selectedStatus)}.',
                style: const TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: filteredJobs.length,
              itemBuilder: (context, index) {
                final job = filteredJobs[index];
                return JobCardItem(job: job, statusColor: _getStatusColor(job.status));
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (ctx) => const AddJobCardScreen(),
          ));
        },
        label: const Text('Buat Job Baru'),
        icon: const Icon(Icons.note_add),
        backgroundColor: Colors.indigo,
      ),
    );
  }
}

// --- Widget untuk Filter Status ---
class JobStatusFilter extends StatelessWidget {
  final JobStatus selectedStatus;
  final Function(JobStatus) onStatusSelected;

  const JobStatusFilter({
    required this.selectedStatus,
    required this.onStatusSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: JobStatus.values.map((status) {
            final isSelected = status == selectedStatus;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: ChoiceChip(
                label: Text(
                  status.toString().split('.').last.toUpperCase(),
                ),
                selected: isSelected,
                selectedColor: Theme.of(context).primaryColor,
                onSelected: (selected) {
                  if (selected) {
                    onStatusSelected(status);
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// --- Widget Tampilan Job Card Item (Tampilan Elegan) ---
class JobCardItem extends StatelessWidget {
  final JobCard job;
  final Color statusColor;

  const JobCardItem({required this.job, required this.statusColor, super.key});

  @override
  Widget build(BuildContext context) {
    // Helper untuk menampilkan total harga yang lebih rapi
    String formatCurrency(double amount) {
      // Ini adalah placeholder sederhana. Sebaiknya gunakan package intl.
      return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      )}';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: statusColor.withOpacity(0.5), width: 1.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: CircleAvatar(
          backgroundColor: statusColor,
          child: Text(
            job.vehiclePlate.split(' ').first,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          job.customer.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Plat: ${job.vehiclePlate}'),
            Text('Mekanik: ${job.mechanicName}'),
            Text('Masuk: ${job.dateIn.day}/${job.dateIn.month} ${job.dateIn.hour}:${job.dateIn.minute}', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.monetization_on, size: 16, color: statusColor),
                const SizedBox(width: 4),
                // --- PERBAIKAN DI SINI: MEMASTIKAN WIDGET TERTUTUP DENGAN BENAR ---
                Text(
                  'Total Est.: ${formatCurrency(job.grandTotal)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: statusColor),
        onTap: () {
          // Navigasi ke Layar Detail JobCard
          Navigator.of(context).push(MaterialPageRoute(
            builder: (ctx) => JobCardDetailScreen(job: job),
          ));
        },
      ),
    );
  }
}

// (Lanjutan dari jobcard_screen.dart)

// --- SCREEN UNTUK MENAMBAH JOB CARD BARU ---

class AddJobCardScreen extends StatefulWidget {
  const AddJobCardScreen({super.key});

  @override
  State<AddJobCardScreen> createState() => _AddJobCardScreenState();
}

class _AddJobCardScreenState extends State<AddJobCardScreen> {
  final _formKey = GlobalKey<FormState>();
  
  Customer? _selectedCustomer;
  String? _selectedPlate;
  final _mechanicController = TextEditingController();

  @override
  void dispose() {
    _mechanicController.dispose();
    super.dispose();
  }

  void _saveJobCard() {
    if (_formKey.currentState!.validate() && _selectedCustomer != null && _selectedPlate != null) {
      _formKey.currentState!.save();

      final provider = Provider.of<AppProvider>(context, listen: false);
      
      provider.addJobCard(
        _selectedCustomer!.id, 
        _selectedPlate!, 
        _mechanicController.text
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job Card berhasil dibuat!')),
      );

      Navigator.of(context).pop();
    } else if (_selectedCustomer == null || _selectedPlate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap pilih Pelanggan dan Kendaraan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final availableCustomers = provider.customers;
    
    // Kendaraan yang tersedia untuk pelanggan yang dipilih
    List<String> availablePlates = _selectedCustomer?.vehicles
        .map((v) => v.plateNumber)
        .toList() ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Job Card Baru'),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // --- Field 1: Pilih Pelanggan ---
              const Text('1. Pilih Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              DropdownButtonFormField<Customer>(
                decoration: const InputDecoration(labelText: 'Nama Pelanggan'),
                value: _selectedCustomer,
                items: availableCustomers.map((Customer customer) {
                  return DropdownMenuItem<Customer>(
                    value: customer,
                    child: Text('${customer.name} (${customer.phone})'),
                  );
                }).toList(),
                onChanged: (Customer? newValue) {
                  setState(() {
                    _selectedCustomer = newValue;
                    // Reset plat ketika pelanggan berganti
                    _selectedPlate = null;
                  });
                },
                validator: (value) => value == null ? 'Wajib memilih pelanggan' : null,
              ),

              const SizedBox(height: 20),

              // --- Field 2: Pilih Kendaraan (Plat) ---
              const Text('2. Pilih Kendaraan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Nomor Plat Kendaraan'),
                value: _selectedPlate,
                items: availablePlates.map((String plate) {
                  return DropdownMenuItem<String>(
                    value: plate,
                    child: Text(plate),
                  );
                }).toList(),
                onChanged: _selectedCustomer == null ? null : (String? newValue) {
                  setState(() {
                    _selectedPlate = newValue;
                  });
                },
                hint: const Text('Pilih pelanggan terlebih dahulu'),
                validator: (value) => value == null ? 'Wajib memilih plat kendaraan' : null,
              ),

              const SizedBox(height: 20),
              
              // --- Field 3: Mekanik yang Bertugas ---
              const Text('3. Mekanik Bertugas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              TextFormField(
                controller: _mechanicController,
                decoration: const InputDecoration(labelText: 'Nama Mekanik'),
                validator: (value) => value!.isEmpty ? 'Nama mekanik wajib diisi' : null,
              ),

              const SizedBox(height: 40),

              ElevatedButton.icon(
                onPressed: _saveJobCard,
                icon: const Icon(Icons.check_circle),
                label: const Text('MULAI PEKERJAAN'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  minimumSize: const Size(double.infinity, 50),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}