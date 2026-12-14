import 'dart:async';

import 'package:appdoptame/features/shelters/domain/create_pet_use_case.dart';
import 'package:appdoptame/features/shelters/domain/pet_creation_repository.dart';
import 'package:appdoptame/features/shelters/domain/pet_submission.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_pet_creation.dart';

void main() {
  late FakePetBackend backend;
  late CreatePetUseCase create;
  late PetCreationAttempt attempt;
  late List<PetCreationStage> stages;

  setUp(() {
    backend = FakePetBackend();
    create = CreatePetUseCase(backend, backend);
    attempt = PetCreationAttempt(
      representativeId: 'representative',
      details: const PetDetails(
        name: 'Milo',
        ageGroup: ShelterPetAgeGroup.young,
        sex: PetSex.male,
        size: PetSize.medium,
      ),
      photos: [testPhoto('first'), testPhoto('second')],
    );
    stages = [];
  });

  Future<bool> submit() =>
      create(attempt, onStage: stages.add, isCancelled: () => false);

  test(
    'creates a draft and attaches photos in cover order before publishing',
    () async {
      expect(await submit(), isTrue);
      expect(stages, PetCreationStage.values);
      expect(backend.calls, [
        'shelter:representative',
        'draft:approved-shelter',
        'upload:pet-id/first.jpg',
        'register:pet-id:0',
        'upload:pet-id/second.jpg',
        'register:pet-id:1',
        'publish:pet-id',
      ]);
      expect(backend.photoRows[0]?.objectKey, 'pet-id/first.jpg');
    },
  );

  test('partial upload failure retries only the incomplete photo', () async {
    backend.beforeUpload = (reference) {
      if (reference.objectKey.endsWith('second.jpg')) {
        throw TimeoutException('upload');
      }
    };
    await expectLater(submit(), throwsA(isA<TimeoutException>()));
    expect(attempt.hasDraft, isTrue);
    expect(backend.published, isFalse);
    expect(backend.photoRows.keys, [0]);

    backend.beforeUpload = null;
    expect(await submit(), isTrue);
    expect(
      backend.calls.where((call) => call.startsWith('draft:')),
      hasLength(1),
    );
    expect(
      backend.calls.where((call) => call == 'upload:pet-id/first.jpg'),
      hasLength(1),
    );
    expect(backend.photoRows.keys, [0, 1]);
  });

  test(
    'recovers lost upload and metadata responses without rewriting',
    () async {
      backend.afterUpload = (_) => throw TimeoutException('upload response');
      await expectLater(submit(), throwsA(isA<TimeoutException>()));
      expect(backend.photoRows, isEmpty);
      expect(backend.published, isFalse);

      backend.afterUpload = null;
      backend.afterRegister = (_) =>
          throw TimeoutException('metadata response');
      await expectLater(submit(), throwsA(isA<TimeoutException>()));
      expect(backend.photoRows.keys, [0]);
      expect(backend.published, isFalse);

      backend.afterRegister = null;
      expect(await submit(), isTrue);
      expect(
        backend.calls.where((call) => call == 'upload:pet-id/first.jpg'),
        hasLength(1),
      );
      expect(
        backend.calls.where((call) => call == 'register:pet-id:0'),
        hasLength(1),
      );
    },
  );

  test(
    'recovers a rejected photo reference write using the existing object',
    () async {
      backend.beforeRegister = (_) => throw StateError('metadata rejected');
      await expectLater(submit(), throwsStateError);
      expect(backend.published, isFalse);
      backend.beforeRegister = null;
      expect(await submit(), isTrue);
      expect(
        backend.calls.where((call) => call == 'upload:pet-id/first.jpg'),
        hasLength(1),
      );
    },
  );

  test('a conflicting photo reference prevents publication', () async {
    backend.beforeRegister = (_) => throw TimeoutException('metadata response');
    await expectLater(submit(), throwsA(isA<TimeoutException>()));
    backend.photoRows[0] = backend.referenceFor('pet-id', 'unrelated');
    await expectLater(submit(), throwsStateError);
    expect(backend.published, isFalse);
  });

  test('publication can be retried after its response is lost', () async {
    backend.afterPublish = () => throw TimeoutException('publication response');
    await expectLater(submit(), throwsA(isA<TimeoutException>()));
    expect(backend.photoRows.keys, [0, 1]);

    backend.afterPublish = null;
    backend.calls.clear();
    expect(await submit(), isTrue);
    expect(backend.calls, ['publish:pet-id']);
  });

  test('ambiguous draft creation never sends a second insert', () async {
    backend.beforeCreate = () async => throw const DraftOutcomeUnknown();
    await expectLater(submit(), throwsA(isA<DraftOutcomeUnknown>()));
    await expectLater(submit(), throwsA(isA<DraftOutcomeUnknown>()));
    expect(backend.calls, ['shelter:representative', 'draft:approved-shelter']);
  });

  test('missing approved shelter prevents draft creation', () async {
    backend.shelterId = null;
    await expectLater(submit(), throwsA(isA<ApprovedShelterUnavailable>()));
    expect(backend.calls, ['shelter:representative']);
  });

  test('an in-flight submission cannot create a second draft', () async {
    final releaseDraft = Completer<void>();
    backend.beforeCreate = () => releaseDraft.future;
    final first = submit();
    expect(await submit(), isFalse);
    releaseDraft.complete();
    expect(await first, isTrue);
    expect(
      backend.calls.where((call) => call.startsWith('draft:')),
      hasLength(1),
    );
  });
}
