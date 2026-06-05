import 'package:admin_panel/features/services/models/service.dart';
import 'package:admin_panel/features/services/models/service_status.dart';

abstract final class ServicesDummyData {
  static final List<Service> initialServices = [
    Service(
      id: 'SRV-001',
      name: 'House Cleaning',
      description:
          'Professional deep cleaning for homes including kitchen, bathrooms, and living areas.',
      category: 'Cleaning',
      price: 80,
      duration: '2 hours',
      imageUrl: 'https://picsum.photos/seed/cleaning/200/200',
      status: ServiceStatus.active,
    ),
    Service(
      id: 'SRV-002',
      name: 'Plumbing',
      description:
          'Expert plumbing repairs including leaks, pipe fixes, and fixture installations.',
      category: 'Plumbing',
      price: 120,
      duration: '1.5 hours',
      imageUrl: 'https://picsum.photos/seed/plumbing/200/200',
      status: ServiceStatus.active,
    ),
    Service(
      id: 'SRV-003',
      name: 'Electrician',
      description:
          'Licensed electrical services for wiring, outlets, switches, and safety inspections.',
      category: 'Electrical',
      price: 150,
      duration: '2 hours',
      imageUrl: 'https://picsum.photos/seed/electrical/200/200',
      status: ServiceStatus.active,
    ),
    Service(
      id: 'SRV-004',
      name: 'AC Repair',
      description:
          'Air conditioning diagnostics, repairs, and maintenance for all major brands.',
      category: 'HVAC',
      price: 200,
      duration: '3 hours',
      imageUrl: 'https://picsum.photos/seed/acrepair/200/200',
      status: ServiceStatus.active,
    ),
    Service(
      id: 'SRV-005',
      name: 'Painting',
      description:
          'Interior and exterior painting with premium finishes and surface preparation.',
      category: 'Painting',
      price: 350,
      duration: '6 hours',
      imageUrl: 'https://picsum.photos/seed/painting/200/200',
      status: ServiceStatus.active,
    ),
    Service(
      id: 'SRV-006',
      name: 'Pest Control',
      description:
          'Safe and effective pest control treatments for residential properties.',
      category: 'Pest Control',
      price: 95,
      duration: '1 hour',
      imageUrl: 'https://picsum.photos/seed/pestcontrol/200/200',
      status: ServiceStatus.inactive,
    ),
  ];
}
