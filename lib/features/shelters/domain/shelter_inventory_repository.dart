import 'shelter_inventory.dart';

abstract interface class ShelterInventoryRepository {
  /// Returns null when the representative has no approved shelter.
  Future<ShelterInventory?> load(String representativeId);
}
