import 'package:flutter/foundation.dart';

/// Maps booking service/category fields to worker [category] labels for assignment.
abstract final class BookingCategoryMatcher {
  static const List<String> workerCategories = [
    'Cleaning',
    'Plumbing',
    'Electrical',
    'HVAC / AC Repair',
    'Painting',
    'Pest Control',
    'Pet Walking',
    'Appliance Repair',
  ];

  /// Resolves which worker category labels apply to this booking (strict — never all).
  static List<String> workerCategoriesForBooking({
    required String? categoryId,
    required String serviceName,
    String? serviceCategory,
  }) {
    final id = _normalizeSlug(categoryId);
    final service = serviceName.trim();
    final categoryLabel = serviceCategory?.trim() ?? '';

    debugPrint(
      '[BookingCategoryMatcher] Resolve booking → '
      'categoryId="$categoryId", serviceName="$serviceName", '
      'serviceCategory="$categoryLabel"',
    );

    if (categoryLabel.isNotEmpty) {
      final fromLabel = _resolveFromCategoryLabel(categoryLabel);
      if (fromLabel.isNotEmpty) {
        debugPrint('[BookingCategoryMatcher] Matched via serviceCategory: $fromLabel');
        return fromLabel;
      }
    }

    // Service title is usually more specific than categoryId slug (e.g. "Pet Walker").
    if (service.isNotEmpty && service != '—') {
      final fromService = _resolveFromServiceName(service);
      if (fromService.isNotEmpty) {
        debugPrint('[BookingCategoryMatcher] Matched via serviceName: $fromService');
        return fromService;
      }
    }

    if (id.isNotEmpty) {
      final fromId = _resolveFromCategoryId(id);
      if (fromId.isNotEmpty) {
        debugPrint('[BookingCategoryMatcher] Matched via categoryId: $fromId');
        return fromId;
      }
    }

    debugPrint(
      '[BookingCategoryMatcher] No category match — assignable worker list will be empty',
    );
    return [];
  }

  static bool workerMatchesAnyCategory(
    String workerCategory,
    List<String> targetCategories,
  ) {
    if (targetCategories.isEmpty) return false;

    final workerCanonical = _canonicalKey(workerCategory);
    for (final target in targetCategories) {
      if (_canonicalKey(target) == workerCanonical) return true;
      for (final alias in _displayAliasesFor(target)) {
        if (_canonicalKey(alias) == workerCanonical) return true;
      }
    }
    return false;
  }

  static String _normalizeSlug(String? value) =>
      value?.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ') ?? '';

  static List<String> _resolveFromCategoryLabel(String label) {
    final canonical = _canonicalKey(label);
    return _workerCategoriesForCanonical(canonical);
  }

  static List<String> _resolveFromCategoryId(String id) {
    const exact = <String, String>{
      'ac': 'hvac',
      'hvac': 'hvac',
      'cleaning': 'cleaning',
      'plumbing': 'plumbing',
      'electrician': 'electrical',
      'electrical': 'electrical',
      'painting': 'painting',
      'pest': 'pest',
      'pest-control': 'pest',
      'pet': 'petwalking',
      'pet-walking': 'petwalking',
      'pet_walking': 'petwalking',
      'pet-walker': 'petwalking',
      'petwalker': 'petwalking',
      'pet-walk': 'petwalking',
      'appliance': 'appliance',
      'appliance-repair': 'appliance',
    };

    if (exact.containsKey(id)) {
      return _workerCategoriesForCanonical(exact[id]!);
    }

    if (id.contains('pet') && !id.contains('pest')) {
      return _workerCategoriesForCanonical('petwalking');
    }
    if (id.contains('hvac') || id.contains('ac-repair') || id == 'ac-repair') {
      return _workerCategoriesForCanonical('hvac');
    }
    if (id.contains('plumb')) return _workerCategoriesForCanonical('plumbing');
    if (id.contains('clean')) return _workerCategoriesForCanonical('cleaning');
    if (id.contains('electr')) return _workerCategoriesForCanonical('electrical');
    if (id.contains('paint')) return _workerCategoriesForCanonical('painting');
    if (id.contains('pest')) return _workerCategoriesForCanonical('pest');
    if (id.contains('applianc')) return _workerCategoriesForCanonical('appliance');

    return [];
  }

