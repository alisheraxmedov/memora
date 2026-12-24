// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get homeTitle => 'Rasmlaringizdan musiqali video yasang';

  @override
  String get homeText => 'Rasmlarni tanlang, musiqa va animatsiya qoʻshing.';

  @override
  String get pickPhotos => 'Rasmlarni tanlash';

  @override
  String get newVideo => 'Yangi video';

  @override
  String get videoReady => 'Video tayyor';

  @override
  String get back => 'Orqaga';

  @override
  String get done => 'Tayyor';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get share => 'Ulashish';

  @override
  String get delete => 'Oʻchirish';

  @override
  String get play => 'Koʻrish';

  @override
  String get pause => 'Toʻxtatish';

  @override
  String photosSummary(int count, int max, int seconds) {
    return '$count / $max rasm · $seconds soniya';
  }

  @override
  String get reorderHint => 'Tartibi uchun bosib turib suring';

  @override
  String photoNumber(int count) {
    return '$count-rasm';
  }

  @override
  String get addPhoto => 'Rasm qoʻshish';

  @override
  String get removePhoto => 'Rasmni olib tashlash';

  @override
  String get makeVideo => 'Videoni tayyorlash';

  @override
  String needMorePhotos(int count) {
    return 'Kamida $count ta rasm tanlang';
  }

  @override
  String get music => 'Musiqa';

  @override
  String get musicFromPhone => 'Telefondan musiqa yuklash';

  @override
  String get trackFromPhone => 'Telefoningizdan';

  @override
  String get musicOnline => 'Internetdan';

  @override
  String get noMusic => 'Musiqasiz';

  @override
  String get noMusicHint => 'Ovozsiz video';

  @override
  String get animation => 'Animatsiya';

  @override
  String get animationAll => 'Hammasi';

  @override
  String get animationForAll => 'Barcha rasmlar uchun';

  @override
  String animationBetween(int from, int to) {
    return '$from-rasmdan $to-rasmga oʻtish';
  }

  @override
  String get animationDissolve => 'Silliq';

  @override
  String get animationZoom => 'Yaqinlashish';

  @override
  String get animationPush => 'Surilish';

  @override
  String get animationFlip => 'Varaqlash';

  @override
  String get animationCircle => 'Doira';

  @override
  String get animationPolaroid => 'Polaroid';

  @override
  String get filter => 'Filter';

  @override
  String get frame => 'Ramka';

  @override
  String get brightness => 'Yorugʻlik';

  @override
  String get filterOriginal => 'Asl';

  @override
  String get filterBright => 'Yorqin';

  @override
  String get filterDark => 'Qorongʻi';

  @override
  String get filterWarm => 'Iliq';

  @override
  String get filterCool => 'Sovuq';

  @override
  String get filterVivid => 'Toʻyingan';

  @override
  String get filterSoft => 'Mayin';

  @override
  String get filterRetro => 'Retro';

  @override
  String get filterMono => 'Oq-qora';

  @override
  String get filterNoir => 'Nuar';

  @override
  String get filterSepia => 'Sepiya';

  @override
  String get frameNone => 'Ramkasiz';

  @override
  String get framePlayer => 'Pleyer';

  @override
  String get frameHearts => 'Yurakchalar';

  @override
  String get frameWood => 'Yogʻoch';

  @override
  String get frameGold => 'Oltin';

  @override
  String get frameWhite => 'Oq';

  @override
  String get frameFlowers => 'Gulli';

  @override
  String get frameConfetti => 'Konfetti';

  @override
  String get frameFilm => 'Kinolenta';

  @override
  String get frameNeon => 'Neon';

  @override
  String get movePhotoHint => 'Rasmni barmoq bilan surib joylang';

  @override
  String musicRepeats(String length) {
    return '$length · video oxirigacha takrorlanadi';
  }

  @override
  String get animationCalm => 'Sokin';

  @override
  String get animationLively => 'Jonli';

  @override
  String get animationBlur => 'Xiralash';

  @override
  String get animationLight => 'Nur';

  @override
  String get animationHeart => 'Yurak';

  @override
  String get animationStar => 'Yulduz';

  @override
  String get animationPendulum => 'Soat bongi';

  @override
  String get animationCube => 'Kub';

  @override
  String get animationClock => 'Soat mili';

  @override
  String get animationSpin => 'Aylanish';

  @override
  String get animationWhip => 'Tezkor';

  @override
  String get animationGlitch => 'Glitch';

  @override
  String get text => 'Matn';

  @override
  String get icon => 'Belgi';

  @override
  String get textAndIcon => 'Matn va belgi';

  @override
  String get addText => 'Matn qoʻshish';

  @override
  String get addIcon => 'Belgi qoʻshish';

  @override
  String get resizeAndTurn => 'Kattalashtirish va burish';

  @override
  String get editText => 'Matnni oʻzgartirish';

  @override
  String get textFieldHint => 'Matn yozing';

  @override
  String textColor(int count) {
    return '$count-rang';
  }

  @override
  String get fontPlain => 'Oddiy';

  @override
  String get fontClassic => 'Klassik';

  @override
  String get fontFestive => 'Bayram';

  @override
  String get fontHandwriting => 'Qoʻlyozma';

  @override
  String get chooseIcon => 'Belgi tanlang';

  @override
  String get leaveTitle => 'Haqiqatan ham chiqmoqchimisiz?';

  @override
  String get leaveText => 'Saqlanmagan rasm va videolaringiz bor.';

  @override
  String get leave => 'Chiqish';

  @override
  String get stay => 'Qolish';

  @override
  String get exportTitle => 'Video tayyorlanmoqda';

  @override
  String get exportText => 'Tugaguncha ilovani yopmang.';

  @override
  String get exportProgress => 'Tayyorlanish jarayoni';

  @override
  String get failedTitle => 'Video saqlanmadi';

  @override
  String get tryAgain => 'Qayta urinish';

  @override
  String get backToEdit => 'Tahrirlashga qaytish';

  @override
  String get savedToGallery => 'Galereyaga saqlandi';

  @override
  String get myVideos => 'Videolarim';

  @override
  String get videosEmptyTitle => 'Hali video yoʻq';

  @override
  String get videosEmptyText =>
      'Ilovada tayyorlagan videolaringiz shu yerda turadi.';

  @override
  String videosSummary(int count, int size) {
    return '$count ta video · $size MB';
  }

  @override
  String get deleteVideoTitle => 'Videoni oʻchirasizmi?';

  @override
  String get deleteVideoText =>
      'U ilovadan butunlay oʻchadi. Galereyadagi nusxasi qoladi.';

  @override
  String get keep => 'Qoldirish';

  @override
  String get videoUnplayable => 'Bu videoni ochib boʻlmadi.';

  @override
  String get profile => 'Profil';

  @override
  String get language => 'Til';

  @override
  String get languageSystem => 'Telefon tili';

  @override
  String get privacyTitle => 'Rasmlaringiz faqat sizda';

  @override
  String get privacyText =>
      'Rasm va videolar telefoningizda qoladi, hech qayerga yuklanmaydi.';

  @override
  String get licenses => 'Litsenziyalar';

  @override
  String get failureStorage =>
      'Telefon xotirasida joy yetmadi. Joy boʻshatib, qayta urinib koʻring.';

  @override
  String get failureGallery =>
      'Galereyaga saqlashga ruxsat berilmadi. Sozlamalardan ruxsat berib, qayta urinib koʻring.';

  @override
  String get failurePhotos => 'Rasmlarni ochib boʻlmadi. Qayta urinib koʻring.';

  @override
  String failureTooManyPhotos(int count) {
    return 'Bitta videoga $count tagacha rasm qoʻshish mumkin.';
  }

  @override
  String get failureAudio => 'Bu faylni ochib boʻlmadi. Boshqa musiqa tanlang.';

  @override
  String get failureInternet =>
      'Internetga ulanib boʻlmadi. Aloqani tekshirib, qayta urinib koʻring.';

  @override
  String get internetGone => 'Internet uzildi';

  @override
  String get internetGoneText =>
      'Video yasashda davom eting. Aloqa tiklansa, musiqa oʻzi yuklanadi.';

  @override
  String get internetBack => 'Internet qaytdi';

  @override
  String get internetBackText => 'Hammasi odatdagidek ishlayapti.';

  @override
  String get failureUnexpected =>
      'Kutilmagan xato yuz berdi. Qayta urinib koʻring.';
}
