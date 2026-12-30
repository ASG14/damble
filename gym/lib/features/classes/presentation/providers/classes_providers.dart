import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/session/session.dart';
import '../../data/mock_classes_repository.dart';
import '../../domain/gym_class.dart';

final classesRepositoryProvider =
    Provider<ClassesRepository>((ref) => MockClassesRepository());

final classesProvider = FutureProvider<List<GymClass>>((ref) {
  return ref.watch(classesRepositoryProvider).listClasses(
        ref.watch(currentGymIdProvider),
      );
});
