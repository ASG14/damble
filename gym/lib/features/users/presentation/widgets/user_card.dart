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

/// یک ردیف کاربر در فید. داخل CupertinoListSection قرار می‌گیرد تا با بقیه‌ی لیست‌ها یکسان باشد.
class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.record, required this.onTap});

  final PersonRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final u = record.user;
    return CupertinoListTile(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      leading: UserAvatar(name: u.fullName, url: u.avatarUrl, size: 40),
      title: Text(u.fullName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            personSummary(record),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(context),
          ),
          const SizedBox(height: AppSpacing.s1),
          Row(
            children: [
              StatusBadge(status: u.status),
              const SizedBox(width: AppSpacing.s2),
              Text(toPersianDigits(u.phone), style: AppText.caption(context)),
            ],
          ),
        ],
      ),
      trailing: const CupertinoListTileChevron(),
    );
  }
}
