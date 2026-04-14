import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'ads/admob_manager.dart';
import 'helper/constant.dart';
import 'helper/user_prefs.dart';
import 'models/collection_model.dart';
import 'view/about_info_view.dart';
import 'view/category_prompt_view.dart';
import 'view/home_view.dart';
import 'view/onboarding_view.dart';
import 'view/privacy_view.dart';
import 'view/prompt_detail_view.dart';
import 'view/saved_prompt_view.dart';
import 'view/setting_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserPrefs.init();

  await Hive.initFlutter();
  Hive.registerAdapter(CollectionModelAdapter());

  await Hive.openBox('saved_prompts'); // 🔑 important
  await Hive.openBox<CollectionModel>('collectionsBox');

  initCredit();

  await Purchases.setLogLevel(LogLevel.debug);
  await Purchases.configure(
    PurchasesConfiguration(AppStrings.revenueCatApiKey),
  );

  AdmobManager().initializeAdUnits(
    bannerId: AppStrings.bannerAdmobID,
    interstitialId: AppStrings.intersAdmobID,
    rewardedId: AppStrings.rewardAdmobID,
    nativeId: AppStrings.nativeAdmobID,
  );

  runApp(const MyApp());
}

void initCredit() {
  int? credit = UserPrefs.getCredit();
  if (credit == null) {
    UserPrefs.setCredit(10); // default credit
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        routes: {
          '/home': (_) => HomeView(),
          '/promptDetail': (_) => const PromptDetailView(),
          '/categoryPrompts': (_) => const CategoryPromptView(),
          '/savedPrompts': (_) => const SavedPromptView(),
          '/setting': (_) => const SettingView(),
          '/about': (_) => const AboutInfoView(),
          '/privacy': (_) => PrivacyView(isPrivacy: true),
          '/terms': (_) => PrivacyView(isPrivacy: false),
        },
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'SF', useMaterial3: true, brightness: Brightness.dark),
        darkTheme: ThemeData(fontFamily: 'SF', useMaterial3: true, brightness: Brightness.dark),
        home: UserPrefs.getStatusOnBoarding() == false
            ? const OnboardingView()
            : const HomeView()
    );
  }
}
