import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; 

import '../providers/app_provider.dart';
import '../models/jobcard_model.dart';
import '../models/part_model.dart';
import '../models/service_model.dart';

// TAMBAHKAN IMPORT INI UNTUK MEMANGGIL MODAL:
import '../widgets/add_to_job_modal.dart';

class JobCardDetailScreen extends StatelessWidget {
  final JobCard job;
  const JobCardDetailScreen({required this.job, super.key});

  @override
  Widget build(BuildContext context) {
    // Memformat mata uang (pastikan package intl sudah diinstal)
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    // Menggunakan Consumer agar hanya rebuild saat data job ini berubah
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        // Ambil job terbaru dari provider (untuk update real-time)
        final currentJob = provider.jobCards.firstWhere((j) => j.id == job.id);
        
        return Scaffold(
          appBar: AppBar(
            title: Text('Job #${currentJob.id.substring(0, 8)}'),
            backgroundColor: Colors.indigo,
            actions: [
              // Dropdown untuk mengubah status
              StatusChanger(job: currentJob, provider: provider),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // --- KARTU RINGKASAN PEKERJAAN ---
                SummaryCard(currentJob: currentJob, formatCurrency: formatCurrency),
                const SizedBox(height: 20),

                // --- BAGIAN SUKU CADANG (PARTS) ---
                SectionHeader(title: 'Suku Cadang Diterapkan (${currentJob.partsUsed.length})', 
                              onAdd: () => _showAddPartModal(context, provider, currentJob)),
                ItemList(
                  items: currentJob.partsUsed.map((up) => 
                      '${up.part.name} x${up.quantity} (${formatCurrency.format(up.subtotal)})'
                  ).toList(),
                  isEmptyMessage: 'Belum ada suku cadang yang digunakan.',
                ),
                const SizedBox(height: 20),

                // --- BAGIAN JASA (SERVICES) ---
                SectionHeader(title: 'Jasa Diberikan (${currentJob.servicesUsed.length})', 
                              onAdd: () => _showAddServiceModal(context, provider, currentJob)),
                ItemList(
                  items: currentJob.servicesUsed.map((s) => 
                      '${s.name} (${formatCurrency.format(s.price)})'
                  ).toList(),
                  isEmptyMessage: 'Belum ada jasa yang dicatat.',
                ),
                const SizedBox(height: 20),
                
                // --- TOTAL AKHIR ---
                TotalSection(currentJob: currentJob, formatCurrency: formatCurrency),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Fungsi Modal untuk Tambah Suku Cadang ---
  void _showAddPartModal(BuildContext context, AppProvider provider, JobCard currentJob) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddPartToJobModal(provider: provider, jobId: currentJob.id),
    );
  }
  
  // --- Fungsi Modal untuk Tambah Jasa ---
  void _showAddServiceModal(BuildContext context, AppProvider provider, JobCard currentJob) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddServiceToJobModal(provider: provider, jobId: currentJob.id),
    );
  }
}

// --- WIDGET HELPER ---

// 1. WIDGET UNTUK MENGGANTI STATUS
class StatusChanger extends StatelessWidget {
  final JobCard job;
  final AppProvider provider;

  const StatusChanger({required this.job, required this.provider, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<JobStatus>(
          value: job.status,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
          style: const TextStyle(color: Colors.black, fontSize: 16),
          dropdownColor: Colors.white,
          onChanged: (JobStatus? newValue) {
            if (newValue != null) {
              provider.updateJobStatus(job.id, newValue);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Status diubah menjadi: ${newValue.toString().split('.').last}')),
              );
            }
          },
          items: JobStatus.values.map<DropdownMenuItem<JobStatus>>((JobStatus status) {
            return DropdownMenuItem<JobStatus>(
              value: status,
              child: Text(status.toString().split('.').last.toUpperCase()),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// 2. KARTU RINGKASAN
class SummaryCard extends StatelessWidget {
  final JobCard currentJob;
  final NumberFormat formatCurrency;

  const SummaryCard({required this.currentJob, required this.formatCurrency, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Plat: ${currentJob.vehiclePlate}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo)),
            Text('Pelanggan: ${currentJob.customer.name}'),
            Text('Mekanik: ${currentJob.mechanicName}'),
            Text('Masuk: ${DateFormat('dd MMM, HH:mm').format(currentJob.dateIn)}'),
            if (currentJob.dateOut != null)
              Text('Keluar: ${DateFormat('dd MMM, HH:mm').format(currentJob.dateOut!)}'),
          ],
        ),
      ),
    );
  }
}

// 3. WIDGET TOTAL
class TotalSection extends StatelessWidget {
  final JobCard currentJob;
  final NumberFormat formatCurrency;

  const TotalSection({required this.currentJob, required this.formatCurrency, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      color: Colors.green.shade100,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DetailRow(label: 'Total Jasa:', amount: currentJob.serviceTotal, formatCurrency: formatCurrency),
            DetailRow(label: 'Total Suku Cadang:', amount: currentJob.partsTotal, formatCurrency: formatCurrency),
            const Divider(thickness: 2),
            DetailRow(label: 'TOTAL AKHIR:', amount: currentJob.grandTotal, formatCurrency: formatCurrency, isBold: true, color: Colors.green.shade900),
          ],
        ),
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  final String label;
  final double amount;
  final NumberFormat formatCurrency;
  final bool isBold;
  final Color? color;

  const DetailRow({
    required this.label,
    required this.amount,
    required this.formatCurrency,
    this.isBold = false,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: color,
            ),
          ),
          Text(
            formatCurrency.format(amount),
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onAdd;

  const SectionHeader({required this.title, required this.onAdd, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        IconButton(
          icon: const Icon(Icons.add_circle, color: Colors.teal),
          onPressed: onAdd,
        ),
      ],
    );
  }
}

class ItemList extends StatelessWidget {
  final List<String> items;
  final String isEmptyMessage;

  const ItemList({required this.items, required this.isEmptyMessage, super.key});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(isEmptyMessage, style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        child: Text('• $item'),
      )).toList(),
    );
  }
}