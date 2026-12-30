// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Liquid Sort Puzzle';

  @override
  String get brandName => 'Liquid Sort';

  @override
  String get brandPuzzle => 'PUZZLE';

  @override
  String get splashTagline => 'Her tüpe bir renk.';

  @override
  String get back => 'Geri';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get play => 'Oyna';

  @override
  String get settings => 'Ayarlar';

  @override
  String get home => 'Ana Sayfa';

  @override
  String get levels => 'Bölümler';

  @override
  String get collection => 'Koleksiyon';

  @override
  String get achievements => 'Başarılar';

  @override
  String get continueLabel => 'Devam et';

  @override
  String get pause => 'Duraklat';

  @override
  String get close => 'Kapat';

  @override
  String get free => 'Ücretsiz';

  @override
  String get coin => 'Altın';

  @override
  String get coins => 'Altın';

  @override
  String get secondsShort => 'sn';

  @override
  String get moves => 'Hamle';

  @override
  String get best => 'En iyi';

  @override
  String get par => 'Hedef';

  @override
  String get locked => 'Kilitli';

  @override
  String get ad => 'REKLAM';

  @override
  String get watchAd => 'Reklam izle';

  @override
  String get claiming => 'Alınıyor...';

  @override
  String get homeTagline => 'Akıllı sırala, renkleri birleştir!';

  @override
  String get progressAndAchievements => 'İLERLEME & BAŞARILAR';

  @override
  String get progressTapHint => 'Dokun: istatistik ve rozetlerin';

  @override
  String get dailyReward => 'Günlük ödül';

  @override
  String get rewardReady => 'Ödül hazır';

  @override
  String get comeTomorrow => 'Yarın gel';

  @override
  String get collectionSubtitle => 'Temaları gör';

  @override
  String get premiumThemes => 'PREMIUM TEMALAR';

  @override
  String get premiumThemesBody =>
      'Klasik, Galaksi, Okyanus, Neon ve Altın Çağ temaları burada açılacak.';

  @override
  String get playCta => 'Oyna';

  @override
  String dailyClaimSnack(int coins, String hintSuffix) {
    final intl.NumberFormat coinsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String coinsString = coinsNumberFormat.format(coins);

    return '+$coinsString altın$hintSuffix';
  }

  @override
  String freeHintSuffix(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return ' + $countString ücretsiz ipucu';
  }

  @override
  String get levelMapTitle => 'Bölümler';

  @override
  String levelsCompletedProgress(int completed, int total) {
    final intl.NumberFormat completedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String completedString = completedNumberFormat.format(completed);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$completedString/$totalString bölüm tamamlandı';
  }

  @override
  String get newExperimentsBanner =>
      'YENİ DENEYLER\nPORTAL • BOMBA • VALF • REAKTÖR';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSubtitleAudio => 'Ses ve titreşim kontrolleri';

  @override
  String get settingsSubtitleVisual => 'Renkler, desenler ve animasyonlar';

  @override
  String get settingsSubtitleGeneral => 'Zorluk, dil ve oyun bilgileri';

  @override
  String get sectionAudioFeedback => 'Ses ve titreşim';

  @override
  String get soundEffects => 'Ses efektleri';

  @override
  String get soundEffectsSubtitle => 'Seçim, dökme ve başarı sesleri';

  @override
  String get backgroundMusic => 'Arka plan müziği';

  @override
  String get backgroundMusicSubtitle => 'Sakin, kozmik ortam müziği';

  @override
  String get haptics => 'Titreşim';

  @override
  String get hapticsSubtitle => 'Dokunuşlarda hafif geri bildirim';

  @override
  String get sectionVisual => 'Görünüm';

  @override
  String get neonPalette => 'Fosforlu sıvı paleti';

  @override
  String get neonPaletteSubtitle => 'Oyunda kullanılan canlı neon renkler';

  @override
  String get colorAccessibility => 'Renk erişilebilirliği';

  @override
  String get colorAccessibilitySubtitle =>
      'Sıvılara ayırt edici ince desenler ekler';

  @override
  String get reducedAnimations => 'Azaltılmış animasyon';

  @override
  String get reducedAnimationsSubtitle => 'Dökme hareketlerini hızlandırır';

  @override
  String get sectionDifficulty => 'Zorluk';

  @override
  String get offlineProgress => 'Çevrimdışı ilerleme';

  @override
  String get offlineProgressBody =>
      'Bölümlerin ve ayarların bu cihazda güvenle saklanır.';

  @override
  String settingsVersion(String version) {
    return 'Liquid Sort Puzzle  •  v$version';
  }

  @override
  String get tabAudio => 'Ses';

  @override
  String get tabVisual => 'Görsel';

  @override
  String get tabGeneral => 'Genel';

  @override
  String get language => 'Dil';

  @override
  String get languageSubtitle => 'Uygulama dilini seç';

  @override
  String get languageSystem => 'Sistem dili';

  @override
  String get languageSystemSubtitle => 'Telefon veya tablet dilini kullan';

  @override
  String get difficultyEasy => 'Kolay';

  @override
  String get difficultyNormal => 'Normal';

  @override
  String get difficultyHard => 'Zor';

  @override
  String get difficultyEasyDesc => 'Süre sınırı yok, daha az altın';

  @override
  String get difficultyNormalDesc => 'Her doğru hamle sana zaman kazandırır.';

  @override
  String get difficultyHardDesc =>
      'Daha kısa süre. Yanlış hamlede 5 saniye kaybedersin.';

  @override
  String get dailyRewardTitle => 'Günlük ödül';

  @override
  String get dailyRewardClaimBody =>
      'Her gün uğra, yedi gün boyunca daha çok altın kazan.';

  @override
  String get dailyRewardClaimedBody =>
      'Bugünkü ödülü aldın. Yarın tekrar uğra.';

  @override
  String dailyStreak(int streak) {
    final intl.NumberFormat streakNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String streakString = streakNumberFormat.format(streak);

    return '$streakString gündür üst üste oynuyorsun';
  }

  @override
  String dayChip(int day) {
    final intl.NumberFormat dayNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String dayString = dayNumberFormat.format(day);

    return '$dayString. gün';
  }

  @override
  String get plusHint => '+ipucu';

  @override
  String get claimDailyReward => 'Bugünkü ödülü al';

  @override
  String get comeAgainTomorrow => 'Yarın tekrar gel';

  @override
  String get achievementsTitle => 'Başarılar';

  @override
  String get achGreetingEmpty =>
      'Hazırsın. İlk bölümünü bitirince başarıların burada birikecek.';

  @override
  String get achGreetingFlow =>
      'Art arda doğru hamlelerle güçlü bir seri yakaladın.';

  @override
  String get achGreetingStars => 'Yıldız koleksiyonun büyüyor.';

  @override
  String get achGreetingVeteran => 'Zor bölümler bile hızını kesemiyor.';

  @override
  String get achGreetingProgress => 'Her bölümde biraz daha ustalaşıyorsun.';

  @override
  String get achGreetingStarter => 'İlk bölüm tamam. Sırada yeni rozetler var.';

  @override
  String get statLevel => 'Bölüm';

  @override
  String get statStars => 'Yıldız';

  @override
  String get statCoins => 'Altın';

  @override
  String get statFlow => 'Seri';

  @override
  String get statUnlocked => 'Açık';

  @override
  String get achievementLocked => 'Kilitli';

  @override
  String get achievementPerfectSort => 'Kusursuz Sıralama';

  @override
  String get achievementPerfectSortDesc =>
      'Yardım almadan hedef hamle sayısında veya daha az hamlede bitir.';

  @override
  String get achievementUnderPar => 'Hedefe ulaştın';

  @override
  String get achievementUnderParDesc => 'Hedef hamle sayısını aşmadan bitir.';

  @override
  String get achievementNoUndo => 'Tek seferde';

  @override
  String get achievementNoUndoDesc => 'Bir hamleyi bile geri almadan bitir.';

  @override
  String get achievementNoHint => 'İpucusuz';

  @override
  String get achievementNoHintDesc => 'İpucu kullanmadan çöz';

  @override
  String get achievementFlowMaster => 'Akış Ustası';

  @override
  String get achievementFlowMasterDesc => 'Bir bölümde Akış x5 yakala';

  @override
  String get achievementNewRecord => 'Yeni Rekor';

  @override
  String get achievementNewRecordDesc => 'Kendi hamle rekorunu geç.';

  @override
  String get achievementFirstTry => 'İlk denemede';

  @override
  String get achievementFirstTryDesc => 'Yeniden başlamadan tamamla';

  @override
  String get achievementNoExtraTube => 'Ek tüp olmadan';

  @override
  String get achievementNoExtraTubeDesc => 'Ek tüp eklemeden bitir';

  @override
  String get undo => 'Geri al';

  @override
  String get restart => 'Yeniden';

  @override
  String get hint => 'İpucu';

  @override
  String get addTube => 'Tüp ekle';

  @override
  String get perfect => 'Harika!';

  @override
  String levelCompleted(int level) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return '$levelString. bölüm tamamlandı';
  }

  @override
  String movesAndPar(int moves, int par) {
    final intl.NumberFormat movesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String movesString = movesNumberFormat.format(moves);
    final intl.NumberFormat parNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String parString = parNumberFormat.format(par);

    return '$movesString hamle  •  Hedef $parString';
  }

  @override
  String get newRecordAchievements => 'Yeni rekor';

  @override
  String get achievementsHeader => 'Başarılar';

  @override
  String assistancePenalty(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'İpucu cezası: -$amountString altın';
  }

  @override
  String get doubleReward => 'ÖDÜLÜ 2X AL';

  @override
  String get goToLevels => 'Bölümler';

  @override
  String get continueNext => 'Sonraki bölüm';

  @override
  String get backToLevelSelect => 'Bölümlere dön';

  @override
  String get bestLabel => 'En iyi';

  @override
  String get flowCombo => 'Seri';

  @override
  String get extraTube => 'Ekstra tüp';

  @override
  String get fullReward => 'Tam ödül';

  @override
  String get halfReward => 'Yarım ödül';

  @override
  String get quarterReward => 'Çeyrek ödül';

  @override
  String starRewardLabel(int stars, String tone, int percent) {
    final intl.NumberFormat starsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String starsString = starsNumberFormat.format(stars);
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$starsString★ • $tone (%$percentString)';
  }

  @override
  String get newRule => 'Yeni kural';

  @override
  String get gotItStart => 'Başlayalım';

  @override
  String get firstTimeTipOnly => 'Bu bilgi yalnızca ilk sefer gösterilir';

  @override
  String get mechanicBasicsTitle => 'NASIL OYNANIR';

  @override
  String get mechanicBasicsHeadline => 'Tüpleri seç, sıvıyı dök';

  @override
  String get mechanicBasicsBody =>
      'Bir tüpe dokunarak üstteki rengi seç. Sonra hedef tüpe dokun — aynı renk üst üste binebilir veya boş tüpe dökebilirsin.';

  @override
  String get mechanicBasicsTip =>
      'Amaç: her dolu tüp tek renkle dolsun. Boş tüpler yardımcı alandır.';

  @override
  String get mechanicBasicsCaption => 'Seç → Dök → Sırala';

  @override
  String get mechanicHiddenTitle => 'Gizli renkler';

  @override
  String get mechanicHiddenHeadline => 'Sadece en üst renk görünür';

  @override
  String get mechanicHiddenBody =>
      'Gizli tüpte yalnızca en üstteki rengi görebilirsin. Her döküşte bir sonraki renk ortaya çıkar.';

  @override
  String get mechanicHiddenTip =>
      'Üstteki rengi dökerek sıradaki katmanı keşfet.';

  @override
  String get mechanicHiddenCaption => 'Üst renk açık • alt sisli';

  @override
  String get mechanicMixTitle => 'Renk karışımları';

  @override
  String get mechanicMixHeadline => 'İki renkten yeni bir renk oluştur';

  @override
  String get mechanicMixBody =>
      'Ekrandaki tariflere bak. Örneğin kırmızı ile sarıyı birleştirerek turuncu elde edebilirsin.';

  @override
  String get mechanicMixTip =>
      'Karışım için miktarlar eşit olmalı ve hedef tüpte yer kalmalı.';

  @override
  String get mechanicMixCaption => 'Kırmızı + Sarı = Turuncu';

  @override
  String get mechanicFrozenTitle => 'Buzlu tüp';

  @override
  String get mechanicFrozenHeadline => 'Buz çözülene kadar bekle';

  @override
  String get mechanicFrozenBody =>
      'Buz çözülene kadar bu tüpten sıvı alamaz veya içine sıvı dökemezsin.';

  @override
  String get mechanicFrozenTip =>
      'Ekrandaki kar tanesini takip et. Her hamlede buzun çözülmesine bir adım daha yaklaşacaksın.';

  @override
  String get mechanicFrozenCaption => 'Hamle bekle → buz açılsın';

  @override
  String get mechanicLockedTitle => 'Kilitli tüp';

  @override
  String get mechanicLockedHeadline => 'Önce diğer tüpleri tamamla';

  @override
  String get mechanicLockedBody =>
      'Diğer tüpleri tamamladıkça kilit açılır. Açılana kadar bu tüpü kullanamazsın.';

  @override
  String get mechanicLockedTip =>
      'Önce kolay tamamlanacak tüpleri bitir, sonra kilitli alanı kullan.';

  @override
  String get mechanicLockedCaption => 'Tamamla → kilit açılsın';

  @override
  String get mechanicHeatedTitle => 'Isıtıcı';

  @override
  String get mechanicHeatedHeadline => 'Atık sıvıyı buharlaştır';

  @override
  String get mechanicHeatedBody =>
      'Isıtıcıya dökülen sıvı yok olur. Her seviyede sınırlı ısı hakkın vardır — genelde atık renkler için kullan.';

  @override
  String get mechanicHeatedTip =>
      'Isı bitince ısıtıcıya dökemezsin. Atıkları erken temizle.';

  @override
  String get mechanicHeatedCaption => 'Atık → buhar';

  @override
  String get mechanicValveTitle => 'Tek yönlü valf';

  @override
  String get mechanicValveHeadline => 'Sadece içeri dökülür';

  @override
  String get mechanicValveBody =>
      'Valf tüpüne sıvı dökebilirsin ama içinden dışarı alamazsın. Kalıcı bir depo gibidir.';

  @override
  String get mechanicValveTip =>
      'Yanlış renk koyarsan sıkışır. Valfi dikkatli doldur.';

  @override
  String get mechanicValveCaption => 'Sadece içeri';

  @override
  String get mechanicPortalTitle => 'Portallar';

  @override
  String get mechanicPortalHeadline => 'Birinden gir, diğerinden çık';

  @override
  String get mechanicPortalBody =>
      'Portal tüplerinden birine döktüğünde sıvı eş portalın içinde belirir. İki tüp birbirine bağlıdır.';

  @override
  String get mechanicPortalTip =>
      'Hedef olarak bir portalı seç — asıl dolum diğer tarafta olur.';

  @override
  String get mechanicPortalCaption => 'A girişi → B çıkışı';

  @override
  String get mechanicBombTitle => 'Bomba';

  @override
  String get mechanicBombHeadline => 'Süre dolmadan tamamla';

  @override
  String get mechanicBombBody =>
      'İşaretli tüp bir geri sayımla gelir. Sayaç bitmeden o tüpü tek renkle doldurmalısın, yoksa seviye patlar.';

  @override
  String get mechanicBombTip =>
      'Önce bomba tüpünü güvenli hale getir, sonra kalanları sırala.';

  @override
  String get mechanicBombCaption => 'Sayaç bitmeden doldur';

  @override
  String get mechanicNarrowTitle => 'Dar tüp';

  @override
  String get mechanicNarrowHeadline => 'Bu tüpe iki katman sığar';

  @override
  String get mechanicNarrowBody =>
      'Bu seviyede kısa bir yardımcı tüp var — içine en fazla 2 birim sığar. Dar alanda manevra yapmanı sağlar.';

  @override
  String get mechanicNarrowTip =>
      'Bitirmek için dar tüpün boş olması gerekir. İçine 2 birim koyunca “tamamlandı” sayılmaz; tekrar boşaltabilirsin.';

  @override
  String get mechanicNarrowCaption => 'Kapasite 2 • boş bitir';

  @override
  String get mechanicMovingTitle => 'Hareketli tüpler';

  @override
  String get mechanicMovingHeadline => 'Tüpler yer değiştirir';

  @override
  String get mechanicMovingBody =>
      'Belirli hamlelerde tahta kayar ve tüplerin sırası değişir. Aynı tüplerdir — sadece konumları oynar.';

  @override
  String get mechanicMovingTip => 'Tüplerin yerini üstteki renkten takip et.';

  @override
  String get mechanicMovingCaption => 'Her 3 hamlede kayar';

  @override
  String get mechanicBossTitle => 'Büyük sınav';

  @override
  String get mechanicBossHeadline => 'Daha sert kurallar';

  @override
  String get mechanicBossBody =>
      'Hamle sayın sınırlı. Özel kurallara dikkat ederek tüm renkleri ayır.';

  @override
  String get mechanicBossTip =>
      'Her hamleden önce bir sonraki rengi nereye dökeceğini düşün.';

  @override
  String get mechanicBossCaption => 'Limit + özel kurallar';

  @override
  String levelNumber(int level) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return 'Bölüm $levelString';
  }

  @override
  String get movesLabel => 'Hamle';

  @override
  String headerMeta(int par) {
    final intl.NumberFormat parNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String parString = parNumberFormat.format(par);

    return 'Par $parString  •  Sınırsız tekrar  •  Çevrimdışı';
  }

  @override
  String get pauseTooltip => 'Duraklat';

  @override
  String get resumeTooltip => 'Devam et';

  @override
  String get settingsTooltip => 'Ayarlar';

  @override
  String get pausedTitle => 'Kısa bir mola';

  @override
  String get pausedBody => 'Hazır olduğunda kaldığın yerden devam et.';

  @override
  String get resumeCta => 'Devam et';

  @override
  String tempoBadge(String difficulty, int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$difficulty  $secondsString sn';
  }

  @override
  String get easyRelaxed => 'KOLAY  •  RAHAT';

  @override
  String bossMovesLeft(int moves) {
    final intl.NumberFormat movesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String movesString = movesNumberFormat.format(moves);

    return '$movesString hamle kaldı';
  }

  @override
  String get hiddenLiquid => 'Gizli renk';

  @override
  String get frozenTube => 'Buzlu tüp';

  @override
  String get iceCleared => 'Buz çözüldü';

  @override
  String get lockedTube => 'Kilitli tüp';

  @override
  String get lockOpened => 'Kilit açıldı';

  @override
  String heatBurn(int remaining) {
    final intl.NumberFormat remainingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String remainingString = remainingNumberFormat.format(remaining);

    return 'FAZLALIĞI YAK • $remainingString';
  }

  @override
  String heatTube(int remaining) {
    final intl.NumberFormat remainingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String remainingString = remainingNumberFormat.format(remaining);

    return 'Isıtıcı • $remainingString';
  }

  @override
  String get portalPair => 'Portallar';

  @override
  String get oneWayValve => 'Tek yönlü valf';

  @override
  String bombCountdown(int remaining) {
    final intl.NumberFormat remainingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String remainingString = remainingNumberFormat.format(remaining);

    return 'Bomba • $remainingString';
  }

  @override
  String movingEvery(int moves) {
    final intl.NumberFormat movesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String movesString = movesNumberFormat.format(moves);

    return '$movesString hamlede bir değişim';
  }

  @override
  String get narrowTubeCap2 => 'Dar tüp • 2 katman';

  @override
  String get hiddenMix => 'Gizli karışım';

  @override
  String get portalFlow => 'PORTAL AKIŞI!';

  @override
  String get tubesShifted => 'TÜPLER YER DEĞİŞTİ!';

  @override
  String bombMovesLeft(int remaining) {
    final intl.NumberFormat remainingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String remainingString = remainingNumberFormat.format(remaining);

    return 'BOMBA: $remainingString HAMLE!';
  }

  @override
  String get iceBroken => 'Buz kırıldı! Donmuş tüp artık kullanılabilir.';

  @override
  String get lockUnlocked => 'Kilit açıldı! Yeni tüp kullanıma hazır.';

  @override
  String get tubeFrozenMsg =>
      'Bu tüp donmuş. Birkaç doğru hamle sonra çözülecek.';

  @override
  String get tubeLockedMsg => 'Bu tüp kilitli. Önce başka bir rengi tamamla.';

  @override
  String get valveOneWayMsg =>
      'Altın valf tek yönlü: içine dökebilirsin ama dışarı alamazsın.';

  @override
  String get heatExhaustedMsg => 'Isı tüpünün yakma hakkı bitti.';

  @override
  String insufficientCoins(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return 'Yetersiz altın ($costString).';
  }

  @override
  String get adFailed => 'Reklam tamamlanamadı.';

  @override
  String reopenPaid(int cost, String title) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return '-$costString altın • $title tekrar açıldı';
  }

  @override
  String reopenAd(String title) {
    return 'Reklamla açıldı • $title';
  }

  @override
  String get tipQuotaEmpty => 'Bu bölümde ipucu hakkın doldu.';

  @override
  String get rewardsNotReady => 'Ödül sistemi hazır değil.';

  @override
  String get freeHintUsed => 'Ücretsiz ipucu kullanıldı.';

  @override
  String hintCost(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return 'İpucu: -$costString altın';
  }

  @override
  String get noMovesLeft => 'Hamle kalmadı';

  @override
  String get noSolutionLeft => 'Çözüm kalmadı';

  @override
  String get deadEndHint =>
      'Bu dizilimle bölümü tamamlayamazsın. Son hamleni geri alabilir veya yeniden deneyebilirsin.';

  @override
  String get noHintAvailable => 'Şu an uygun ipucu bulunamadı.';

  @override
  String get assistHint => 'ipucu';

  @override
  String get assistUndo => 'geri al';

  @override
  String get freeHintEarned => '1 ücretsiz ipucu kazanıldı.';

  @override
  String get freeUndoEarned => '1 ücretsiz geri al kazanıldı.';

  @override
  String failureCredit(int deducted, int floor) {
    final intl.NumberFormat deductedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String deductedString = deductedNumberFormat.format(deducted);
    final intl.NumberFormat floorNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String floorString = floorNumberFormat.format(floor);

    return '−$deductedString altın • Alt sınır $floorString';
  }

  @override
  String debtLimitToast(int floor) {
    final intl.NumberFormat floorNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String floorString = floorNumberFormat.format(floor);

    return 'Borç limiti ($floorString). Tekrar için reklam izle.';
  }

  @override
  String restartCredit(int deducted) {
    final intl.NumberFormat deductedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String deductedString = deductedNumberFormat.format(deducted);

    return 'Yeniden başlattın. −$deductedString altın';
  }

  @override
  String insufficientCoinsTitle(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return 'Yetersiz altın ($costString)';
  }

  @override
  String watchAdEarnAssist(String label) {
    return 'Reklam izleyerek 1 ücretsiz $label kazanabilirsin.';
  }

  @override
  String debtLimitTitle(int floor) {
    final intl.NumberFormat floorNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String floorString = floorNumberFormat.format(floor);

    return 'Borç limiti ($floorString)';
  }

  @override
  String get debtLimitBody =>
      'Bakiyen borç sınırında. Yeniden denemek için reklam izle.';

  @override
  String get tipUnlockPaidBody =>
      'Bu kuralı ilk sefer ücretsiz gördün.\nTekrar okumak için altın harcanır.';

  @override
  String get tipUnlockAdBody =>
      'Coin\'in yetmiyor.\nReklam izleyerek bu bilgiyi ücretsiz açabilirsin.';

  @override
  String get yourBalance => 'Bakiyen: ';

  @override
  String payCost(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return '$costString öde';
  }

  @override
  String get timeUp => 'SÜRE DOLDU';

  @override
  String get bombExploded => 'BOMBA PATLADI';

  @override
  String get moveLimitReached => 'HAMLE SINIRI DOLDU';

  @override
  String failurePenaltyLine(int amount, int floor) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);
    final intl.NumberFormat floorNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String floorString = floorNumberFormat.format(floor);

    return 'Deneme başına $amountString altın düşer. Bakiyen $floorString altının altına inmez.';
  }

  @override
  String get tryEasyModeHint =>
      'İstersen Kolay modda zaman baskısını kapatabilirsin.';

  @override
  String get bombFailHint =>
      'Kırmızı sayaç bitmeden işaretli tüpü tek renkle tamamlamalısın.';

  @override
  String get bossFailHint =>
      'Bir sonraki denemede boş tüpleri nasıl kullanacağını önceden planla.';

  @override
  String get debtLimitRetryHint =>
      'Borç limitindesin — tekrar için reklam izle.';

  @override
  String get retryWithAd => 'REKLAM İZLE • TEKRAR';

  @override
  String get retryAgain => 'Yeniden dene';

  @override
  String get vaporized => 'BUHARLAŞTI!';

  @override
  String colorClearedBonus(String color) {
    return '$color SİLİNDİ  •  +4 SN';
  }

  @override
  String get newColorFormed => 'YENİ RENK OLUŞTU!';

  @override
  String colorBonusSeconds(String color) {
    return '$color  •  +6 SN';
  }

  @override
  String get legendaryFlow => 'EFSANEVİ AKIŞ!';

  @override
  String flowMultiplier(int combo) {
    final intl.NumberFormat comboNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String comboString = comboNumberFormat.format(combo);

    return 'AKIŞ x$comboString';
  }

  @override
  String get legendaryFlowLabel => 'Efsanevi Akış';

  @override
  String flowLabel(int multiplier) {
    final intl.NumberFormat multiplierNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String multiplierString = multiplierNumberFormat.format(multiplier);

    return 'Akış x$multiplierString';
  }

  @override
  String tubeSemantics(String id, int units) {
    final intl.NumberFormat unitsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String unitsString = unitsNumberFormat.format(units);

    return 'Tüp $id, $unitsString birim dolu';
  }

  @override
  String get colorRed => 'Kırmızı';

  @override
  String get colorBlue => 'Mavi';

  @override
  String get colorPurple => 'Mor';

  @override
  String get colorYellow => 'Sarı';

  @override
  String get colorGreen => 'Yeşil';

  @override
  String get colorOrange => 'Turuncu';

  @override
  String get colorPink => 'Pembe';

  @override
  String get colorCyan => 'Camgöbeği';

  @override
  String get colorLime => 'Limon';

  @override
  String get colorBrown => 'Kahverengi';

  @override
  String get skipLevelOfferBody =>
      'Bu bölüm zorluyor. Reklam izleyerek sonrakini açabilirsin.';

  @override
  String get skipLevelCta => 'REKLAM İZLE • ATLA';

  @override
  String get skipLevelNote => 'Bu bölüme sonra dönüp tamamlayabilirsin.';

  @override
  String get skipLevelUnlocked => 'Sonraki bölüm açıldı!';

  @override
  String get developerModeTitle => 'Geliştirici Modu';

  @override
  String get developerModePasswordHint => 'Şifre';

  @override
  String get developerModeUnlock => 'Aç';

  @override
  String get developerModeEnabled => 'Test için tüm bölümler açıldı.';

  @override
  String get developerModeWrongPassword => 'Yanlış şifre';

  @override
  String get developerModeActive => 'Geliştirici modu açık';

  @override
  String get developerModeDisable => 'Geliştirici modunu kapat';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get aboutUs => 'Hakkımızda';

  @override
  String get aboutStudio =>
      'TaslakTech olarak Kanada’da mobil oyunlar ve iletişim uygulamaları geliştiriyoruz.';

  @override
  String get otherProducts => 'Diğer ürünlerimiz';

  @override
  String get esimstepDescription => 'Yurt dışında internet ve arama';

  @override
  String get vonuqDescription => 'Mobil interkom';

  @override
  String get icbcDescription => 'BC ehliyet sınavına hazırlık';

  @override
  String get sendFastMailDescription => 'E-posta pazarlama otomasyonu';

  @override
  String get guidePick => 'Üstteki rengi seçmek için tüpe dokun.';

  @override
  String get guideEmpty => 'Şimdi boş tüpe dokun.';

  @override
  String get guideMatch => 'Aynı renkleri üst üste dök.';

  @override
  String get guideGoal => 'Her tüpü tek renkle doldur.';

  @override
  String get hexaDescription => 'Altıgen bulmaca';

  @override
  String get galaxy => 'Galaksi';

  @override
  String get ocean => 'Okyanus';

  @override
  String get sunset => 'Gün batımı';

  @override
  String get reportAd => 'Reklamı bildir';

  @override
  String get adPrivacyOptions => 'Reklam gizlilik seçenekleri';

  @override
  String get adPrivacyBody =>
      'İlerlemen ve ayarların cihazında saklanır. Google AdMob, kişiselleştirilmemiş reklamlar sunmak, performanslarını ölçmek ve sahtekârlığı önlemek için IP adresini, cihaz tanımlayıcılarını, reklam etkileşimlerini ve tanılama verilerini işleyebilir.';

  @override
  String get temporarySession =>
      'Kayıtlı oyunun yüklenemedi. Oynayabilirsin ancak bu oturumdaki ilerlemen kaydedilmeyecek. Tekrar denemek için oyunu kapatıp yeniden aç.';

  @override
  String get privacyBody =>
      'Oyun kişisel veri toplamaz. İlerlemen ve tercihlerin cihazında saklanır. Uygulama verilerini silerek kayıtları kaldırabilirsin.';
}
