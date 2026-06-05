import 'package:admin_panel/features/services/models/service_status.dart';

class Service {
  const Service({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.duration,
    required this.imageUrl,
    required this.status,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final String duration;
  final String imageUrl;
  final ServiceStatus status;

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      duration: json['duration'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      status: _statusFromJson(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'duration': duration,
      'imageUrl': imageUrl,
      'status': status.name,
    };
  }

  static ServiceStatus _statusFromJson(dynamic value) {
    if (value is! String) {
      return ServiceStatus.active;
    }

    final normalized = value.trim().toLowerCase();

    for (final status in ServiceStatus.values) {
      if (status.name.toLowerCase() == normalized ||
          status.label.toLowerCase() == normalized) {
        return status;
      }
    }

    return ServiceStatus.active;
  }

  Service copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? price,
    String? duration,
    String? imageUrl,
    ServiceStatus? status,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      duration: duration ?? this.duration,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
    );
  }
}