  static List<String> _resolveFromServiceName(String service) {
    final lower = service.toLowerCase();

    if (_hasWord(lower, ['pet walker', 'pet walking', 'pet walk', 'dog walk', 'dog walking', 'cat sit', 'cat sitting'])) {
      return _workerCategoriesForCanonical('petwalking');
    }
    if (_hasWord(lower, ['ac repair', 'a/c repair', 'air conditioning', 'hvac', 'ac service', 'cooling repair'])) {
      return _workerCategoriesForCanonical('hvac');
    }
    if (_hasWord(lower, ['house cleaning', 'home cleaning', 'deep cleaning', 'maid', 'housekeeping'])) {
      return _workerCategoriesForCanonical('cleaning');
    }
    if (_hasWord(lower, ['plumb', 'pipe repair', 'tap repair', 'leak repair', 'drain'])) {
      return _workerCategoriesForCanonical('plumbing');
    }
    if (_hasWord(lower, ['electric', 'wiring', 'switchboard'])) {
      return _workerCategoriesForCanonical('electrical');
    }
    if (_hasWord(lower, ['paint', 'wallpaper'])) {
      return _workerCategoriesForCanonical('painting');
    }
    if (_hasWord(lower, ['pest control', 'cockroach', 'termite', 'ant treatment'])) {
      return _workerCategoriesForCanonical('pest');
    }
    if (_hasWord(lower, ['appliance repair', 'washing machine', 'refrigerator', 'microwave repair'])) {
      return _workerCategoriesForCanonical('appliance');
    }

    // Single-word service titles (e.g. "Pet Walker", "Plumbing")
    if (RegExp(r'\bpet\b').hasMatch(lower) && !RegExp(r'\bpest\b').hasMatch(lower)) {
      return _workerCategoriesForCanonical('petwalking');
    }
    if (RegExp(r'\bwalker\b').hasMatch(lower) && RegExp(r'\bpet\b').hasMatch(lower)) {
      return _workerCategoriesForCanonical('petwalking');
    }
    if (lower == 'plumbing' || lower.startsWith('plumb')) {
      return _workerCategoriesForCanonical('plumbing');
    }
    if (lower.contains('clean')) {
      return _workerCategoriesForCanonical('cleaning');
    }

    return [];
  }

  static bool _hasWord(String haystack, List<String> phrases) {
    for (final phrase in phrases) {
      if (haystack.contains(phrase)) return true;
    }
    return false;
  }

  static String _canonicalKey(String value) {
    final compact = value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return switch (compact) {
      'hvacacrepair' || 'acrepair' || 'hvac' || 'airconditioning' => 'hvac',
      'housecleaning' || 'cleaning' => 'cleaning',
      'electrician' || 'electrical' => 'electrical',
      'plumbing' => 'plumbing',
      'painting' => 'painting',
      'pestcontrol' => 'pest',
      'petwalking' || 'petwalker' || 'petwalk' => 'petwalking',
      'appliancerepair' || 'appliance' => 'appliance',
      _ => compact,
    };
  }

  static List<String> _workerCategoriesForCanonical(String canonical) {
    return switch (canonical) {
      'hvac' => ['HVAC / AC Repair'],
      'cleaning' => ['Cleaning'],
      'plumbing' => ['Plumbing'],
      'electrical' => ['Electrical'],
      'painting' => ['Painting'],
      'pest' => ['Pest Control'],
      'petwalking' => ['Pet Walking'],
      'appliance' => ['Appliance Repair'],
      _ => <String>[],
    };
  }

  static List<String> _displayAliasesFor(String workerCategory) {
    return switch (_canonicalKey(workerCategory)) {
      'hvac' => ['HVAC / AC Repair', 'HVAC', 'AC Repair', 'Air Conditioning'],
      'cleaning' => ['Cleaning', 'House Cleaning'],
      'electrical' => ['Electrical', 'Electrician'],
      'plumbing' => ['Plumbing'],
      'painting' => ['Painting'],
      'pest' => ['Pest Control'],
      'petwalking' => ['Pet Walking', 'Pet Walker'],
      'appliance' => ['Appliance Repair', 'Appliance'],
      _ => [workerCategory],
    };
  }
}
