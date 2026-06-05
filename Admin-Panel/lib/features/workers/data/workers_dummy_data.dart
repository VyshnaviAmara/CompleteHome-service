import 'package:admin_panel/features/workers/data/workers_catalog_data.dart';
import 'package:admin_panel/features/workers/models/worker.dart';

/// Local fallback list — same catalog used for Firestore seeding.
abstract final class WorkersDummyData {
  static const List<String> skills = WorkersCatalogData.categories;

  static final List<Worker> initialWorkers =
      List<Worker>.from(WorkersCatalogData.allWorkers);
}
