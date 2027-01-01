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

/// خلاصه‌ی نقش برای کارت: عنوان شغلی یا رشته‌های ورزشی
String personSummary(PersonRecord r) => switch (r.profile) {
      StaffProfile p => p.jobTitle,
      CoachProfile p => p.athlete.disciplines.join('، '),
      AthleteProfile p => p.info.disciplines.join('، '),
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

/// کارت شبکه‌ای برای نمای دسکتاپ (دو ستونه).
class UserGridCard extends StatelessWidget {
  const UserGridCard({super.key, required this.record, required this.onTap});

  final PersonRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final u = record.user;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s3),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          children: [
            UserAvatar(name: u.fullName, url: u.avatarUrl, size: 44),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    u.fullName,
                    style: AppText.heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    personSummary(record),
                    style: AppText.caption(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Row(
                    children: [
                      StatusBadge(status: u.status),
                      const SizedBox(width: AppSpacing.s2),
                      Text(toPersianDigits(u.phone),
                          style: AppText.caption(context)),
                    ],
                  ),
                ],
              ),
            ),
            const CupertinoListTileChevron(),
          ],
        ),
      ),
    );
  }
}
