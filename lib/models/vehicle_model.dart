// lib/models/vehicle_model.dart

class Vehicle {
  final String id;
  String plateNumber;
  String brand;
  String model;
  String year;

  Vehicle({
    required this.id,
    required this.plateNumber,
    required this.brand,
    required this.model,
    required this.year,
  });
}