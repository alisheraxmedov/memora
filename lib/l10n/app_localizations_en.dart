// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homeTitle => 'Turn your photos into a video with music';

  @override
  String get homeText => 'Pick photos, then add music and animation.';

  @override
  String get pickPhotos => 'Choose photos';

  @override
  String get newVideo => 'New video';

  @override
  String get videoReady => 'Video is ready';

  @override
  String get back => 'Back';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get share => 'Share';

  @override
  String get delete => 'Delete';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String photosSummary(int count, int max, int seconds) {
    return '$count / $max photos · $seconds s';
  }

  @override
  String get reorderHint => 'Hold and drag to reorder';

  @override
  String photoNumber(int count) {
    return 'Photo $count';
  }

  @override
  String get addPhoto => 'Add photos';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get makeVideo => 'Make the video';

  @override
  String needMorePhotos(int count) {
    return 'Choose at least $count photos';
  }

  @override
  String get music => 'Music';

  @override
  String get musicFromPhone => 'Choose music from the phone';

  @override
  String get trackFromPhone => 'From your phone';

  @override
  String get musicOnline => 'From the internet';

  @override
  String get noMusic => 'No music';

  @override
  String get noMusicHint => 'A silent video';

  @override
  String get animation => 'Animation';

  @override
  String get animationAll => 'All';

  @override
  String get animationForAll => 'For all photos';

  @override
  String animationBetween(int from, int to) {
    return 'From photo $from to photo $to';
  }

  @override
  String get animationDissolve => 'Smooth';

  @override
  String get animationZoom => 'Zoom';

  @override
  String get animationPush => 'Slide';

  @override
  String get animationFlip => 'Flip';

  @override
  String get animationCircle => 'Circle';

  @override
  String get animationPolaroid => 'Polaroid';

  @override
  String get filter => 'Filter';

  @override
  String get frame => 'Frame';

  @override
  String get brightness => 'Brightness';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterBright => 'Bright';

  @override
  String get filterDark => 'Dark';

  @override
  String get filterWarm => 'Warm';

  @override
  String get filterCool => 'Cool';

  @override
  String get filterVivid => 'Vivid';

  @override
  String get filterSoft => 'Soft';

  @override
  String get filterRetro => 'Retro';

  @override
  String get filterMono => 'Mono';

  @override
  String get filterNoir => 'Noir';

  @override
  String get filterSepia => 'Sepia';

  @override
  String get frameNone => 'None';

  @override
  String get framePlayer => 'Player';

  @override
  String get frameHearts => 'Hearts';

  @override
  String get frameWood => 'Wood';

  @override
  String get frameGold => 'Gold';

  @override
  String get frameWhite => 'White';

  @override
  String get frameFlowers => 'Flowers';

  @override
  String get frameConfetti => 'Confetti';

  @override
  String get frameFilm => 'Film';

  @override
  String get frameNeon => 'Neon';

  @override
  String get movePhotoHint => 'Drag the photo to place it';

  @override
  String musicRepeats(String length) {
    return '$length · repeats until the video ends';
  }

  @override
  String get animationCalm => 'Calm';

  @override
  String get animationLively => 'Lively';

  @override
  String get animationBlur => 'Blur';

  @override
  String get animationLight => 'Light';

  @override
  String get animationHeart => 'Heart';

  @override
  String get animationStar => 'Star';

  @override
  String get animationPendulum => 'Pendulum';

  @override
  String get animationCube => 'Cube';

  @override
  String get animationClock => 'Clock';

  @override
  String get animationSpin => 'Spin';

  @override
  String get animationWhip => 'Whip';

  @override
  String get animationGlitch => 'Glitch';

  @override
  String get text => 'Text';

  @override
  String get icon => 'Icon';

  @override
  String get textAndIcon => 'Text and icons';

  @override
  String get addText => 'Add text';

  @override
  String get addIcon => 'Add icon';

  @override
  String get resizeAndTurn => 'Resize and turn';

  @override
  String get editText => 'Edit text';

  @override
  String get textFieldHint => 'Type your text';

  @override
  String textColor(int count) {
    return 'Colour $count';
  }

  @override
  String get fontPlain => 'Plain';

  @override
  String get fontClassic => 'Classic';

  @override
  String get fontFestive => 'Festive';

  @override
  String get fontHandwriting => 'Handwriting';

  @override
  String get chooseIcon => 'Choose an icon';

  @override
  String get leaveTitle => 'Do you really want to leave?';

  @override
  String get leaveText => 'You have unsaved photos and videos.';

  @override
  String get leave => 'Leave';

  @override
  String get stay => 'Stay';

  @override
  String get exportTitle => 'Making your video';

  @override
  String get exportText => 'Keep the app open until it is done.';

  @override
  String get exportProgress => 'Progress';

  @override
  String get failedTitle => 'The video was not saved';

  @override
  String get tryAgain => 'Try again';

  @override
  String get backToEdit => 'Back to editing';

  @override
  String get savedToGallery => 'Saved to the gallery';

  @override
  String get myVideos => 'My videos';

  @override
  String get videosEmptyTitle => 'No videos yet';

  @override
  String get videosEmptyText => 'The videos you make will be kept here.';

  @override
  String videosSummary(int count, int size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
    );
    return '$_temp0 · $size MB';
  }

  @override
  String get deleteVideoTitle => 'Delete this video?';

  @override
  String get deleteVideoText =>
      'It will be gone from the app for good. The copy in the gallery stays.';

  @override
  String get keep => 'Keep';

  @override
  String get videoUnplayable => 'This video could not be opened.';

  @override
  String get profile => 'Profile';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get privacyTitle => 'Your photos stay with you';

  @override
  String get privacyText =>
      'Photos and videos stay on your phone. Nothing is uploaded.';

  @override
  String get licenses => 'Licences';

  @override
  String get failureStorage =>
      'The phone is out of space. Free some space and try again.';

  @override
  String get failureGallery =>
      'Saving to the gallery is not allowed. Allow it in the settings and try again.';

  @override
  String get failurePhotos => 'The photos could not be opened. Try again.';

  @override
  String failureTooManyPhotos(int count) {
    return 'One video can have up to $count photos.';
  }

  @override
  String get failureAudio =>
      'This file could not be opened. Choose other music.';

  @override
  String get failureInternet =>
      'Could not reach the internet. Check the connection and try again.';

  @override
  String get internetGone => 'No internet';

  @override
  String get internetGoneText =>
      'Keep going. Music will load when the connection is back.';

  @override
  String get internetBack => 'Back online';

  @override
  String get internetBackText => 'Everything works as usual.';

  @override
  String get failureUnexpected => 'Something went wrong. Try again.';
}
