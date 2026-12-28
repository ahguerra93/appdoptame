import 'shelter_inventory_pet_row.dart';

final class ShelterInventoryPage {
  const ShelterInventoryPage._({required this.pets, required this.hasMore});

  final List<ShelterInventoryPetRow> pets;
  final bool hasMore;

  factory ShelterInventoryPage.fromResponse(
    Object? response, {
    required int expectedPage,
    required int expectedPageSize,
  }) {
    if (response
        case {
          'pets': final List<Object?> pets,
          'page': final int page,
          'page_size': final int pageSize,
          'has_more': final bool hasMore,
        }
        when page == expectedPage &&
            pageSize == expectedPageSize &&
            pets.length <= pageSize &&
            (!hasMore || pets.length == pageSize)) {
      return ShelterInventoryPage._(
        pets: pets.map(ShelterInventoryPetRow.fromResponse).toList(),
        hasMore: hasMore,
      );
    }
    throw const FormatException('Invalid shelter inventory page');
  }
}
