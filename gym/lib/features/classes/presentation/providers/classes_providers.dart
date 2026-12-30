import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/session/session.dart';
import '../../data/mock_classes_repository.dart';
import '../../domain/gym_class.dart';

final classesRepositoryProvider =
    Provider<ClassesRepository>((ref) => MockClassesRepository());
final classesProvider = FutureProvider<List<GymClass>>((ref) => ref
    .watch(classesRepositoryProvider)
    .listClasses(ref.watch(currentGymIdProvider)));
final classDetailProvider = FutureProvider.family<GymClass?, String>(
    (ref, id) => ref
        .watch(classesRepositoryProvider)
        .getClass(gymId: ref.watch(currentGymIdProvider), classId: id));

/// Clock tick keeps time-derived class/session states fresh while a page remains open.
final classStatusClockProvider = StreamProvider<DateTime>((ref) =>
    Stream<DateTime>.periodic(
        const Duration(seconds: 30), (_) => DateTime.now()));
