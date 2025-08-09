import 'service_provider_model.dart';

enum BookingStatus { pending, accepted, inProgress, completed, cancelled }

class BookingModel {
  final String id;
  final String customerId;
  final String providerId;
  final String serviceType;
  final DateTime scheduledDate;
  final String address;
  final double estimatedPrice;
  final double? finalPrice;
  final String? notes;
  final BookingStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ServiceProviderModel? provider;

  BookingModel({
    required this.id,
    required this.customerId,
    required this.providerId,
    required this.serviceType,
    required this.scheduledDate,
    required this.address,
    required this.estimatedPrice,
    this.finalPrice,
    this.notes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.provider,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'],
      customerId: json['customer_id'],
      providerId: json['provider_id'],
      serviceType: json['service_type'],
      scheduledDate: DateTime.parse(json['scheduled_date']),
      address: json['address'],
      estimatedPrice: json['estimated_price'].toDouble(),
      finalPrice: json['final_price']?.toDouble(),
      notes: json['notes'],
      status: _parseStatus(json['status']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      provider: json['service_providers'] != null
          ? ServiceProviderModel.fromJson(json['service_providers'])
          : null,
    );
  }

  static BookingStatus _parseStatus(String status) {
    switch (status) {
      case 'pending':
        return BookingStatus.pending;
      case 'accepted':
        return BookingStatus.accepted;
      case 'in_progress':
        return BookingStatus.inProgress;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }

  String get statusString {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.accepted:
        return 'Accepted';
      case BookingStatus.inProgress:
        return 'In Progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}

extension BookingStatusExtension on BookingStatus {
  String toLowerCase() {
    switch (this) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.accepted:
        return 'accepted';
      case BookingStatus.inProgress:
        return 'in_progress';
      case BookingStatus.completed:
        return 'completed';
      case BookingStatus.cancelled:
        return 'cancelled';
    }
  }
}
