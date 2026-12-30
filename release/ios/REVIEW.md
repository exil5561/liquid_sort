# Liquid Sort Puzzle · iOS ön kontrolü

**Yapı 5 açılıştan sonra çöktüğü için reddedildi.** Apple’ın mesajı kesin nedeni belirtmiyor. Varsa inceleme ekindeki çökme kaydını yapı 5’in sembolleriyle inceleyin. [Codemagic](https://codemagic.io/apps) son TestFlight numarasını bir artırır. [Apple sürüm sayfasında](https://appstoreconnect.apple.com/apps/6797199854/distribution/ios/version/inflight) cihazda doğrulanan yeni yapıyı seçin.

## Açılış ve erişilebilirlik

- Yeni TestFlight yapısını gerçek cihazda ana ekrandan birkaç kez başlatın. Her denemeden önce uygulamayı tamamen kapatın. Mümkünse ProMotion özellikli bir iPhone’da hem temiz kurulumu hem de kayıtlı oyunun üzerine güncellemeyi deneyin.
- İlk açılışta menü görünmeli. Motor hatası ekranı, takılı kalan açılış görseli veya beklenmeyen geçici oturum uyarısı görülürse cihaz kaydını inceleyin. Geçici oturumda ilerleme diske yazılmaz ve reklamlar başlatılmaz.
- VoiceOver ile desenleri açıp kapatın. İki görünümde de tüp numarası, doluluk ve görünen renkler üstten alta okunmalı. Gizli katmanların renkleri açıklanmamalı.

## Yayın öncesi

1. İmzalı arşivi ve build numarasını doğrulayın. Gerçek iPhone ve iPad üzerinde çevrimdışı açılış, intro, ses, arka plana geçiş, kayıtlar, gölgelendirici ve reklam akışlarını sınayın. Reklam denemelerinde Google test birimlerini kullanın. Son mağaza yapısını Apple'da seçin.
2. Destek e-postalarının saklanma koşullarını ve üçüncü tarafların veri koruma taahhütlerini doğrulayın. [Güncel metni](privacy/index.html) yayımladıktan sonra [canlı sayfayı](https://taslaktech.com/liquid_sort_puzzle/privacy/) kontrol edin. App Privacy beyanını [Google veri açıklamaları](https://developers.google.com/admob/ios/privacy/data-disclosure) ve arşivin Privacy Report çıktısıyla karşılaştırın. UMP izin mesajlarını ve izni geri alma akışını gerçek cihazda sınayın.
3. [Mağaza metinleri](metadata/en-CA) ve 16 ekranın kayıt ve sırasını doğrulayın. [İnceleme notları](metadata/review_information/notes.txt) reklam akışlarını açıklar. Header ve Search Results görselleri ayrı vitrin dosyalarıdır. Otomasyon bunları yüklemez. Yaş soruları, destek iletişimi, hedef bölgeler ve varsa Çin ana karası için istenen beyanları kontrol edin.
4. [app-ads.txt](https://taslaktech.com/app-ads.txt) yayıncı kimliğini içeriyor. Yayından sonra [AdMob kaydını](https://admob.google.com/v2/apps/3799274936/adunits/list) Apple 6797199854 ile eşleştirip [doğrulamayı](https://support.google.com/admob/answer/9675354/app-ads-txt-faq) tamamlayın.

## Denetim

Flutter 3.41.6 analizinde sorun bulunmadı, 80 test geçti. Swift sözdizimi ve Info.plist denetlendi. Bu kontroller iOS derlemesini ve gerçek cihaz testini kapsamıyor. en-CA metadata denetimi ve bağlantı kontrolü temiz. iOS uygulama kimliği `com.taslaktech.games.liquidsort`. Runner gizlilik dosyası Xcode kaynaklarında, UserDefaults gerekçesi CA92.1. [Apple inceleme kuralları](https://developer.apple.com/app-store/review/guidelines/) ve [gerekli nedenler](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitypereasons) başvuru kaynaklarıdır.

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
