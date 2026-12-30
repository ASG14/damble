import '../../../core/domain/user/user.dart';
import '../domain/gym_class.dart';

class MockClassesRepository implements ClassesRepository {
  final _classes = <GymClass>[
    GymClass(
      id: 'c1',
      title: 'بدنسازی صبح',
      description: 'تمرین مقاومتی برای مبتدی‌ها',
      coachId: const UserId('u3'),
      weekday: 'شنبه',
      startTime: '07:30',
      durationMinutes: 60,
      capacity: 15,
      enrolled: 12,
      priceToman: 1200000,
    ),
    GymClass(
      id: 'c2',
      title: 'یوگا عصرانه',
      description: 'انعطاف و تنفس برای کاهش استرس',
      coachId: const UserId('u4'),
      weekday: 'دوشنبه',
      startTime: '18:00',
      durationMinutes: 75,
      capacity: 10,
      enrolled: 10,
      priceToman: 900000,
    ),
  ];

  @override
  Future<List<GymClass>> listClasses(String gymId) async => List.of(_classes);
}
