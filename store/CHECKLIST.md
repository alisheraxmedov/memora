# Memora: doʻkonga chiqarish roʻyxati

Doʻkon talablari rasmiy sahifalardan 2026-12-24 kuni oʻqilgan. Yuborishdan oldin konsolda yana tekshiring.

## Tayyor
- Ilova nomi va tavsiflari: `store/google-play/`, `store/rustore/ru-RU.md`.
- Maxfiylik siyosati matni (en, ru, uz): `store/privacy-policy/`.
- Play Console savollariga taklif javoblar: `store/google-play/console-answers.md`.
- Ikonka: `assets/images/play-store-512.png` (512x512, shaffofliksiz, 133 KB). Ikkala doʻkonga mos.
- Android paketi `uz.memora.app`, versiya 1.0.0+1. Target API 36 (Flutter standart qiymati), Play talabi 36+.
- `android/key.properties` joyida.

## Siz qilishingiz kerak
1. **Kalit fayli.** `android/app/upload-keystore.jks` yoʻq. Uni shu joyga qoʻying. Unsiz har qanday Android build "Keystore ... not found" xatosi bilan toʻxtaydi.
2. Kalit va parollarning zaxira nusxasini ikki xavfsiz joyda saqlang. Gitga qoʻshmang.
3. Siyosatdagi `CONTACT_EMAIL` va `EFFECTIVE_DATE` oʻrniga haqiqiy qiymat yozing (uchala faylda).
4. Siyosatni ochiq internet manziliga joylang (oddiy veb-sahifa, PDF emas).
5. **Siyosat ilovaning ichida ham boʻlishi kerak.** Hozir Profil sahifasida faqat qisqa matn bor, siyosat yoki havola yoʻq. Manzil tayyor boʻlgach, kodga qoʻshish kerak.
6. **Musiqa huquqlari.** Onlayn roʻyxatda Kevin MacLeod, Komiku, Rafael Krux, Bryan Teoh va muallifi yozilmagan qoʻshiqlar bor. Har birining litsenziyasi ilovada va videoda ishlatishga ruxsat berishini tekshiring va dalilini saqlang. Baʼzi litsenziyalar (masalan, CC BY) muallifni koʻrsatishni talab qiladi.
7. Musiqa manzili `r2.dev`: Cloudflare uni sinov uchun moʻljallagan va tezligini cheklaydi. Chiqarishdan oldin oʻz domeningizni ulashni oʻylab koʻring. Manzil oʻzgarsa, `musicHost` va siyosatni yangilang.
8. Skrinshotlar oling (ilovaning haqiqiy ekranlari).
9. Release buildni haqiqiy telefonda sinab koʻring.

## Build buyruqlari (keyin oʻzingiz ishga tushirasiz)
Loyiha papkasida:

- Play uchun: `flutter build appbundle --release`
  Natija: `build/app/outputs/bundle/release/app-release.aab`
- RuStore uchun: `flutter build apk --release`
  Natija: `build/app/outputs/flutter-apk/app-release.apk`

Har yangi yuklashda `pubspec.yaml` dagi `+` dan keyingi raqamni oshiring.

## Google Play
- [ ] Dasturchi akkaunti.
- [ ] AAB yuklash.
- [ ] Ikonka 512x512 PNG, 1024 KB gacha (tayyor).
- [ ] Feature graphic (katta banner) 1024x500, shaffofliksiz. Majburiy, hali yoʻq.
- [ ] Telefon skrinshotlari: 2-8 ta, JPEG yoki 24-bit PNG, tomonlari 320-3840 px, uzun tomoni qisqasidan 2.3 baravardan oshmasin.
- [ ] Maxfiylik siyosati manzili (ochiq, PDF emas) va ilova ichida.
- [ ] Data safety (maʼlumotlar xavfsizligi) formasi. Majburiy.
- [ ] Reklama, kirish, yosh reytingi, auditoriya savollari.
- [ ] Oʻzbek tili doʻkon sahifasi tillarida bor-yoʻqligini tekshiring.
- [ ] Shaxsiy akkaunt 2023-11-13 dan keyin ochilgan boʻlsa: kamida 12 ta testchi bilan 14 kun uzluksiz yopiq test.

## RuStore
- [ ] Akkaunt: jismoniy shaxs akkaunti faqat Rossiya rezidentlari uchun. Rezident boʻlmasangiz, yuridik shaxs yoki yakka tadbirkor sifatida hujjatlar bilan roʻyxatdan oʻtiladi.
- [ ] APK yuklash (osonroq). AAB tanlansa, avval imzo kaliti (PEPK zip) va yuklash sertifikati (PEM) topshiriladi.
- [ ] Ikonka 512x512, shaffofliksiz, 3 MB gacha (tayyor).
- [ ] Kamida 3 ta skrinshot, PNG/JPG, har biri 3 MB gacha.
- [ ] Rus tilidagi maxfiylik siyosati (`privacy-policy/ru.md`).
- [ ] Yosh reytingi 0+.

## Ikki doʻkon va imzo
Google Play (Play App Signing) ilovani oʻz kaliti bilan qayta imzolaydi. RuStoreʼdagi APK esa sizning yuklash kalitingiz bilan imzolanadi. Imzolar har xil boʻlgani uchun foydalanuvchi bir doʻkondagi ilovani ikkinchisidan yangilay olmaydi: avval oʻchirib, qayta oʻrnatishi kerak (ilovadagi videolar oʻchadi). Bitta imzo kerak boʻlsa, Playʼda birinchi yuklashdan oldin oʻz imzo kalitingizni berish variantini tanlang.
