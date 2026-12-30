import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Compatibility screen for the former class-level attendance route.
/// Attendance is now recorded per scheduled session.
class ClassAttendanceScreen extends StatelessWidget {
  const ClassAttendanceScreen({super.key, required this.classId});

  final String classId;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('حضور و غیاب کلاس'),
      ),
      child: SafeArea(
        child: Center(
          child: CupertinoButton.filled(
            onPressed: () => context.go('/classes/$classId'),
            child: const Text('مشاهده جلسات کلاس'),
          ),
        ),
      ),
    );
  }
}
