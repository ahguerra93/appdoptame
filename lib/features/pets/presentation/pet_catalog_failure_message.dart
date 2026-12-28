import '../domain/pet_catalog_repository.dart';

String petCatalogFailureMessage(PetCatalogFailure failure, String retryable) =>
    switch (failure) {
      PetCatalogFailure.invalidRequest =>
        'No pudimos aplicar los filtros. Revisa tu selección.',
      PetCatalogFailure.session =>
        'Tu sesión ha vencido. Vuelve a iniciar sesión.',
      PetCatalogFailure.retryable => retryable,
    };
