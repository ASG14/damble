import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../domain/models/athlete_profile.dart';
import '../../domain/models/coach_profile.dart';
import '../../domain/models/person_record.dart';
import '../../domain/models/staff_profile.dart';
import 'status_badge.dart';
import 'user_avatar.dart';

/// خلاصه‌ی نقش برای کارت: مثلاً «مدیر · شرح وظیفه» یا «بدنسازی، تغذیه»
String personSummary(PersonRecord r) => switch (r.profile) {
      StaffProfile p => '${p.role.label} · ${p.jobDescription}',
      CoachProfile p => p.specialties.join('، '),
      AthleteProfile p => p.goal,
      _ => '',
    };

/// کارت یک کاربر در فید
class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.record, required this.onTap});

  final PersonRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final u = record.user;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s3),
        decoration: BoxDecoration(
          color: AppColors.neutral1,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            UserAvatar(name: u.fullName, url: u.avatarUrl),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(u.fullName,
                      style: AppText.heading.copyWith(fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(
                    personSummary(record),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption,
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Row(
                    children: [
                      StatusBadge(status: u.status),
                      const SizedBox(width: AppSpacing.s2),
                      Text(toPersianDigits(u.phone), style: AppText.caption),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(CupertinoIcons.chevron_left,
                size: 16, color: AppColors.neutral3),
          ],
        ),
      ),
    );
  }
}
