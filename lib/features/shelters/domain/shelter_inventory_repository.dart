import 'shelter_inventory.dart';

abstract interface class ShelterInventoryRepository {
  /// Returns null when the representative has no shelter with a complete registration.
  Future<ShelterInventory?> load(String representativeId);
}
