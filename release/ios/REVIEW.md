# Liquid Sort Puzzle · iOS ön kontrolü

**Karar — İncelemeye gönderim için doğrulama gerekiyor.** Son görülen Apple kaydında 1.0 sürümü hazırlık aşamasında, yapı 4 seçiliydi. Yeni sürümün numarası en az 5 olmalı. [Codemagic](https://codemagic.io/apps) üzerinden gönderilen yapı işlendikten sonra [Apple sürüm sayfasında](https://appstoreconnect.apple.com/apps/6797199854/distribution/ios/version/inflight) kontrol edin.

## Yayın öncesi

1. İmzalı arşivi ve build numarasını doğrulayın. Gerçek iPhone ve iPad üzerinde çevrimdışı açılış, intro, ses, arka plana geçiş, kayıtlar, gölgelendirici ve reklam akışlarını sınayın. Reklam denemelerinde Google test birimlerini kullanın. Son mağaza yapısını Apple'da seçin.
2. [Google veri açıklamaları](https://developers.google.com/admob/ios/privacy/data-disclosure), [yayımdaki politika](https://taslaktech.com/liquid_sort_puzzle/privacy/), [yerel taslak](privacy/index.html) ve arşivin Privacy Report çıktısını karşılaştırın. App Privacy beyanını doğrulayın. UMP izin mesajlarını AdMob’da hedef bölgelere göre yapılandırıp gerçek cihazda sınayın.
3. [Mağaza metinleri](metadata/en-CA) ve 16 ekranın kayıt ve sırasını doğrulayın. [İnceleme notları](metadata/review_information/notes.txt) reklam akışlarını açıklar. Header ve Search Results görselleri ayrı vitrin dosyalarıdır. Otomasyon bunları yüklemez. Yaş soruları, destek iletişimi, hedef bölgeler ve varsa Çin ana karası için istenen beyanları kontrol edin.
4. [app-ads.txt](https://taslaktech.com/app-ads.txt) yayıncı kimliğini içeriyor. Yayından sonra [AdMob kaydını](https://admob.google.com/v2/apps/3799274936/adunits/list) Apple 6797199854 ile eşleştirip [doğrulamayı](https://support.google.com/admob/answer/9675354/app-ads-txt-faq) tamamlayın.

## Denetim

Flutter 3.41.6 analizinde sorun bulunmadı, 75 test geçti. en-CA metadata denetimi ve bağlantı kontrolü temiz. iOS uygulama kimliği `com.taslaktech.games.liquidsort`. Runner gizlilik dosyası Xcode kaynaklarında, UserDefaults gerekçesi CA92.1. [Apple inceleme kuralları](https://developer.apple.com/app-store/review/guidelines/) ve [gerekli nedenler](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitypereasons) başvuru kaynaklarıdır.

Otomatik kod taraması 0 kritik, 3 yüksek ve 4 orta uyarı verdi. İlk üç satır ayrıca doğrulama gerektiren iOS yayın adımlarıdır.

| Kimlik ve platform | Kural | Öncelik | Konum ve yapılacak işlem |
| --- | --- | --- | --- |
| iOS · Derleme | Apple 2.1 | Engelleyici | Codemagic ios-release ve App Store Connect üzerinde yeni imzalı yapı ve cihaz sonuçlarını doğrulayın. |
| iOS · Gizlilik | Apple 5.1 | Yüksek | App Privacy ve AdMob mesajlarını son arşivle karşılaştırın. Kişiselleştirilmemiş reklamlar da veri işleyebilir. |
| iOS · Reklam bildirimi | Apple 2.5.18 | Yüksek | Ayarlar içindeki bildirim ve kopyalanabilir destek adresi eklendi. Gerçek reklam sonrasında ve Mail kurulu olmayan cihazda doğrulayın. |
| GOOGLE-PAYMENTS-DONATION-LINK · Android | Payments | Yüksek | store/source/package-lock.json içindeki npm paket destek bağlantısı oyunda yer almıyor. |
| GOOGLE-DATASAFETY-MISMATCH · Android | Data Safety | Yüksek | AndroidManifest.xml ve ortak reklam SDK’sını Play beyanıyla karşılaştırın. Reklam istekleri iOS ile sınırlı. |
| ANDROID-ADVERTISING-ID · Android | Advertising ID | Yüksek | AndroidManifest.xml reklam kimliği iznini kaldırıyor. Play öncesinde son AAB manifestini doğrulayın. |
| APPLE-2.3-AGE-RATING-2026 · iOS | Apple 2.3 | Orta | App Information bölümünde reklam ve güncel yaş sorularını yanıtlayın. |
| APPLE-ACCESSIBILITY-VOICEOVER · iOS | Accessibility | Orta | game_screen.dart içindeki son bölüm arka planı dekoratif. Tüpleri VoiceOver ile sınayın. |
| APPLE-ACCESSIBILITY-HAPTICS · iOS | Accessibility | Orta | premium_navigation.dart düğmelerini titreşim tercihi açık ve kapalıyken sınayın. |
| GOOGLE-12-TESTER-RULE · Android | Play testing | Orta | Play Console'da hesap için kapalı test şartını kontrol edin. |
