import 'dart:async';

import 'package:appdoptame/di/di.dart';
import 'package:appdoptame/features/auth/presentation/cubit/session_cubit.dart';
import 'package:appdoptame/features/shelters/domain/adopter_identity_review.dart';
import 'package:appdoptame/features/shelters/presentation/adopter_identity_review_screen.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/adopter_identity_review_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';

class _ReviewRepository implements AdopterIdentityReviewRepository {
  final pending = Completer<void>();
  String? reason;

  @override
  Future<AdopterIdentityReview?> load(
    String accountId,
    String requestId,
  ) async => const AdopterIdentityReview('attempt', {});

  @override
  Future<void> decide(
    String accountId,
    String requestId,
    String attemptId, {
    required bool approved,
    String? reason,
  }) {
    this.reason = reason;
    return pending.future;
  }
}

void main() {
  testWidgets(
    'correction dialog keeps its controller alive through dismissal',
    (tester) async {
      final auth = FakeAuthRepository.signedIn();
      final session = auth.createSessionCubit();
      final ready = session.stream.firstWhere(
        (state) => state is SessionSignedIn && state.access != null,
      );
      session.start();
      await ready;
      final repository = _ReviewRepository();
      getIt.pushNewScope();
      getIt.registerFactoryParam<AdopterIdentityReviewCubit, String, String>(
        (account, request) => AdopterIdentityReviewCubit(
          ReviewAdopterIdentity(repository),
          account,
          request,
        ),
      );
      addTearDown(() async {
        await getIt.popScope();
        await session.close();
      });
      await tester.pumpWidget(
        BlocProvider.value(
          value: session,
          child: const MaterialApp(
            home: AdopterIdentityReviewScreen(requestId: 'request'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Solicitar corrección'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  Foto borrosa  ');
      await tester.pump();
      await tester.tap(find.text('Enviar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(repository.reason, 'Foto borrosa');
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
