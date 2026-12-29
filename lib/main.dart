import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:google_fonts/google_fonts.dart';

import 'routes/app_pages.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final lobsterLicense = await rootBundle.loadString(
      'assets/fonts/OFL-Lobster.txt',
    );
    yield LicenseEntryWithLineBreaks(['Lobster'], lobsterLicense);
    final poppinsLicense = await rootBundle.loadString(
      'assets/fonts/OFL-Poppins.txt',
    );
    yield LicenseEntryWithLineBreaks(['Poppins'], poppinsLicense);
  });
  runApp(const FoodgoApp());
}

class FoodgoApp extends StatelessWidget {
  const FoodgoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Foodgo',
      debugShowCheckedModeBanner: false,
      enableLog: kDebugMode,
      initialBinding: FoodgoInitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
      locale: const Locale('en', 'US'),
      supportedLocales: const [Locale('en', 'US')],
      localizationsDelegates: mui.GlobalMaterialLocalizations.delegates,
      defaultTransition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 320),
    );
  }
}
