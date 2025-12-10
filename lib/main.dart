import 'package:bengkel_1/screens/report_screen.dart'; // Sudah di-import
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart'; // AppProvider yang mengelola Auth dan Data
import 'screens/auth_screen.dart';   // Screen Login/Register
import 'screens/customer_screen.dart';
import 'screens/jobcard_screen.dart';
import 'screens/inventory_screen.dart';


void main() {
  runApp(
    ChangeNotifierProvider(
      // Bungkus aplikasi dengan Provider
      create: (context) => AppProvider(),
      child: const MechanicApp(),
    ),
  );
}

class MechanicApp extends StatelessWidget {
  const MechanicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bengkel App Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.teal,
        ),
      ),
      // ROUTING UTAMA BERDASARKAN STATUS AUTENTIKASI
      home: Consumer<AppProvider>(
        builder: (context, provider, _) { // Mengubah 'auth' menjadi 'provider' agar konsisten
          if (provider.isAuthenticated) {
            // Jika sudah login, tampilkan aplikasi utama
            return const MainTabScreen();
          } else {
            // Jika belum login, tampilkan layar login
            return const AuthScreen();
          }
        },
      ),
    );
  }
}

class MainTabScreen extends StatelessWidget {
  const MainTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Akses AppProvider untuk menampilkan email dan fungsi logout
    final provider = Provider.of<AppProvider>(context, listen: false); 
    
    return DefaultTabController(
      length: 4, 
      child: Scaffold(
        appBar: AppBar(
          title: Text('Bengkel App Pro - ${provider.currentUserEmail ?? 'User'}'), // Tampilkan email
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                provider.logout(); // Panggil fungsi logout
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Anda Berhasil Logout.')),
                );
              },
              tooltip: 'Logout',
            )
          ],
          bottom: const TabBar(
            isScrollable: true, // Tambahkan ini agar bisa memuat 4 tab
            tabs: [
              Tab(icon: Icon(Icons.receipt_long), text: 'Job Card'),
              Tab(icon: Icon(Icons.people), text: 'Pelanggan'),
              Tab(icon: Icon(Icons.inventory), text: 'Inventaris'),
              Tab(icon: Icon(Icons.analytics), text: 'Laporan'), 
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            JobCardScreen(), 
            CustomerScreen(), 
            InventoryScreen(),
            ReportScreen(), 
          ],
        ),
      ),
    );
  }
}