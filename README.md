# Liquid Sort Puzzle

Flutter ile yazılmış orijinal bir sıvı sıralama bulmaca oyunu.

Tüplerdeki renkli sıvıları dökerek her tüpü tek renge ayır. İlerleyen seviyelerde renk karıştırma, gizli tüpler, donmuş/kilitli tüpler, ısı, portal, bomba, valf ve sıralı tamamlama gibi mekanikler devreye girer.

## Özellikler

- Kampanya: 200 seviye (çözücüyle doğrulanmış; üretmek için `dart run tool/generate_levels.dart`)
- Mekanikler: mix, hidden, frozen, locked, heated, portal, bomb, valve, moving, narrow (dar tüp)
- Undo / restart, ipucu (solver), yıldız puanlama
- Progress kaydı (`shared_preferences`)
- Ses, titreşim ve premium hissiyatlı UI (cosmic backdrop, glass tubes)
- Zorluk ayarları

## Teknoloji

- Flutter / Dart
- `flutter_riverpod` (state)
- `shared_preferences` (ilerleme)
- `audioplayers` (ses)

## Çalıştırma

```bash
flutter pub get
flutter run
```

## Proje yapısı

```
lib/
  app/                 # Tema ve MaterialApp
  core/                # Ses, dokunsal geri bildirim ve ortak bileşenler
  features/
    home/              # Splash + ana menü
    level_selection/   # Seviye seçimi
    game/              # Domain, controller, UI, animasyonlar
    progress/          # İlerleme deposu
    settings/          # Ayarlar
```

## Android release APK

```bash
flutter build apk --release
```

Çıktı: `build/app/outputs/flutter-apk/app-release.apk`

## iOS / App Store Connect

- App name: Liquid Sort Puzzle
- Bundle ID: `com.taslaktech.games.liquidsort`
- App Store Connect ID: `6797199854`
- CI: GitHub (`exil5561/liquid_sort`) + Codemagic (`codemagic.yaml` → `ios-release`)

### iOS reklamları

- [AdMob birimleri](https://admob.google.com/v2/apps/3799274936/adunits/list) yalnızca iOS’ta kullanılır. Uygulama kimliği `ios/Runner/Info.plist`, birim kimlikleri `lib/core/ads/ad_ids.dart` dosyasındadır. Android ortak eklentiyi içerir, reklam başlatıcısı ve reklam kimliği izinleri manifest birleştirmesinde kaldırılır.
- Debug ve profile Google test birimlerini kullanır. Release varsayılan olarak gerçek birimleri kullanır. TestFlight denemesi için `flutter build ipa --release --dart-define=ADMOB_TEST_ADS=true` kullanın. Mağaza arşivi için bu seçeneği kaldırın.
- Ödüllü video, bölüm sonunda altını bir kez ikiye katlar. Yetersiz bakiyede bir ipucu veya bir geri alma hakkı kazandırır. Reklam yalnızca oyuncunun seçimiyle açılır. Yeniden deneme, kural açıklamaları ve bölüm atlama reklam gerektirmez.
- Tamamlanan bölümden haritaya dönüşte kolay modda 3’ün, normal ve zor modda 5’in katlarında geçiş reklamı denenir. Sonraki bölüme doğrudan geçerken yalnızca kolay modda 5’in katlarında denenir. Reklam kapanışından itibaren iki dakika geçiş reklamı gösterilmez. Aynı sonuç ekranında ödül ikiye katlandıysa geçiş reklamı atlanır.
- [Google UMP](https://developers.google.com/admob/flutter/privacy) her açılışta izin durumunu günceller. Yalnızca `canRequestAds()` izin verdiğinde kişiselleştirilmemiş reklam istenir. Gerektiğinde Ayarlar’da gizlilik seçenekleri gösterilir. Yayın adımları için [iOS kontrol listesine](release/ios/REVIEW.md) bakın.

### App icon

Kare kaynak dosyası (iOS simgeleri üretilirken alfa kanalı kaldırılır):

`assets/images/app_icon.png`

Sonra üret:

```bash
dart run flutter_launcher_icons
```

iOS çıktıları: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

### Codemagic (bir kez)

GitHub deposunu Codemagic’e bağlayıp YAML ve webhook desteğini etkinleştirin. Takımın Apple entegrasyon adı `Codemagic`, gizli sertifika anahtarı `ios_credentials` grubunda `CERTIFICATE_PRIVATE_KEY` olmalı.

- `ios-release` iş akışı elle veya `ios-build-*` etiketiyle çalışır. Son TestFlight numarasının bir fazlasını (en az 5) seçer. Testler ve imzalama başarılıysa IPA'yı App Store Connect'e yükler. Beta incelemesi ve mağaza incelemesi kapalıdır.
- `ios-store-draft` iş akışı elle veya `ios-draft-1.0-*` etiketiyle çalışır. Yalnızca mevcut 1.0 en-CA hazırlık kaydını günceller. iPhone ve iPad ekranlarını sıra ile yükler. Önceden eklenmiş farklı görsellerde durur. Header ve Search Results görsellerini [vitrin klasöründen](release/ios/store/Liquid-Sort-Puzzle-EN) ayrıca ekleyin.
- İş akışları sürüm yayımlamaz ve seçili yapıyı değiştirmez. [Kontrol listesi](release/ios/REVIEW.md) imzalı yapının ayrıca sınanacağı adımları içerir.
