import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @homeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Rasmlaringizdan musiqali video yasang'**
  String get homeTitle;

  /// No description provided for @homeText.
  ///
  /// In uz, this message translates to:
  /// **'Rasmlarni tanlang, musiqa va animatsiya qoʻshing.'**
  String get homeText;

  /// No description provided for @pickPhotos.
  ///
  /// In uz, this message translates to:
  /// **'Rasmlarni tanlash'**
  String get pickPhotos;

  /// No description provided for @newVideo.
  ///
  /// In uz, this message translates to:
  /// **'Yangi video'**
  String get newVideo;

  /// No description provided for @videoReady.
  ///
  /// In uz, this message translates to:
  /// **'Video tayyor'**
  String get videoReady;

  /// No description provided for @back.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get back;

  /// No description provided for @done.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancel;

  /// No description provided for @share.
  ///
  /// In uz, this message translates to:
  /// **'Ulashish'**
  String get share;

  /// No description provided for @delete.
  ///
  /// In uz, this message translates to:
  /// **'Oʻchirish'**
  String get delete;

  /// No description provided for @play.
  ///
  /// In uz, this message translates to:
  /// **'Koʻrish'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In uz, this message translates to:
  /// **'Toʻxtatish'**
  String get pause;

  /// No description provided for @photosSummary.
  ///
  /// In uz, this message translates to:
  /// **'{count} / {max} rasm · {seconds} soniya'**
  String photosSummary(int count, int max, int seconds);

  /// No description provided for @reorderHint.
  ///
  /// In uz, this message translates to:
  /// **'Tartibi uchun bosib turib suring'**
  String get reorderHint;

  /// No description provided for @photoNumber.
  ///
  /// In uz, this message translates to:
  /// **'{count}-rasm'**
  String photoNumber(int count);

  /// No description provided for @addPhoto.
  ///
  /// In uz, this message translates to:
  /// **'Rasm qoʻshish'**
  String get addPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In uz, this message translates to:
  /// **'Rasmni olib tashlash'**
  String get removePhoto;

  /// No description provided for @makeVideo.
  ///
  /// In uz, this message translates to:
  /// **'Videoni tayyorlash'**
  String get makeVideo;

  /// No description provided for @needMorePhotos.
  ///
  /// In uz, this message translates to:
  /// **'Kamida {count} ta rasm tanlang'**
  String needMorePhotos(int count);

  /// No description provided for @music.
  ///
  /// In uz, this message translates to:
  /// **'Musiqa'**
  String get music;

  /// No description provided for @musicFromPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefondan musiqa yuklash'**
  String get musicFromPhone;

  /// No description provided for @trackFromPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefoningizdan'**
  String get trackFromPhone;

  /// No description provided for @musicOnline.
  ///
  /// In uz, this message translates to:
  /// **'Internetdan'**
  String get musicOnline;

  /// No description provided for @noMusic.
  ///
  /// In uz, this message translates to:
  /// **'Musiqasiz'**
  String get noMusic;

  /// No description provided for @noMusicHint.
  ///
  /// In uz, this message translates to:
  /// **'Ovozsiz video'**
  String get noMusicHint;

  /// No description provided for @animation.
  ///
  /// In uz, this message translates to:
  /// **'Animatsiya'**
  String get animation;

  /// No description provided for @animationAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi'**
  String get animationAll;

  /// No description provided for @animationForAll.
  ///
  /// In uz, this message translates to:
  /// **'Barcha rasmlar uchun'**
  String get animationForAll;

  /// No description provided for @animationBetween.
  ///
  /// In uz, this message translates to:
  /// **'{from}-rasmdan {to}-rasmga oʻtish'**
  String animationBetween(int from, int to);

  /// No description provided for @animationDissolve.
  ///
  /// In uz, this message translates to:
  /// **'Silliq'**
  String get animationDissolve;

  /// No description provided for @animationZoom.
  ///
  /// In uz, this message translates to:
  /// **'Yaqinlashish'**
  String get animationZoom;

  /// No description provided for @animationPush.
  ///
  /// In uz, this message translates to:
  /// **'Surilish'**
  String get animationPush;

  /// No description provided for @animationFlip.
  ///
  /// In uz, this message translates to:
  /// **'Varaqlash'**
  String get animationFlip;

  /// No description provided for @animationCircle.
  ///
  /// In uz, this message translates to:
  /// **'Doira'**
  String get animationCircle;

  /// No description provided for @animationPolaroid.
  ///
  /// In uz, this message translates to:
  /// **'Polaroid'**
  String get animationPolaroid;

  /// No description provided for @filter.
  ///
  /// In uz, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @frame.
  ///
  /// In uz, this message translates to:
  /// **'Ramka'**
  String get frame;

  /// No description provided for @brightness.
  ///
  /// In uz, this message translates to:
  /// **'Yorugʻlik'**
  String get brightness;

  /// No description provided for @filterOriginal.
  ///
  /// In uz, this message translates to:
  /// **'Asl'**
  String get filterOriginal;

  /// No description provided for @filterBright.
  ///
  /// In uz, this message translates to:
  /// **'Yorqin'**
  String get filterBright;

  /// No description provided for @filterDark.
  ///
  /// In uz, this message translates to:
  /// **'Qorongʻi'**
  String get filterDark;

  /// No description provided for @filterWarm.
  ///
  /// In uz, this message translates to:
  /// **'Iliq'**
  String get filterWarm;

  /// No description provided for @filterCool.
  ///
  /// In uz, this message translates to:
  /// **'Sovuq'**
  String get filterCool;

  /// No description provided for @filterVivid.
  ///
  /// In uz, this message translates to:
  /// **'Toʻyingan'**
  String get filterVivid;

  /// No description provided for @filterSoft.
  ///
  /// In uz, this message translates to:
  /// **'Mayin'**
  String get filterSoft;

  /// No description provided for @filterRetro.
  ///
  /// In uz, this message translates to:
  /// **'Retro'**
  String get filterRetro;

  /// No description provided for @filterMono.
  ///
  /// In uz, this message translates to:
  /// **'Oq-qora'**
  String get filterMono;

  /// No description provided for @filterNoir.
  ///
  /// In uz, this message translates to:
  /// **'Nuar'**
  String get filterNoir;

  /// No description provided for @filterSepia.
  ///
  /// In uz, this message translates to:
  /// **'Sepiya'**
  String get filterSepia;

  /// No description provided for @frameNone.
  ///
  /// In uz, this message translates to:
  /// **'Ramkasiz'**
  String get frameNone;

  /// No description provided for @framePlayer.
  ///
  /// In uz, this message translates to:
  /// **'Pleyer'**
  String get framePlayer;

  /// No description provided for @frameHearts.
  ///
  /// In uz, this message translates to:
  /// **'Yurakchalar'**
  String get frameHearts;

  /// No description provided for @frameWood.
  ///
  /// In uz, this message translates to:
  /// **'Yogʻoch'**
  String get frameWood;

  /// No description provided for @frameGold.
  ///
  /// In uz, this message translates to:
  /// **'Oltin'**
  String get frameGold;

  /// No description provided for @frameWhite.
  ///
  /// In uz, this message translates to:
  /// **'Oq'**
  String get frameWhite;

  /// No description provided for @frameFlowers.
  ///
  /// In uz, this message translates to:
  /// **'Gulli'**
  String get frameFlowers;

  /// No description provided for @frameConfetti.
  ///
  /// In uz, this message translates to:
  /// **'Konfetti'**
  String get frameConfetti;

  /// No description provided for @frameFilm.
  ///
  /// In uz, this message translates to:
  /// **'Kinolenta'**
  String get frameFilm;

  /// No description provided for @frameNeon.
  ///
  /// In uz, this message translates to:
  /// **'Neon'**
  String get frameNeon;

  /// No description provided for @movePhotoHint.
  ///
  /// In uz, this message translates to:
  /// **'Rasmni barmoq bilan surib joylang'**
  String get movePhotoHint;

  /// No description provided for @musicRepeats.
  ///
  /// In uz, this message translates to:
  /// **'{length} · video oxirigacha takrorlanadi'**
  String musicRepeats(String length);

  /// No description provided for @animationCalm.
  ///
  /// In uz, this message translates to:
  /// **'Sokin'**
  String get animationCalm;

  /// No description provided for @animationLively.
  ///
  /// In uz, this message translates to:
  /// **'Jonli'**
  String get animationLively;

  /// No description provided for @animationBlur.
  ///
  /// In uz, this message translates to:
  /// **'Xiralash'**
  String get animationBlur;

  /// No description provided for @animationLight.
  ///
  /// In uz, this message translates to:
  /// **'Nur'**
  String get animationLight;

  /// No description provided for @animationHeart.
  ///
  /// In uz, this message translates to:
  /// **'Yurak'**
  String get animationHeart;

  /// No description provided for @animationStar.
  ///
  /// In uz, this message translates to:
  /// **'Yulduz'**
  String get animationStar;

  /// No description provided for @animationPendulum.
  ///
  /// In uz, this message translates to:
  /// **'Soat bongi'**
  String get animationPendulum;

  /// No description provided for @animationCube.
  ///
  /// In uz, this message translates to:
  /// **'Kub'**
  String get animationCube;

  /// No description provided for @animationClock.
  ///
  /// In uz, this message translates to:
  /// **'Soat mili'**
  String get animationClock;

  /// No description provided for @animationSpin.
  ///
  /// In uz, this message translates to:
  /// **'Aylanish'**
  String get animationSpin;

  /// No description provided for @animationWhip.
  ///
  /// In uz, this message translates to:
  /// **'Tezkor'**
  String get animationWhip;

  /// No description provided for @animationGlitch.
  ///
  /// In uz, this message translates to:
  /// **'Glitch'**
  String get animationGlitch;

  /// No description provided for @text.
  ///
  /// In uz, this message translates to:
  /// **'Matn'**
  String get text;

  /// No description provided for @icon.
  ///
  /// In uz, this message translates to:
  /// **'Belgi'**
  String get icon;

  /// No description provided for @textAndIcon.
  ///
  /// In uz, this message translates to:
  /// **'Matn va belgi'**
  String get textAndIcon;

  /// No description provided for @addText.
  ///
  /// In uz, this message translates to:
  /// **'Matn qoʻshish'**
  String get addText;

  /// No description provided for @addIcon.
  ///
  /// In uz, this message translates to:
  /// **'Belgi qoʻshish'**
  String get addIcon;

  /// No description provided for @resizeAndTurn.
  ///
  /// In uz, this message translates to:
  /// **'Kattalashtirish va burish'**
  String get resizeAndTurn;

  /// No description provided for @editText.
  ///
  /// In uz, this message translates to:
  /// **'Matnni oʻzgartirish'**
  String get editText;

  /// No description provided for @textFieldHint.
  ///
  /// In uz, this message translates to:
  /// **'Matn yozing'**
  String get textFieldHint;

  /// No description provided for @textColor.
  ///
  /// In uz, this message translates to:
  /// **'{count}-rang'**
  String textColor(int count);

  /// No description provided for @fontPlain.
  ///
  /// In uz, this message translates to:
  /// **'Oddiy'**
  String get fontPlain;

  /// No description provided for @fontClassic.
  ///
  /// In uz, this message translates to:
  /// **'Klassik'**
  String get fontClassic;

  /// No description provided for @fontFestive.
  ///
  /// In uz, this message translates to:
  /// **'Bayram'**
  String get fontFestive;

  /// No description provided for @fontHandwriting.
  ///
  /// In uz, this message translates to:
  /// **'Qoʻlyozma'**
  String get fontHandwriting;

  /// No description provided for @chooseIcon.
  ///
  /// In uz, this message translates to:
  /// **'Belgi tanlang'**
  String get chooseIcon;

  /// No description provided for @leaveTitle.
  ///
  /// In uz, this message translates to:
  /// **'Haqiqatan ham chiqmoqchimisiz?'**
  String get leaveTitle;

  /// No description provided for @leaveText.
  ///
  /// In uz, this message translates to:
  /// **'Saqlanmagan rasm va videolaringiz bor.'**
  String get leaveText;

  /// No description provided for @leave.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get leave;

  /// No description provided for @stay.
  ///
  /// In uz, this message translates to:
  /// **'Qolish'**
  String get stay;

  /// No description provided for @exportTitle.
  ///
  /// In uz, this message translates to:
  /// **'Video tayyorlanmoqda'**
  String get exportTitle;

  /// No description provided for @exportText.
  ///
  /// In uz, this message translates to:
  /// **'Tugaguncha ilovani yopmang.'**
  String get exportText;

  /// No description provided for @exportProgress.
  ///
  /// In uz, this message translates to:
  /// **'Tayyorlanish jarayoni'**
  String get exportProgress;

  /// No description provided for @failedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Video saqlanmadi'**
  String get failedTitle;

  /// No description provided for @tryAgain.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get tryAgain;

  /// No description provided for @backToEdit.
  ///
  /// In uz, this message translates to:
  /// **'Tahrirlashga qaytish'**
  String get backToEdit;

  /// No description provided for @savedToGallery.
  ///
  /// In uz, this message translates to:
  /// **'Galereyaga saqlandi'**
  String get savedToGallery;

  /// No description provided for @myVideos.
  ///
  /// In uz, this message translates to:
  /// **'Videolarim'**
  String get myVideos;

  /// No description provided for @videosEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hali video yoʻq'**
  String get videosEmptyTitle;

  /// No description provided for @videosEmptyText.
  ///
  /// In uz, this message translates to:
  /// **'Ilovada tayyorlagan videolaringiz shu yerda turadi.'**
  String get videosEmptyText;

  /// No description provided for @videosSummary.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta video · {size} MB'**
  String videosSummary(int count, int size);

  /// No description provided for @deleteVideoTitle.
  ///
  /// In uz, this message translates to:
  /// **'Videoni oʻchirasizmi?'**
  String get deleteVideoTitle;

  /// No description provided for @deleteVideoText.
  ///
  /// In uz, this message translates to:
  /// **'U ilovadan butunlay oʻchadi. Galereyadagi nusxasi qoladi.'**
  String get deleteVideoText;

  /// No description provided for @keep.
  ///
  /// In uz, this message translates to:
  /// **'Qoldirish'**
  String get keep;

  /// No description provided for @videoUnplayable.
  ///
  /// In uz, this message translates to:
  /// **'Bu videoni ochib boʻlmadi.'**
  String get videoUnplayable;

  /// No description provided for @profile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @language.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In uz, this message translates to:
  /// **'Telefon tili'**
  String get languageSystem;

  /// No description provided for @privacyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Rasmlaringiz faqat sizda'**
  String get privacyTitle;

  /// No description provided for @privacyText.
  ///
  /// In uz, this message translates to:
  /// **'Rasm va videolar telefoningizda qoladi, hech qayerga yuklanmaydi.'**
  String get privacyText;

  /// No description provided for @licenses.
  ///
  /// In uz, this message translates to:
  /// **'Litsenziyalar'**
  String get licenses;

  /// No description provided for @failureStorage.
  ///
  /// In uz, this message translates to:
  /// **'Telefon xotirasida joy yetmadi. Joy boʻshatib, qayta urinib koʻring.'**
  String get failureStorage;

  /// No description provided for @failureGallery.
  ///
  /// In uz, this message translates to:
  /// **'Galereyaga saqlashga ruxsat berilmadi. Sozlamalardan ruxsat berib, qayta urinib koʻring.'**
  String get failureGallery;

  /// No description provided for @failurePhotos.
  ///
  /// In uz, this message translates to:
  /// **'Rasmlarni ochib boʻlmadi. Qayta urinib koʻring.'**
  String get failurePhotos;

  /// No description provided for @failureTooManyPhotos.
  ///
  /// In uz, this message translates to:
  /// **'Bitta videoga {count} tagacha rasm qoʻshish mumkin.'**
  String failureTooManyPhotos(int count);

  /// No description provided for @failureAudio.
  ///
  /// In uz, this message translates to:
  /// **'Bu faylni ochib boʻlmadi. Boshqa musiqa tanlang.'**
  String get failureAudio;

  /// No description provided for @failureInternet.
  ///
  /// In uz, this message translates to:
  /// **'Internetga ulanib boʻlmadi. Aloqani tekshirib, qayta urinib koʻring.'**
  String get failureInternet;

  /// No description provided for @internetGone.
  ///
  /// In uz, this message translates to:
  /// **'Internet uzildi'**
  String get internetGone;

  /// No description provided for @internetGoneText.
  ///
  /// In uz, this message translates to:
  /// **'Video yasashda davom eting. Aloqa tiklansa, musiqa oʻzi yuklanadi.'**
  String get internetGoneText;

  /// No description provided for @internetBack.
  ///
  /// In uz, this message translates to:
  /// **'Internet qaytdi'**
  String get internetBack;

  /// No description provided for @internetBackText.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi odatdagidek ishlayapti.'**
  String get internetBackText;

  /// No description provided for @failureUnexpected.
  ///
  /// In uz, this message translates to:
  /// **'Kutilmagan xato yuz berdi. Qayta urinib koʻring.'**
  String get failureUnexpected;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
