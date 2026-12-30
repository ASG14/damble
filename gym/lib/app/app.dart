import 'package:cupertino_ui/cupertino_ui.dart'
    hide GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/design/app_tokens.dart';
import 'router.dart';

class GymApp extends StatelessWidget {
  const GymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp.router(
      title: 'مدیریت باشگاه',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: const [
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: const CupertinoThemeData(
        primaryColor: AppColors.blue3,
        scaffoldBackgroundColor: AppColors.neutral2,
      ),
      routerConfig: appRouter,
    );
  }
}
