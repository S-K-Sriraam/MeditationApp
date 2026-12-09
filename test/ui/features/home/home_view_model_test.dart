import 'package:flutter_test/flutter_test.dart';
import 'package:meditation_app/data/repositories/meditation_repository.dart';
import 'package:meditation_app/data/services/preferences_storage_service.dart';
import 'package:meditation_app/domain/models/meditation_session.dart';
import 'package:meditation_app/ui/features/home/view_models/home_view_model.dart';

void main() {
  group('HomeViewModel', () {
    late InMemoryPreferencesStorageService storage;
    late MeditationRepository repository;
    late HomeViewModel viewModel;

    setUp(() {
      storage = InMemoryPreferencesStorageService();
      repository = MeditationRepository(storage: storage);
      viewModel = HomeViewModel(meditationRepository: repository);
    });

    test('filters sessions by category and clears filter cleanly', () {
      final allCount = viewModel.sessions.length;
      expect(allCount, greaterThan(1));

      viewModel.selectCategory(MeditationCategory.breathing);
      expect(
        viewModel.sessions.every(
          (session) => session.category == MeditationCategory.breathing,
        ),
        isTrue,
      );
      expect(viewModel.sessions.length, lessThan(allCount));

      viewModel.selectCategory(null);
      expect(viewModel.sessions.length, allCount);
    });

    test('records completed session statistics and persists them', () async {
      await viewModel.load();
      expect(viewModel.stats.completedSessions, 0);
      expect(viewModel.stats.totalMinutes, 0);

      await viewModel.recordCompletedSession(10);

      expect(viewModel.stats.completedSessions, 1);
      expect(viewModel.stats.totalMinutes, 10);

      final reloaded = await repository.loadStats();
      expect(reloaded.completedSessions, 1);
      expect(reloaded.totalMinutes, 10);
    });
  });
}
