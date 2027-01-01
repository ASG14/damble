import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/job_info.dart';

/// فهرست عناوین شغلی نیروهای خدماتی. مدیر از طریق سکشن عناوین آن را تکمیل می‌کند.
/// فعلاً در حافظه است و بعد از توسعه‌ی بک‌اند از API خوانده می‌شود.
final jobTitlesProvider = StateProvider<List<String>>((ref) => List.of(kJobTitles));
