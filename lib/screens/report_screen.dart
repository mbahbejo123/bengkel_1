// lib/screens/report_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/jobcard_model.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Gunakan Consumer untuk mendapatkan data terbaru
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final completedJobs = provider.jobCards.where((j) => j.status == JobStatus.paid).toList();
        
        // Perhitungan Total
        double totalRevenue = completedJobs.fold(0.0, (sum, j) => sum + j.grandTotal);
        int totalTransactions = completedJobs.length;
        
        final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ringkasan Keuangan (Lunas)',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.purple),
              ),
              const Divider(thickness: 2),

              // KARTU METRIK UTAMA
              MetricCard(
                title: 'Total Pendapatan (Lunas)',
                value: formatCurrency.format(totalRevenue),
                icon: Icons.paid,
                color: Colors.green.shade700,
              ),
              MetricCard(
                title: 'Total Transaksi Lunas',
                value: totalTransactions.toString(),
                icon: Icons.receipt_long,
                color: Colors.blue.shade700,
              ),

              const SizedBox(height: 30),
              const Text(
                'Detail Transaksi Lunas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Divider(),

              // DAFTAR TRANSAKSI
              completedJobs.isEmpty
                  ? const Center(child: Text('Belum ada transaksi yang lunas.'))
                  : Column(
                      children: completedJobs.map((job) => ReportJobItem(job: job, formatCurrency: formatCurrency)).toList(),
                    ),
            ],
          ),
        );
      },
    );
  }
}

// --- WIDGET HELPER ---

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                Text(
                  value,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ReportJobItem extends StatelessWidget {
  final JobCard job;
  final NumberFormat formatCurrency;

  const ReportJobItem({required this.job, required this.formatCurrency, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          child: Text(job.vehiclePlate.split(' ').first),
        ),
        title: Text('${job.customer.name} - ${job.vehiclePlate}', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Keluar: ${DateFormat('dd MMM yyyy, HH:mm').format(job.dateOut ?? job.dateIn)}'),
        trailing: Text(
          formatCurrency.format(job.grandTotal),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16),
        ),
      ),
    );
  }
}