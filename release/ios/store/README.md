# Liquid Sort Puzzle · Apple görselleri

`Liquid-Sort-Puzzle-Apple-EN.zip` içindeki 19 PNG, İngilizce mağaza sayfası için hazırlandı. ZIP'i açtıktan sonra ilgili PNG'leri ayrı ayrı seçin. App Store Connect'e yükleme yapılmadı.

| App Store Connect alanı | Klasör | Piksel | Adet |
| --- | --- | --- | --- |
| iPhone 6,9 inç | iPhone | 1320 × 2868 | 8 |
| iPad 13 inç | iPad | 2064 × 2752 | 8 |
| Header | Header | 3840 × 1646 | 1 |
| Search Results | Search-Results | 1920 × 1280 | 1 |
| Universal | Universal | 5244 × 2950 | 1 |

Ekran görüntüleri için 01–08 sırasını kullanın. İlk karede paylaşılan intro görseliyle oyunun 193. bölümü birlikte yer alıyor. Header ve Search Results için ayrı görseller önerilir. Universal, bu iki alana tek bir ortak görsel vermek isterseniz kullanabileceğiniz alternatiftir. Yayından önce Apple’ın Preview görünümünde cihaz kırpmalarını kontrol edin.

`Intro-iPhone.png` ve `Intro-iPad.png` intro görselinin cihaz içinde yer aldığı alternatif tasarımlardır. Oynanışı da gösteren birinci kareler mağaza için önceliklidir. Alternatifler ve JPG önizlemeler yükleme ZIP'inin dışındadır.

Oynanış görüntüleri projenin Flutter ekranlarından, gerçek bölüm çözümleri ve geçici test ilerlemesiyle üretildi. Fiziksel cihaz çekimi değildir. Cihaz çerçeveleri ve durum çubukları Hexa Bloom tasarımından uyarlanan grafik katmanlardır. Başlıklarda Fredoka 700 kullanıldı. Vitrin çizimleri ve arka plan oyunun karakteri ve intro tasarımı referans alınarak ImageGen ile üretildi ve hedef boyutlara ölçeklendi.

## Tekrar üretme

Proje kökünde Flutter, Node.js, Chrome ve npm ile PowerShell üzerinden çalıştırın.

```powershell
foreach ($device in 'iphone','ipad') {
  flutter test --no-pub tool/apple_store_test.dart --dart-define=DEVICE=$device
  if ($LASTEXITCODE) { throw "Capture failed for $device" }
}
Push-Location release/ios/store/source
npm ci
node export.cjs
Pop-Location
```

[Apple ekran ölçüleri](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) · [Apple vitrin görselleri](https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications)
