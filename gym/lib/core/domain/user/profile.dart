import 'user.dart';

/// قرارداد پایه‌ی پروفایل. هر سامانه (کارکنان، مربی، ورزشکار و ...) آن را پیاده می‌کند.
abstract interface class Profile {
  String get kind;
  UserId get userId;
  String get gymId;
}

/// یک کاربر به‌همراه پروفایلش در یک سامانه
typedef Entry<P extends Profile> = ({User user, P profile});
