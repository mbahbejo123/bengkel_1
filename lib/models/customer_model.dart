// lib/models/customer_model.dart

import 'vehicle_model.dart';

class Customer {
  final String id;
  String name;
  String phone;
  List<Vehicle> vehicles;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicles,
  });
}