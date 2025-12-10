// lib/providers/app_provider.dart

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/customer_model.dart';
import '../models/vehicle_model.dart';
import '../models/part_model.dart';
import '../models/service_model.dart';
import '../models/jobcard_model.dart';

class AppProvider with ChangeNotifier {
  final _uuid = const Uuid();

  // --- STATE AUTENTIKASI BARU ---
  bool _isAuthenticated = false;
  String? _currentUserEmail;

  bool get isAuthenticated => _isAuthenticated;
  String? get currentUserEmail => _currentUserEmail;
  // -----------------------------

  // --- DATA LIST UTAMA ---
  List<Customer> _customers = [];
  List<Part> _inventory = [];
  List<Service> _availableServices = [];
  List<JobCard> _jobCards = [];

  // Getters
  List<Customer> get customers => [..._customers];
  List<Part> get inventory => [..._inventory];
  List<Service> get availableServices => [..._availableServices];
  List<JobCard> get jobCards => [..._jobCards];

  AppProvider() {
    _initializeDummyData();
  }

  // --- FUNGSI AUTENTIKASI BARU ---

  // 1. Mock Login (Untuk Demo, kita hanya cek email & password)
  Future<bool> login(String email, String password) async {
    // Dalam aplikasi nyata: panggil API backend, verifikasi
    await Future.delayed(const Duration(milliseconds: 500)); // Simulasi delay API
    
    // Logika sederhana: anggap login berhasil jika email dan password tidak kosong
    if (email.isNotEmpty && password == '123') {
      _isAuthenticated = true;
      _currentUserEmail = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  // 2. Mock Register
  Future<bool> register(String email, String password) async {
    // Dalam aplikasi nyata: panggil API backend, simpan user baru
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Logika sederhana: selalu berhasil (tapi tidak benar-benar menyimpan)
    if (email.isNotEmpty && password.length >= 3) {
      // Di sini kita bisa menambahkan user ke list user (jika kita punya model User)
      // Untuk demo, kita anggap register berhasil lalu langsung login
      _isAuthenticated = true;
      _currentUserEmail = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  // 3. Logout
  void logout() {
    _isAuthenticated = false;
    _currentUserEmail = null;
    notifyListeners();
    // Dalam aplikasi nyata: hapus token dari shared preferences/secure storage
  }

  // --- FUNGSI UTAMA UNTUK PELANGGAN ---
  void addCustomer(String name, String phone, Vehicle vehicle) {
    final newCustomer = Customer(
      id: _uuid.v4(),
      name: name,
      phone: phone,
      vehicles: [vehicle],
    );
    _customers.add(newCustomer);
    notifyListeners();
  }
  // Tambahkan method ini di sini:
Vehicle createVehicle(String plate, String brand, String model, String year) {
  return Vehicle(
    id: _uuid.v4(),
    plateNumber: plate,
    brand: brand,
    model: model,
    year: year,
  );
}
  // --- FUNGSI UTAMA UNTUK JOB CARD ---
  void addJobCard(String customerId, String plate, String mechanic) {
    // 1. Cari Pelanggan
    final customer = _customers.firstWhere((c) => c.id == customerId);
    
    // 2. Buat Job Card Baru (dengan asumsi awalnya kosong)
    final newJob = JobCard(
      id: _uuid.v4(),
      customer: customer,
      vehiclePlate: plate,
      mechanicName: mechanic,
      dateIn: DateTime.now(),
      servicesUsed: [], // Awalnya kosong
      partsUsed: [], // Awalnya kosong
    );
    
    _jobCards.add(newJob);
    notifyListeners();
  }

  // TODO: Tambahkan fungsi untuk update JobCard (menambahkan Part/Service)

  // --- FUNGSI UTAMA UNTUK INVENTORY ---
  void addPartToInventory(String name, String sku, int stock, double price) {
    final newPart = Part(
      id: _uuid.v4(),
      name: name,
      sku: sku,
      stock: stock,
      price: price,
    );
    _inventory.add(newPart);
    notifyListeners();
  }
  // 1. Fungsi untuk menambahkan Suku Cadang (Part)
  void addPartToJobCard(String jobId, Part part, int quantity) {
    final jobIndex = _jobCards.indexWhere((j) => j.id == jobId);
    if (jobIndex != -1) {
      final job = _jobCards[jobIndex];
      
      // Cek apakah Part sudah pernah digunakan di job ini
      final usedPartIndex = job.partsUsed.indexWhere((up) => up.part.id == part.id);
      
      if (usedPartIndex != -1) {
          // Jika sudah ada, jangan tambahkan lagi, ini menyederhanakan logika demo
          // Dalam aplikasi nyata, Anda mungkin ingin menambah kuantitasnya
          return; 
      }
      
      // Kurangi stok inventaris secara permanen
      _decreaseInventoryStock(part.id, quantity);
      
      // Tambahkan Part ke Job Card
      job.partsUsed.add(UsedPart(part: part, quantity: quantity));
      
      notifyListeners();
    }
  }

  // 2. Fungsi untuk menambahkan Jasa (Service)
  void addServiceToJobCard(String jobId, Service service) {
    final jobIndex = _jobCards.indexWhere((j) => j.id == jobId);
    if (jobIndex != -1) {
      final job = _jobCards[jobIndex];
      // Pastikan Service belum ada di daftar (untuk menghindari duplikasi jasa)
      if (!job.servicesUsed.any((s) => s.id == service.id)) {
        job.servicesUsed.add(service);
        notifyListeners();
      }
    }
  }
  
  // 3. Fungsi untuk mengubah Status Job Card
  void updateJobStatus(String jobId, JobStatus newStatus) {
    final jobIndex = _jobCards.indexWhere((j) => j.id == jobId);
    if (jobIndex != -1) {
      _jobCards[jobIndex].status = newStatus;
      
      // Jika statusnya SELESAI/LUNAS, catat waktu keluar
      if (newStatus == JobStatus.completed || newStatus == JobStatus.paid) {
         _jobCards[jobIndex].dateOut = DateTime.now();
      }
      notifyListeners();
    }
  }

  // --- PRIVATE HELPER: KURANGI STOK ---
  void _decreaseInventoryStock(String partId, int quantity) {
    final partIndex = _inventory.indexWhere((p) => p.id == partId);
    if (partIndex != -1) {
      // Pastikan stok tidak negatif
      if (_inventory[partIndex].stock >= quantity) {
        _inventory[partIndex].stock -= quantity;
      } else {
        // Handle error: stok tidak cukup (diabaikan untuk demo ini)
      }
    }
  }
  // --- INI HANYA UNTUK MEMBUAT DATA AWAL (DUMMY) ---
  void _initializeDummyData() {
    // Dummy Parts
    addPartToInventory('Oli Mesin 1L', 'O-001', 50, 55000);
    addPartToInventory('Filter Udara', 'FU-005', 20, 35000);
    
    // Dummy Services
    _availableServices = [
      Service(id: 's1', name: 'Ganti Oli', price: 20000),
      Service(id: 's2', name: 'Tune Up Ringan', price: 75000),
    ];
    
    // Dummy Customer & Vehicle
    final initialVehicle = Vehicle(
      id: _uuid.v4(),
      plateNumber: 'B 1234 ABC',
      brand: 'Honda',
      model: 'Jazz',
      year: '2018',
    );
    
    addCustomer('Budi Santoso', '08123456789', initialVehicle);
    
    // Dummy JobCard
    final budi = _customers.first;
    final oli = _inventory.firstWhere((p) => p.sku == 'O-001');
    final gantiOli = _availableServices.firstWhere((s) => s.name == 'Ganti Oli');

    _jobCards.add(JobCard(
      id: _uuid.v4(),
      customer: budi,
      vehiclePlate: budi.vehicles.first.plateNumber,
      mechanicName: 'Andi',
      dateIn: DateTime.now().subtract(const Duration(hours: 3)),
      status: JobStatus.inProgress,
      servicesUsed: [gantiOli],
      partsUsed: [UsedPart(part: oli, quantity: 4)],
      notes: 'Ganti oli rutin dan cek kaki-kaki.',
    ));
    
  }
}