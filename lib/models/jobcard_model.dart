// lib/models/jobcard_model.dart

import 'customer_model.dart';
import 'part_model.dart';
import 'service_model.dart';

enum JobStatus { waiting, inProgress, completed, paid }

class UsedPart {
  final Part part;
  final int quantity;
  final double subtotal;

  UsedPart({required this.part, required this.quantity})
      : subtotal = part.price * quantity;
}

class JobCard {
  final String id;
  final Customer customer;
  final String vehiclePlate;
  final String mechanicName;
  final DateTime dateIn;
  DateTime? dateOut;
  JobStatus status;
  
  // Detail pekerjaan
  List<Service> servicesUsed;
  List<UsedPart> partsUsed;
  String notes;

  JobCard({
    required this.id,
    required this.customer,
    required this.vehiclePlate,
    required this.mechanicName,
    required this.dateIn,
    this.dateOut,
    this.status = JobStatus.waiting,
    required this.servicesUsed,
    required this.partsUsed,
    this.notes = '',
  });

  double get serviceTotal => servicesUsed.fold(0, (sum, service) => sum + service.price);
  double get partsTotal => partsUsed.fold(0, (sum, part) => sum + part.subtotal);
  double get grandTotal => serviceTotal + partsTotal;
}