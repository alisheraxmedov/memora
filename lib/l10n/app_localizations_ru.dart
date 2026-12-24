// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get homeTitle => 'Сделайте из фотографий видео с музыкой';

  @override
  String get homeText => 'Выберите фото, добавьте музыку и анимацию.';

  @override
  String get pickPhotos => 'Выбрать фото';

  @override
  String get newVideo => 'Новое видео';

  @override
  String get videoReady => 'Видео готово';

  @override
  String get back => 'Назад';

  @override
  String get done => 'Готово';

  @override
  String get cancel => 'Отмена';

  @override
  String get share => 'Поделиться';

  @override
  String get delete => 'Удалить';

  @override
  String get play => 'Смотреть';

  @override
  String get pause => 'Пауза';

  @override
  String photosSummary(int count, int max, int seconds) {
    return '$count / $max фото · $seconds сек.';
  }

  @override
  String get reorderHint => 'Удерживайте, чтобы переместить';

  @override
  String photoNumber(int count) {
    return 'Фото $count';
  }

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get removePhoto => 'Убрать фото';

  @override
  String get makeVideo => 'Создать видео';

  @override
  String needMorePhotos(int count) {
    return 'Выберите минимум $count фото';
  }

  @override
  String get music => 'Музыка';

  @override
  String get musicFromPhone => 'Выбрать музыку с телефона';

  @override
  String get trackFromPhone => 'С вашего телефона';

  @override
  String get musicOnline => 'Из интернета';

  @override
  String get noMusic => 'Без музыки';

  @override
  String get noMusicHint => 'Видео без звука';

  @override
  String get animation => 'Анимация';

  @override
  String get animationAll => 'Все';

  @override
  String get animationForAll => 'Для всех фото';

  @override
  String animationBetween(int from, int to) {
    return 'Переход от фото $from к фото $to';
  }

  @override
  String get animationDissolve => 'Плавная';

  @override
  String get animationZoom => 'Приближение';

  @override
  String get animationPush => 'Сдвиг';

  @override
  String get animationFlip => 'Переворот';

  @override
  String get animationCircle => 'Круг';

  @override
  String get animationPolaroid => 'Полароид';

  @override
  String get filter => 'Фильтр';

  @override
  String get frame => 'Рамка';

  @override
  String get brightness => 'Яркость';

  @override
  String get filterOriginal => 'Оригинал';

  @override
  String get filterBright => 'Светлый';

  @override
  String get filterDark => 'Тёмный';

  @override
  String get filterWarm => 'Тёплый';

  @override
  String get filterCool => 'Холодный';

  @override
  String get filterVivid => 'Сочный';

  @override
  String get filterSoft => 'Мягкий';

  @override
  String get filterRetro => 'Ретро';

  @override
  String get filterMono => 'Ч/б';

  @override
  String get filterNoir => 'Нуар';

  @override
  String get filterSepia => 'Сепия';

  @override
  String get frameNone => 'Без рамки';

  @override
  String get framePlayer => 'Плеер';

  @override
  String get frameHearts => 'Сердечки';

  @override
  String get frameWood => 'Дерево';

  @override
  String get frameGold => 'Золото';

  @override
  String get frameWhite => 'Белая';

  @override
  String get frameFlowers => 'Цветы';

  @override
  String get frameConfetti => 'Конфетти';

  @override
  String get frameFilm => 'Плёнка';

  @override
  String get frameNeon => 'Неон';

  @override
  String get movePhotoHint => 'Сдвиньте фото пальцем';

  @override
  String musicRepeats(String length) {
    return '$length · повторится до конца видео';
  }

  @override
  String get animationCalm => 'Спокойные';

  @override
  String get animationLively => 'Живые';

  @override
  String get animationBlur => 'Размытие';

  @override
  String get animationLight => 'Свет';

  @override
  String get animationHeart => 'Сердце';

  @override
  String get animationStar => 'Звезда';

  @override
  String get animationPendulum => 'Маятник';

  @override
  String get animationCube => 'Куб';

  @override
  String get animationClock => 'Стрелка';

  @override
  String get animationSpin => 'Вращение';

  @override
  String get animationWhip => 'Рывок';

  @override
  String get animationGlitch => 'Глитч';

  @override
  String get text => 'Текст';

  @override
  String get icon => 'Иконка';

  @override
  String get textAndIcon => 'Текст и иконки';

  @override
  String get addText => 'Добавить текст';

  @override
  String get addIcon => 'Добавить иконку';

  @override
  String get resizeAndTurn => 'Изменить размер и повернуть';

  @override
  String get editText => 'Изменить текст';

  @override
  String get textFieldHint => 'Введите текст';

  @override
  String textColor(int count) {
    return 'Цвет $count';
  }

  @override
  String get fontPlain => 'Простой';

  @override
  String get fontClassic => 'Классика';

  @override
  String get fontFestive => 'Праздник';

  @override
  String get fontHandwriting => 'Рукопись';

  @override
  String get chooseIcon => 'Выберите иконку';

  @override
  String get leaveTitle => 'Точно хотите выйти?';

  @override
  String get leaveText => 'У вас есть несохранённые фото и видео.';

  @override
  String get leave => 'Выйти';

  @override
  String get stay => 'Остаться';

  @override
  String get exportTitle => 'Видео создаётся';

  @override
  String get exportText => 'Не закрывайте приложение до конца.';

  @override
  String get exportProgress => 'Ход создания';

  @override
  String get failedTitle => 'Видео не сохранено';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get backToEdit => 'Вернуться к редактированию';

  @override
  String get savedToGallery => 'Сохранено в галерею';

  @override
  String get myVideos => 'Мои видео';

  @override
  String get videosEmptyTitle => 'Видео пока нет';

  @override
  String get videosEmptyText => 'Здесь появятся видео, которые вы создадите.';

  @override
  String videosSummary(int count, int size) {
    return '$count видео · $size МБ';
  }

  @override
  String get deleteVideoTitle => 'Удалить видео?';

  @override
  String get deleteVideoText =>
      'Оно навсегда исчезнет из приложения. Копия в галерее останется.';

  @override
  String get keep => 'Оставить';

  @override
  String get videoUnplayable => 'Не удалось открыть это видео.';

  @override
  String get profile => 'Профиль';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Язык телефона';

  @override
  String get privacyTitle => 'Ваши фото только у вас';

  @override
  String get privacyText =>
      'Фото и видео остаются на телефоне и никуда не загружаются.';

  @override
  String get licenses => 'Лицензии';

  @override
  String get failureStorage =>
      'На телефоне не хватает места. Освободите место и попробуйте снова.';

  @override
  String get failureGallery =>
      'Нет разрешения сохранять в галерею. Разрешите это в настройках и попробуйте снова.';

  @override
  String get failurePhotos => 'Не удалось открыть фото. Попробуйте снова.';

  @override
  String failureTooManyPhotos(int count) {
    return 'В одно видео можно добавить до $count фото.';
  }

  @override
  String get failureAudio =>
      'Не удалось открыть этот файл. Выберите другую музыку.';

  @override
  String get failureInternet =>
      'Нет связи с интернетом. Проверьте подключение и попробуйте снова.';

  @override
  String get internetGone => 'Интернет пропал';

  @override
  String get internetGoneText =>
      'Продолжайте работу. Музыка загрузится, когда связь вернётся.';

  @override
  String get internetBack => 'Интернет снова есть';

  @override
  String get internetBackText => 'Всё работает как обычно.';

  @override
  String get failureUnexpected => 'Что-то пошло не так. Попробуйте снова.';
}
