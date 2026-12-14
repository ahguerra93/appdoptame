import 'shelter_inventory.dart';
import 'shelter_inventory_repository.dart';

final class LoadShelterInventory {
  const LoadShelterInventory(this._repository);

  final ShelterInventoryRepository _repository;

  Future<ShelterInventory?> call(String representativeId) =>
      _repository.load(representativeId);
}
