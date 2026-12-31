// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Azerbaijani (`az`).
class FuzzzyInkLocalizationsAz extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsAz([String locale = 'az']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Geri';

  @override
  String get failedToCreateChat =>
      'Şəxsi əlavə etmək alınmadı. Yenidən cəhd edin.';

  @override
  String get failedToReadAcceptance => 'Qəbulu oxumaq alınmadı.';

  @override
  String get deleteChat => 'Şəxsi sil';

  @override
  String get cancel => 'Ləğv et';

  @override
  String get delete => 'Sil';

  @override
  String get copiedToTheClipboard => 'Mübadilə buferinə kopyalandı.';

  @override
  String get copy => 'Kopyala';

  @override
  String get share => 'Paylaş';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return '$personName silinsin?';
  }

  @override
  String get failedToGetAcceptance => 'Qəbulu almaq alınmadı.';

  @override
  String get errorPickingFiles => 'Faylları seçərkən xəta baş verdi.';

  @override
  String get loading => 'Yüklənir';

  @override
  String get failedToProcessFiles => 'Faylları emal etmək alınmadı';

  @override
  String get chatWithIndicatedNameAlreadyExists => 'Bu adda şəxs artıq var.';

  @override
  String get open => 'Aç';

  @override
  String get dropFilesHere => 'Faylları bura atın';

  @override
  String get basicEncryption => 'Sadə şifrələmə';

  @override
  String get customKey => 'Xüsusi açar';

  @override
  String get enterYourSecretKey => 'Gizli açarınızı daxil edin';

  @override
  String get textToEncryptDecrypt => 'Şifrələmək və ya deşifrə etmək üçün mətn';

  @override
  String get encryptText => 'Mətni şifrələ';

  @override
  String get decryptText => 'Mətni deşifrə et';

  @override
  String get result => 'Nəticə';

  @override
  String get processSelectedFiles => 'Seçilmiş faylları emal et';

  @override
  String get pleaseEnterAKey => 'Açar daxil edin';

  @override
  String get pleaseSelectFilesToProcess => 'Emal üçün fayl seçin';

  @override
  String get anUnknownErrorOccurred => 'Naməlum xəta baş verdi';

  @override
  String get textAndKeyCannotBeEmpty => 'Mətn və açar boş ola bilməz';

  @override
  String get encryptionFailed => 'Şifrələmə alınmadı';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Şifrələnmiş mətn və açar boş ola bilməz';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Deşifrə alınmadı. Açarı və ya şifrələnmiş mətni yoxlayın.';

  @override
  String get next => 'Növbəti';

  @override
  String get settings => 'Ayarlar';

  @override
  String get invalidLink => 'Bu link etibarsızdır və ya zədələnib.';

  @override
  String get alreadyConnected => 'Artıq qoşulmusunuz!';

  @override
  String get cantAcceptOwnInvitation => 'Öz dəvətinizi qəbul edə bilməzsiniz.';

  @override
  String get chatNotFoundForAcceptance =>
      'Bu qəbul göndərdiyiniz heç bir dəvətə uyğun gəlmir.';

  @override
  String get failedToProcessAcceptance => 'Bu qəbul linkini oxumaq alınmadı.';

  @override
  String get vaultUntitled => 'Adsız';

  @override
  String get vaultSave => 'Yadda saxla';

  @override
  String get vaultPasswords => 'Parollar';

  @override
  String get vaultNotes => 'Qeydlər';

  @override
  String get vaultFiles => 'Fayllar';

  @override
  String get vaultFileLabel => 'Fayl';

  @override
  String get vaultAll => 'Hamısı';

  @override
  String get vaultPasswordLabel => 'Parol';

  @override
  String get vaultNoteLabel => 'Qeyd';

  @override
  String get vaultIncorrectPassword => 'Parol yanlışdır';

  @override
  String get vaultForgotPassword =>
      'Parolu unutmusunuz? Datanız şifrələnib və bərpa edilə bilməz.';

  @override
  String get unknownError => 'Naməlum xəta';

  @override
  String get keyStrengthWeak => 'Zəif (çox qısadır)';

  @override
  String get keyStrengthModerate =>
      'Orta (rəqəm və ya hərf əlavə etməyi düşünün)';

  @override
  String get keyStrengthStrong => 'Güclü';

  @override
  String get keyStrengthGood => 'Yaxşı';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Emal edilir: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Emal alınmadı';

  @override
  String get chatUnlockTitle => 'Fuzzzy Ink kilidini açın';

  @override
  String get chatAuthIncorrectPassword => 'Parol yanlışdır';

  @override
  String get chatAuthUnlock => 'Kilidi aç';

  @override
  String get chatAuthResecuringKeys => 'Açarlarınız yenidən qorunur…';

  @override
  String get benchmarkFileEncryption => 'Faylların kilidlənmə testi (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      '64 MiB test faylını kilidləyib açır və MB/s göstərir';

  @override
  String get benchmarkResult => 'Test nəticəsi';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Şifrələmə: $encrypt MB/s · Deşifrə: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (MB/s daxil deyil)\n$device · $buildMode build';
  }

  @override
  String get close => 'Bağla';

  @override
  String get chatAuthPasswordTooWeak =>
      'Parol çox zəifdir. Hərf, rəqəm və simvollardan ibarət daha uzun parol seçin.';

  @override
  String get accessPasswordFirst => 'Əvvəlcə parol yazın.';

  @override
  String get biometricNotStrongEnough =>
      'Bu cihazda barmaq izi və ya üz ilə açma parolunuzu qorumaq üçün kifayət qədər güclü deyil. Parolunuzla açmağa davam edin.';

  @override
  String get biometricNotTurnedOn => 'Sürətli açılış aktiv edilmədi.';

  @override
  String get vaultBiometricInvalidated =>
      'Barmaq iziniz və ya üzünüz dəyişdi, ona görə sürətli açılış söndürüldü. Ayarlarda yenidən aktiv edin.';

  @override
  String get invitationAlreadyUsed => 'Bu dəvət artıq istifadə edilib.';

  @override
  String get invalidInvitation => 'Bu dəvət etibarsızdır və ya zədələnib.';

  @override
  String get invalidAcceptance => 'Bu qəbul etibarsızdır və ya zədələnib.';

  @override
  String get wrongChatBlob => 'Bu, başqa şəxsə aiddir.';

  @override
  String get corruptBlob => 'Bu, etibarlı kilidli mesaj deyil.';

  @override
  String get safetyNumberTitle => 'Təhlükəsizlik nömrəsi';

  @override
  String safetyNumberVersion(int version) {
    return 'Versiya $version. Qarşı tərəf başqa versiya görürsə və ya heç bir versiya görmürsə, müqayisədən əvvəl hər iki tətbiqi yeniləyin.';
  }

  @override
  String get wrongPasswordFile => 'Parol yanlışdır — bu fayl onunla açılmır.';

  @override
  String get fileStillArriving =>
      'Bu fayl hələ yazılır — tam gələnə qədər gözləyin, sonra yenidən cəhd edin.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Bu faylı açmaq mümkün deyil; göndərəndən onu yenidən göndərməsini xahiş edin.';

  @override
  String get basicsWrongPassword => 'Açar yanlışdır — bu mətn onunla açılmır.';

  @override
  String get forwardSecrecyTitle => 'Bir dəfə, bu cihazda açılır';

  @override
  String get forwardSecrecyNotice =>
      'Hər kilidli mesaj yalnız bir dəfə və yalnız bu cihazda açıla bilər. Tarixçəniz tətbiqdə qalır — ehtiyat nüsxə üçün arxiv ixrac edin. Yeni cihaz köhnə mesajları oxuya bilməz.';

  @override
  String get aboutEncryptionTitle => 'Şifrələmə haqqında';

  @override
  String get aboutEncryptionHistoryTitle => 'Bu cihazdakı tarixçəniz';

  @override
  String get aboutEncryptionBodyHistory =>
      'Kilidlədiyiniz və ya açdığınız hər mətn tətbiqdə saxlanılır: hər şəxs üçün ayrıca, yalnız bu cihazda olan açarla möhürlənir. Əsas parolunuz bütün açarları qoruyur: o olmadan, ya da bərpa açarınız olmadan burada saxlanılan heç nə açıla bilməz. Seyfim əsas parolla və ya öz parolu ilə açılır; ona ayrıca parol vermək ona yeni açar və yeni bərpa açarı da verir. Fayllar da eyni qaydada saxlanılır: tətbiq yalnız möhürlənmiş faylı saxlayır və onu yalnız açdığınız, yadda saxladığınız və ya paylaşdığınız an üçün açır. Yadda saxladığınız və ya paylaşdığınız fayl sizindir — o, tətbiqdən adi fayl kimi çıxır, ona görə onu digər fayllar kimi qoruyun. Tətbiq seçdiyiniz fəaliyyətsizlik müddətindən sonra, həmçinin bir müddət arxa fonda qaldıqda özünü kilidləyir. Barmaq izi və ya üz ilə açmanı aktiv etsəniz, parolunuz bu cihazda saxlanılır ki, barmaq iziniz və ya üzünüz onu aça bilsin.';

  @override
  String get aboutEncryptionWindowTitle => 'Ardıcıllıqla açın';

  @override
  String get aboutEncryptionBodyWindow =>
      'Tətbiq buraxılmış mesajlar üçün açarları saxlayır, amma limitsiz yox. Həmin şəxsdən artıq açdığınız ən yeni mesajdan 63-dən çox geridə qalan mesaj daha açıla bilməz — tətbiq onun çox köhnə olduğunu bildirir — və eyni anda 40-dan çox buraxılmış mesaj saxlanılmır. Öz göndərdiyiniz mesajları da aça bilməzsiniz; tətbiq göndərdiklərinizi məhz buna görə saxlayır.';

  @override
  String get aboutEncryptionLinksTitle => 'Mesaj linkləri';

  @override
  String get aboutEncryptionBodyLinks =>
      'Link yalnız kilidli mesajı daşıyır, # işarəsindən sonra — brauzerin heç vaxt heç bir serverə göndərmədiyi hissədə. Link heç vaxt özü-özünə heç nə açmır: tətbiq onun kimdən olduğunu göstərir və yalnız Aç düyməsinə toxunduqda açır. Qəbul linki sizi yalnız Qoşul düyməsinə toxunduqda qoşur.';

  @override
  String get aboutEncryptionErrorsTitle => 'Xətalar nə deməkdir';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Artıq açılıb”: bu mesaj əvvəl bu cihazda açılıb və ya onun birdəfəlik açarı artıq yoxdur — ondan əvvəlki 40-dan çox mesaj buraxılıb, ya da söhbət o vaxtdan bir neçə dövr irəli gedib — ona görə o, burada heç vaxt oxuna bilməz. “Etibarlı kilidli mesaj deyil”: o, zədələnib, natamamdır və ya başqa şəxsə aiddir — tətbiq bunları bir-birindən ayıra bilmir. “Çox köhnədir”: o, həmin şəxsdən artıq açdığınız ən yeni mesajdan 63-dən çox geridə qalır. “Açar yanlışdır” / “Parol yanlışdır” (Əsaslar): açar və ya parol uyğun gəlmir, ya da mətn və ya fayl zədələnib — tətbiq bunları da ayıra bilmir. Fayllar üçün: başladıqdan sonra uğursuz olan və ya ləğv edilən alma prosesi faylın birdəfəlik açarını artıq sərf edib: göndərəndən faylı yenidən göndərməsini xahiş edin.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Qoşulduğunuz hər şəxsin dörd təhlükəsizlik şəkli və 60 rəqəmli təhlükəsizlik nömrəsi var; hər ikisi iki cihazın identifikasiya açarlarından hesablanır. Zəng zamanı şəkilləri bir-birinizə deyin və ya nömrəni səslə, yaxud üzbəüz müqayisə edin: uyğun gəlirsə, qoşulduğunuz zaman heç kim aranıza girməyib. Dəvəti qəbul edən şəxs şəkilləri dəvəti göndərən şəxsdən ilk mesaj gəldikdən sonra görür. “Yoxlanılıb” bunu etdiyinizə dair sizin öz qeydinizdir — tətbiq bunu sizin yerinizə yoxlaya bilməz.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Texniki təfərrüatlar';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Mesajlar Olm double ratchet istifadə edir (vodozemac, müstəqil audit olunub) — hər mesaj üçün yeni açar; kilidli mesajı birdəfəlik edən məhz budur. Fayllar hissə-hissə XChaCha20-Poly1305 ilə möhürlənir; zədələnmiş fayl rədd edilir və diskdə heç nə qalmır. Parollar Argon2id-dən keçir. Gizli açarlarınız tətbiqin nativ nüvəsində yaşayır və heç vaxt heç yerə göndərilmir. Veb versiya yoxdur: nüvə nativ koddur.';

  @override
  String get alreadyReceived =>
      'Bu fayl artıq bu cihazda alınıb — ikinci dəfə açıla bilməz.';

  @override
  String get fileTooOld =>
      'Bu fayl açmaq üçün çox köhnədir — əvvəlcə çoxlu daha yeni mesaj açılıb.';

  @override
  String get fileCorrupt =>
      'Bu, etibarlı kilidli fayl deyil — zədələnib, natamamdır və ya başqa şəxsdəndir.';

  @override
  String get fileCancelled =>
      'Alma ləğv edildi — bu fayl indi bu cihazda açıla bilməz; göndərəndən onu yenidən göndərməsini xahiş edin.';

  @override
  String get exportChatArchiveFailed =>
      'Tarixçəni fayl kimi saxlamaq alınmadı.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Saxlanacaq tarixçə hələ yoxdur.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Əvvəlcə Fuzzzy Ink kilidini açın — kilidli olduqda tarixçəniz oxuna bilməz.';

  @override
  String get couldNotOpenFile => 'Faylı açmaq mümkün olmadı.';

  @override
  String get privacyPolicy => 'Məxfilik siyasəti';

  @override
  String get termsOfUse => 'İstifadə şərtləri';

  @override
  String get support => 'Dəstək';

  @override
  String get dataDeletion => 'Datanızın silinməsi';

  @override
  String get couldNotOpenLink => 'Linki açmaq mümkün olmadı.';

  @override
  String get biometricUnlockChats =>
      'Fuzzzy Ink kilidini açmaq üçün kimliyinizi təsdiqləyin';

  @override
  String get biometricUnlockVault =>
      'Seyfimi açmaq üçün kimliyinizi təsdiqləyin';

  @override
  String get biometricUnlockVaultTitle => 'Seyfimi aç';

  @override
  String get biometricSavePassword =>
      'Sürətli açılışı aktiv etmək üçün kimliyinizi təsdiqləyin';

  @override
  String get vaultMoveUnfinishedTitle => 'Seyfim köçürülmədi';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Seyfimi tətbiqdəki qorunan yerinə köçürmək mümkün olmadı. Heç nə silinmədi. Yenidən cəhd etmək üçün tətbiqi bağlayıb yenidən açın.';

  @override
  String get copyRefused => 'Yalnız möhürlənmiş mətn kopyalana bilər.';

  @override
  String get vaultCopyPassword => 'Parolu kopyala';

  @override
  String get saveFile => 'Yadda saxla';

  @override
  String get fileSaved => 'Yadda saxlandı.';

  @override
  String get couldNotSaveFile => 'Faylı yadda saxlamaq mümkün olmadı.';

  @override
  String get unfuzzingFile => 'Açılır…';

  @override
  String get fileNoPreview =>
      'Bu fayl tətbiqdə göstərilə bilməz. Başqa tətbiqlə açmaq üçün onu yadda saxlayın.';

  @override
  String get basicsFuzzedFilesTitle => 'Tətbiqdə saxlanılan kilidli fayllar';

  @override
  String get masterPassword => 'Əsas parol';

  @override
  String get masterPasswordPreviousData =>
      'Bu versiya əsas paroldan istifadə edir. Əvvəlki test versiyasındakı şəxslər, tarixçə və Seyfim onunla açıla bilmir, ona görə silinəcək. Yadda saxladığınız fayllar yerində qalır.';

  @override
  String get accessSetupInterrupted =>
      'Ötən dəfə quraşdırma başa çatmadı. O zaman gördüyünüz bərpa açarı işləməyəcək. Yenisini alacaqsınız.';

  @override
  String get masterPasswordFailed =>
      'Açarlarınızı yaratmaq mümkün olmadı. Yenidən cəhd edin.';

  @override
  String get recoveryKeyTitle => 'Bərpa açarı';

  @override
  String get recoveryKeySaveFailed => 'Bərpa açarı yadda saxlanmadı.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Fuzzzy Ink bərpa açarı\n\n$key\n\nƏsas parolunuzu unutsanız, bu açar yenisini təyin etməyə imkan verir. Onu cihazdan uzaqda, təhlükəsiz yerdə saxlayın. Parolunuz və ya bu bərpa açarı olmadan heç kim — hətta biz də — datanızı geri qaytara bilməz.\n';
  }

  @override
  String get recoveryKeyField => 'Bərpa açarı';

  @override
  String get recoveryKeyTypo =>
      'Bu bərpa açarında yazı xətası var. Dörd simvolluq qrupların hər birini yoxlayın.';

  @override
  String get recoveryKeyWrong => 'Bu bərpa açarı bu tətbiqi açmır.';

  @override
  String get chatUnlockErase => 'Hamısını sil və yenidən başla';

  @override
  String get eraseTitle => 'Hamısı silinsin?';

  @override
  String get eraseMessage =>
      'Şəxsləriniz, tarixçəniz, Seyfim və ayarlar bu cihazdan həmişəlik silinir. Geri qaytarmaq mümkün deyil. Yadda saxladığınız fayllar yerində qalır.';

  @override
  String get eraseConfirm => 'Hamısını sil';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink bu cihazın qorunan açar yaddaşını oxuya bilmir, ona görə kilidli qalır. Yenidən cəhd edin; təkrarlanarsa, cihazı yenidən başladın.';

  @override
  String get tryAgain => 'Yenidən cəhd et';

  @override
  String get appLockNow => 'Fuzzzy Ink-i kilidlə';

  @override
  String get autoLockSaveFailed => 'Ayar yadda saxlanmadı.';

  @override
  String get vaultRecoveryUseMasterPassword => 'Seyfimi əsas parolumla aç';

  @override
  String get vaultRecoverySubmit => 'Seyfimi aç';

  @override
  String get tabHome => 'Əsas';

  @override
  String get tabMySafe => 'Seyfim';

  @override
  String get tabSettings => 'Ayarlar';

  @override
  String get homeLockTitle => 'Kilidlə';

  @override
  String get homeLockSubtitle => 'Bir şəxs üçün';

  @override
  String get homeOpenTitle => 'Aç';

  @override
  String get homeOpenSubtitle => 'Sizə gələnlər';

  @override
  String get homePeople => 'Şəxslər';

  @override
  String homePeopleCount(int count) {
    return 'Şəxslər · $count';
  }

  @override
  String get homeAdd => 'Əlavə et';

  @override
  String get homeAddPerson => 'Şəxs əlavə et';

  @override
  String get homeNoOneYet => 'Hələ heç kim yoxdur';

  @override
  String get homeLoadError =>
      'Şəxsləri yükləmək alınmadı. Tətbiqi bağlayıb yenidən açın.';

  @override
  String get stepYouSendInvite => 'Siz dəvət göndərirsiniz';

  @override
  String get stepTheyReply => 'Onlar qəbul edir';

  @override
  String get stepInviteSent => 'Dəvət göndərildi';

  @override
  String stepNameReplies(String name) {
    return '$name qəbul edir';
  }

  @override
  String get stepLockForEachOther => 'Bir-biriniz üçün kilidləyin';

  @override
  String stepsProgress(int step, int total) {
    return 'Addım $step/$total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Addım $step/$total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Hazırdır: $step';
  }

  @override
  String stepNext(String step) {
    return 'Növbəti: $step';
  }

  @override
  String get addSendInvite => 'Dəvət göndər';

  @override
  String get addYouStart => 'Siz başlayırsınız';

  @override
  String get addGotInvite => 'Mənə dəvət gəlib';

  @override
  String get addTheyStarted => 'Onlar başlayıb';

  @override
  String get chipWaitingForReply => 'Qəbul gözlənilir';

  @override
  String get chipChecked => 'Yoxlanılıb';

  @override
  String get chipNotChecked => 'Yoxlanılmayıb';

  @override
  String get personRowWaitingLine =>
      'Sonra bir-biriniz üçün kilidləyə bilərsiniz';

  @override
  String waitNoteReply(String name) {
    return '$name qəbul etdikdən sonra bir-biriniz üçün mesaj kilidləyə bilərsiniz.';
  }

  @override
  String get waitNoteAnyWay =>
      'Dəvəti istənilən yolla, hətta açıq şəkildə göndərin. O, təhlükəsiz qalır.';

  @override
  String get linkWhy => 'Niyə?';

  @override
  String get linkHow => 'Necə?';

  @override
  String get linkMore => 'Ətraflı';

  @override
  String get linkOpensExplanation => 'İzahı açır';

  @override
  String get gotIt => 'Aydındır';

  @override
  String get infoNoResetTitle => 'Niyə sıfırlama yoxdur?';

  @override
  String get infoNoResetLine1 => 'Parolunuz heç vaxt bu telefondan çıxmır.';

  @override
  String get infoNoResetLine2 =>
      'Biz onu görə bilmirik, ona görə heç kim onu sıfırlaya bilməz.';

  @override
  String get infoNoResetLine3 => 'Bərpa açarınız yeganə ehtiyatdır.';

  @override
  String get infoRecoveryKeyTitle => 'Bərpa açarınız';

  @override
  String get infoRecoveryKeyLine1 => 'Parolu unutsanız, ehtiyatınızdır.';

  @override
  String get infoRecoveryKeyLine2 => 'O, Fuzzzy Ink-i, həm də Seyfimi açır.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Onu çap edin və ya bu telefondan kənarda saxlayın. Ona və telefonunuza sahib olan hər kəs hər şeyi aça bilər.';

  @override
  String get infoOpensOnceTitle => 'Niyə yalnız bir dəfə?';

  @override
  String get infoOpensOnceLine1 => 'Hər kilidli şeyin öz açarı var.';

  @override
  String get infoOpensOnceLine2 =>
      'Onu açmaq açarı sərf edir, istənilən telefonda.';

  @override
  String get infoOpensOnceLine3 => 'Tarixçənizdə kilidli nüsxə qalır.';

  @override
  String get infoSafeAnywhereTitle => 'Hər yerə göndərmək təhlükəsizdir';

  @override
  String get infoSafeAnywhereLine1 => 'Dəvət heç nəyi aça bilməz.';

  @override
  String get infoSafeAnywhereLine2 => 'Sizi yalnız onların qəbulu birləşdirir.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Sonra şəkilləri birlikdə yoxlayırsınız ki, bunun həqiqətən o olduğunu biləsiniz.';

  @override
  String get infoCheckNumbersTitle => 'Niyə nömrələri yoxlamalı?';

  @override
  String get infoCheckNumbersLine1 =>
      'Dəvətinizi görən hər kəs onu qəbul edə bilərdi.';

  @override
  String get infoCheckNumbersLine2 =>
      'Hər iki telefonda eyni nömrələr: heç kim aranıza girməyib.';

  @override
  String get infoFilesTitle => 'Fayllar hara gedir?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink yalnız kilidli nüsxəni saxlayır.';

  @override
  String get infoFilesLine2 =>
      'Aç onu burada göstərir. Heç nə yadda saxlanmır.';

  @override
  String get infoFilesLine3 =>
      'Yadda saxla sizə adi nüsxə verir. Bundan sonra onu qorumaq sizin işinizdir.';

  @override
  String get infoNoCopyingTitle => 'Niyə kopyalama yoxdur?';

  @override
  String get infoNoCopyingLine1 => 'Açdığınız şey Fuzzzy Ink daxilində qalır.';

  @override
  String get infoNoCopyingLine2 =>
      'Yalnız kilidli mətn kopyalana bilər. O, hər yerdə təhlükəsizdir.';

  @override
  String get infoPasswordLockingTitle => 'Parolla kilidləmə';

  @override
  String get infoPasswordLockingLine1 => 'Parolu bilən hər kəs onu aça bilər.';

  @override
  String get infoPasswordLockingLine2 =>
      'Parolu şifahi deyin. Onu heç vaxt kilidli şeylə birlikdə göndərməyin.';

  @override
  String get infoSafePasswordTitle => 'Seyfimin öz parolu';

  @override
  String get infoSafePasswordLine1 => 'Yadda saxlamalı daha bir parol.';

  @override
  String get infoSafePasswordLine2 =>
      'Unutmusunuz? Bərpa açarınız Seyfimi də açır.';

  @override
  String get tagNoCopyNoScreenshots => 'Kopya yox · skrinşot yox';

  @override
  String get tagNoCopy => 'Kopya yox';

  @override
  String get lockWhoTitle => 'Kim üçündür?';

  @override
  String get lockWithPassword => 'Parolla kilidlə';

  @override
  String get lockNoInviteNeeded => 'Dəvət lazım deyil';

  @override
  String get lockAddPersonFirst => 'Əvvəlcə şəxs əlavə edin';

  @override
  String get orDivider => 'və ya';

  @override
  String get openWhatYouGot => 'Sizə gələni açın';

  @override
  String get openPasteIt => 'Yapışdırın';

  @override
  String get openPasteItHint => 'Kilidli mətn, dəvət və ya qəbul';

  @override
  String get openLinksTip =>
      'Linklər və QR kodlar bura gəlir. Aç düyməsinə toxunana qədər heç nə açılmır.';

  @override
  String get openNothingToPaste =>
      'Yapışdırmaq üçün heç nə yoxdur. Əvvəlcə kilidli mətni kopyalayın.';

  @override
  String get openLockedWithPassword => 'Parolla kilidlənib';

  @override
  String get lockStepWho => 'Kim';

  @override
  String get lockStepWhat => 'Nə';

  @override
  String lockForName(String name) {
    return '$name üçün kilidlə';
  }

  @override
  String get lockKindMessage => 'Mesaj';

  @override
  String get lockKindFile => 'Fayl';

  @override
  String get lockWriteMessageHint => 'Mesajınızı yazın…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Onu yalnız $name aça bilər, bir dəfə.';
  }

  @override
  String get lockChooseFile => 'Faylları seçin';

  @override
  String get lockDropHint => 'Və ya kompüterdə onları bura atın';

  @override
  String get lockChangeFile => 'Dəyiş';

  @override
  String get lockPasswordLabel => 'Bunun üçün parol';

  @override
  String get lockSayPassword => 'Parolu şifahi deyin. Göndərməyin.';

  @override
  String get lockAction => 'Kilidlə';

  @override
  String get lockWriteSomethingFirst => 'Əvvəlcə nəsə yazın.';

  @override
  String get lockChooseFileFirst => 'Əvvəlcə fayl seçin.';

  @override
  String get lockPasswordNotGood => 'Yaxşı səviyyəsinə çatmalıdır.';

  @override
  String get lockFailed => 'Kilidləmək alınmadı. Yenidən cəhd edin.';

  @override
  String get lockStoppedNothingKept => 'Dayandırıldı. Heç nə saxlanmadı.';

  @override
  String get workingLocking => 'Kilidlənir';

  @override
  String get workingOpening => 'Açılır';

  @override
  String get workingStarting => 'Başlayır…';

  @override
  String get workingPause => 'Fasilə';

  @override
  String get workingGoOn => 'Davam et';

  @override
  String get workingPaused => 'Fasilədə';

  @override
  String lockedForName(String name) {
    return '$name üçün kilidləndi';
  }

  @override
  String get lockedWithPassword => 'Parolla kilidləndi';

  @override
  String get lockedNowSendIt => 'İndi göndərin.';

  @override
  String get lockedSentToShareMenu => 'Paylaşma menyusuna göndərildi.';

  @override
  String get lockedShareAgain => 'Yenidən paylaş';

  @override
  String get lockedCopyText => 'Kilidli mətni kopyala';

  @override
  String get lockedSaveFile => 'Kilidli faylı saxla';

  @override
  String get flowDone => 'Hazırdır';

  @override
  String get openChooseFile => 'Faylları seçin';

  @override
  String get openChooseFileHint => 'Bir və ya daha çox .fuzz faylı';

  @override
  String get openReading => 'Oxunur…';

  @override
  String openLinkTitle(String name) {
    return '$name tərəfindən gələn mesaj açılsın?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return '$name tərəfindən gələn fayl açılsın?';
  }

  @override
  String get openLinkLine =>
      'Bir dəfə açılır, sonra onunla tarixçənizdə qalır.';

  @override
  String get openLinkOpen => 'Aç';

  @override
  String get openLinkNotNow => 'İndi yox';

  @override
  String replyLinkTitle(String name) {
    return '$name ilə qoşulmaq istəyirsiniz?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Yalnız bu qəbulu sizə $name göndəribsə, qoşulun.';
  }

  @override
  String get replyLinkConnect => 'Qoşul';

  @override
  String get linkWaitsForSafe =>
      'Link gözləyir. Bu seyf elementindən çıxdıqda açılacaq.';

  @override
  String get fileWaitsForSafe =>
      'Fayl gözləyir. Bu seyf elementindən çıxdıqda açılacaq.';

  @override
  String openedFromName(String name) {
    return 'Göndərən: $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'İndicə · $name ilə tarixçədə saxlanıldı';
  }

  @override
  String get openedWithPassword => 'Parolla açıldı';

  @override
  String get openedNotKept => 'İndicə · saxlanmadı';

  @override
  String openedInHistoryNow(String name) {
    return 'İndi $name ilə tarixçədədir.';
  }

  @override
  String get openedSaveTip =>
      'Yadda saxla sizə adi nüsxə verir. Sonra o sizindir.';

  @override
  String get openPasswordTitle => 'Parol nədir?';

  @override
  String get openPasswordLabel => 'Parol';

  @override
  String get openPasswordWrong =>
      'Bununla açılmır. Yoxlayın və yenidən cəhd edin.';

  @override
  String get openErrorAlreadyTitle => 'Artıq açılıb';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Hər kilidli şey bir dəfə açılır. O, $name ilə tarixçədədir.';
  }

  @override
  String get openErrorNotYoursTitle => 'Şəxslərinizdən deyil';

  @override
  String get openErrorNotYoursLine => 'Əvvəlcə onlardan dəvət istəyin.';

  @override
  String get openErrorDamagedTitle => 'Bunu açmaq olmur';

  @override
  String get openErrorDamagedLine =>
      'Yarımçıq, çox köhnə və ya başqası üçün ola bilər. Onlardan onu yenidən kilidləmələrini xahiş edin.';

  @override
  String get openErrorOldTitle => 'Açmaq üçün çox köhnədir';

  @override
  String openErrorOldLine(String name) {
    return '$name adlı şəxsdən onu yenidən kilidləməsini xahiş edin.';
  }

  @override
  String get openErrorNewerTitle => 'Daha yeni Fuzzzy Ink lazımdır';

  @override
  String get openErrorNewerLine =>
      'Tətbiqi yeniləyin, sonra yenidən cəhd edin.';

  @override
  String get openErrorOwnTitle => 'Bu, öz dəvətinizdir';

  @override
  String get openErrorOwnLine => 'Onu qarşı tərəfə göndərin.';

  @override
  String get openErrorConnectedTitle => 'Artıq qoşulmusunuz';

  @override
  String openErrorConnectedLine(String name) {
    return 'Siz və $name artıq qoşulmusunuz.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Bu, Fuzzzy Ink-dən deyil';

  @override
  String get openErrorNotFuzzzyLine => 'Kilidli mətn, dəvət və ya qəbul açın.';

  @override
  String get openErrorArrivingTitle => 'Hələ gəlir';

  @override
  String get openErrorArrivingLine =>
      'Fayl tam gələnə qədər gözləyin, sonra yenidən cəhd edin.';

  @override
  String get openErrorResendTitle => 'Bu fayl açılmadı';

  @override
  String get openErrorResendLine =>
      'İndi bu telefonda açıla bilməz. Onlardan yenidən göndərmələrini xahiş edin.';

  @override
  String openErrorGoToName(String name) {
    return '$name bölməsinə keç';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Açmaq alınmadı. Yenidən cəhd edin.';

  @override
  String get shareTitleInvite => 'Dəvəti paylaş';

  @override
  String get shareTitleReply => 'Qəbulu paylaş';

  @override
  String get shareTitleMessage => 'Kilidli mesajı paylaş';

  @override
  String get shareTitleFile => 'Kilidli faylı paylaş';

  @override
  String get shareLineInvite => 'İstənilən yolla. Hətta açıq şəkildə.';

  @override
  String get shareLineReply => 'İstədiyiniz yolla.';

  @override
  String shareLineForName(String name) {
    return 'Onu yalnız $name aça bilər.';
  }

  @override
  String get shareLinePassword => 'Onlara parol lazımdır.';

  @override
  String get shareSendLink => 'Link göndər';

  @override
  String get shareSendLinkHint => 'Tətbiqdə açılır';

  @override
  String get shareShowQr => 'QR kodu göstər';

  @override
  String get shareShowQrHint => 'Onlar skan edir';

  @override
  String get shareSendFile => 'Fayl kimi göndər';

  @override
  String get shareSendFileHint => 'Kiçik fayl';

  @override
  String get shareCopyText => 'Mətn kimi kopyala';

  @override
  String get shareCopyTextHint => 'Hər yerdə kilidli qalır';

  @override
  String get shareCopiedStaysLocked => 'Kopyalandı. Kilidli qalır.';

  @override
  String get qrLabelInvite => 'Dəvətiniz';

  @override
  String get qrLabelReply => 'Qəbulunuz';

  @override
  String get qrLabelMessage => 'Kilidli mesaj';

  @override
  String qrLetNameScan(String name) {
    return 'Qoy $name bunu skan etsin.';
  }

  @override
  String get qrLetThemScan => 'Qoy onlar bunu skan etsin.';

  @override
  String get qrSafeToShowAnyone =>
      'Hər kəsə göstərmək təhlükəsizdir. Sizi yalnız onların qəbulu birləşdirir.';

  @override
  String get qrOnlyRightPerson => 'Yalnız doğru şəxsə göstərin.';

  @override
  String get historyYouLockedMessage => 'Mesaj kilidlədiniz';

  @override
  String get historyYouOpenedMessage => 'Mesaj açdınız';

  @override
  String historyYouLockedFile(String file) {
    return 'Kilidlədiniz: $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Açdınız: $file';
  }

  @override
  String get historyTapToRead => 'oxumaq üçün toxunun';

  @override
  String get historyTapToSee => 'baxmaq üçün toxunun';

  @override
  String get fileCardLocked => 'Kilidli';

  @override
  String get fileCardKeptInSafe => 'Seyfimdə kilidli saxlanılır';

  @override
  String get lockedPreviewLabel => 'Kilidli versiya · göndərmək təhlükəsizdir';

  @override
  String get confirmCopied => 'Kopyalandı';

  @override
  String get confirmHandedOver => 'Ötürüldü';

  @override
  String get safetyGridLabel => 'Təhlükəsizlik nömrələri';

  @override
  String lockoutWaitLeft(String time) {
    return 'Gözləyin: $time';
  }

  @override
  String get settingsLookAndLanguage => 'Görünüş və dil';

  @override
  String get settingsLook => 'Görünüş';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get lookLikeMyPhone => 'Telefonumdakı kimi';

  @override
  String get lookLight => 'Açıq';

  @override
  String get lookDark => 'Tünd';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Mini personajlar seyfinizi və kilidlərinizi qoruyur. Sadəcə əyləncə üçün.';

  @override
  String get fuzzzyCastOn =>
      'Fuzzzy Cast aktivdir. Mühafizəçiləriniz növbədədir.';

  @override
  String get softSounds => 'Yumşaq səslər';

  @override
  String get safeLockedTitle => 'Seyfim kilidlidir';

  @override
  String get safeLockButton => 'Seyfimi kilidlə';

  @override
  String get safeOpensWithMaster => 'Əsas parolunuzla açılır.';

  @override
  String get safeOpensWithOwn => 'Seyf parolunuzla açılır.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID ilə aç',
        'touchId': 'Touch ID ilə aç',
        'fingerprint': 'Barmaq izi ilə aç',
        'face': 'Üz ilə aç',
        'other': 'Barmaq izi və ya üz ilə aç',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Əsas paroldan istifadə et';

  @override
  String get safeUseSafePassword => 'Seyf parolundan istifadə et';

  @override
  String get safePasswordField => 'Seyf parolu';

  @override
  String get safeOpenButton => 'Seyfimi aç';

  @override
  String get safeUseRecoveryKey => 'Bərpa açarından istifadə et';

  @override
  String get safeWrongPassword => 'Düz deyil. Yenidən cəhd edin.';

  @override
  String get safeTooManyTries => 'Həddindən çox cəhd.';

  @override
  String get safeCouldNotOpen => 'Seyfimi açmaq alınmadı. Yenidən cəhd edin.';

  @override
  String get safeRecoveryTitle => 'Bərpa açarınızı yazın';

  @override
  String get safeRecoveryLine => 'Boşluqlar və böyük hərflər fərq etmir.';

  @override
  String get safeRecoveryNoKey => 'Açar yoxdur? Onda onu heç nə aça bilməz.';

  @override
  String get safeRecoveryNewPassword => 'Yeni seyf parolu';

  @override
  String get safeSearch => 'Axtar';

  @override
  String get safeAllGroups => 'Bütün qruplar';

  @override
  String get safeNewGroup => 'Yeni qrup';

  @override
  String get safeEmptyTitle => 'Hələ burada heç nə yoxdur';

  @override
  String get safeEmptyLine => 'Əlavə et düyməsinə toxunun.';

  @override
  String get safeNothingFound => 'Heç nə tapılmadı';

  @override
  String get safeTryAnotherWord => 'Başqa söz yoxlayın.';

  @override
  String get safeLoadError =>
      'Seyfimi yükləmək alınmadı. Onu kilidləyib yenidən açın.';

  @override
  String safeAutoLockTip(int minutes) {
    return '$minutes dəqiqə istifadə edilmədikdə özünü kilidləyir';
  }

  @override
  String get safeAdd => 'Əlavə et';

  @override
  String get safeAddTitle => 'Seyfimə əlavə et';

  @override
  String get safeUsername => 'İstifadəçi adı və ya e-poçt';

  @override
  String get safeWebsite => 'Veb sayt';

  @override
  String get safeNotes => 'Qeydlər';

  @override
  String get safeShowPassword => 'Parolu göstər';

  @override
  String get safeHidePassword => 'Parolu gizlət';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Kopyalandı · $seconds san sonra silinir';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Kopyalanmış parollar $seconds saniyədən sonra silinir.';
  }

  @override
  String get safeCleared => 'Silindi.';

  @override
  String get safeCopyOff => 'Kopyalama Ayarlarda söndürülüb.';

  @override
  String get safeGroup => 'Qrup';

  @override
  String get safeNoGroup => 'Qrup yoxdur';

  @override
  String get safeMove => 'Köçür';

  @override
  String get safeEdit => 'Redaktə et';

  @override
  String safeMoreFor(String title) {
    return 'Daha çox: $title';
  }

  @override
  String get safeSaveTip =>
      'Yadda saxla sizə adi nüsxə verir. Sonra o sizindir.';

  @override
  String get safeMoveToGroup => 'Qrupa köçür';

  @override
  String safeDeleteTitle(String title) {
    return '$title silinsin?';
  }

  @override
  String get safeDeleteLine =>
      'Seyfimdən həmişəlik silinir. Geri qaytarmaq olmaz.';

  @override
  String get safeDeleted => 'Seyfimdən silindi.';

  @override
  String safeMovedTo(String group) {
    return 'Köçürüldü: $group.';
  }

  @override
  String get safeMovedOut => 'Qrupdan çıxarıldı.';

  @override
  String get safeSaved => 'Seyfimdə saxlanıldı.';

  @override
  String get safeItemLoadFailed => 'Bunu açmaq alınmadı. Yenidən cəhd edin.';

  @override
  String get safeSaveFailed => 'Yadda saxlamaq alınmadı. Yenidən cəhd edin.';

  @override
  String get safeGroupName => 'Qrup adı';

  @override
  String get safeGroupHint => 'məs. Ailə';

  @override
  String get safeAddGroup => 'Qrup əlavə et';

  @override
  String get safeNewPasswordTitle => 'Yeni parol';

  @override
  String get safeNewNoteTitle => 'Yeni qeyd';

  @override
  String get safeNewFileTitle => 'Yeni fayl';

  @override
  String get safeTitle => 'Başlıq';

  @override
  String get safeTitleHintPassword => 'məs. Bank tətbiqi';

  @override
  String get safeTitleHintNote => 'məs. Pasport nömrəsi';

  @override
  String get safeTitleHintFile => 'məs. Ev sığortası';

  @override
  String get safeOptional => 'istəyə bağlı';

  @override
  String get safeNoteHint => 'Qorunmalı istənilən şey';

  @override
  String get safeChooseFile => 'Fayl seçin';

  @override
  String get safeOriginalStays => 'Orijinal fayl yerində qalır.';

  @override
  String get safeChangeFile => 'Dəyiş';

  @override
  String get safeChooseFileFirst => 'Əvvəlcə fayl seçin.';

  @override
  String get accessWelcomeLine => 'Kilidləyin. Yalnız onlar aça bilər.';

  @override
  String get accessWelcomeTag => 'Hesab yoxdur · heç nə onlayn getmir';

  @override
  String get accessStart => 'Başla';

  @override
  String get accessHowItWorks => 'Necə işləyir';

  @override
  String get accessHowAddPerson => 'Şəxs əlavə edin';

  @override
  String get accessHowLockForThem => 'Onlar üçün kilidləyin';

  @override
  String get accessHowTheyOpenOnce => 'Onlar bir dəfə açır';

  @override
  String get accessWhyOnce => 'Niyə bir dəfə?';

  @override
  String get accessHowTip =>
      'Hər şeyi bir əsas parol qoruyur. Növbəti addımda onu yaradacaqsınız.';

  @override
  String get accessContinue => 'Davam et';

  @override
  String get accessStepPassword => 'Parol';

  @override
  String get accessMakeMasterPassword => 'Əsas parol yaradın';

  @override
  String get accessTypeItAgain => 'Yenidən yazın';

  @override
  String get accessNoResetBold => 'Sıfırlama yoxdur.';

  @override
  String get accessNoResetLine =>
      'Onu və bərpa açarınızı itirsəniz, hər şey yox olur.';

  @override
  String get accessUnderstandNoAccess =>
      'Başa düşürəm: parol və açar yoxdursa, giriş yoxdur.';

  @override
  String get accessPasswordsDontMatch => 'Hələ uyğun gəlmir.';

  @override
  String get accessStrengthWeak => 'Zəif';

  @override
  String get accessStrengthFair => 'Orta';

  @override
  String get accessStrengthGood => 'Yaxşı';

  @override
  String get accessStrengthStrong => 'Güclü';

  @override
  String get accessStrengthHintEmpty => 'Məsləhət: bir neçə təsadüfi söz.';

  @override
  String get accessStrengthHintWeak => 'Daha uzun edin.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Təxmin etmək asandır. Bir neçə təsadüfi söz daha güclüdür. Yenə də istifadə edə bilərsiniz.';

  @override
  String get accessStrengthHintFair => 'Bir neçə söz də əlavə edin.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Daha güclü ola bilər. Bir neçə söz də əlavə edin. Yenə də istifadə edə bilərsiniz.';

  @override
  String get accessStrengthHintGood => 'Təxmin etmək çətindir.';

  @override
  String get accessStrengthHintStrong => 'Təxmin etmək çox çətindir.';

  @override
  String accessStrengthLabel(String level) {
    return 'Parolun gücü: $level';
  }

  @override
  String get accessShowPassword => 'Parolu göstər';

  @override
  String get accessHidePassword => 'Parolu gizlət';

  @override
  String get accessYourRecoveryKey => 'Bərpa açarınız';

  @override
  String get accessRecoverySpare => 'Parolu unutsanız, ehtiyatınızdır.';

  @override
  String get accessPrint => 'Çap et';

  @override
  String get accessSaveAsFile => 'Fayl kimi saxla';

  @override
  String get accessSaved => 'Saxlanıldı';

  @override
  String get accessKeepOffPhone =>
      'Onu bu telefondan kənarda saxlayın. Ona sahib olan hər kəs hər şeyi aça bilər.';

  @override
  String get accessKeptItSafe => 'Təhlükəsiz yerdə saxladım';

  @override
  String get accessSkipForNow => 'Hələlik ötür';

  @override
  String get accessSkipKeyTitle => 'Bərpa açarı ötürülsün?';

  @override
  String get accessSkipKeyMessage =>
      'Onsuz parolunuzu unutsanız, hər şey itir. Sonra Ayarlarda açar yarada bilərsiniz.';

  @override
  String get accessSkipKeyKeep => 'İndi saxla';

  @override
  String get accessSkipKeyAnyway => 'Yenə də ötür';

  @override
  String get accessPrintPreview => 'Çap önizləməsi';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · bərpa açarı';

  @override
  String get accessPrintLine1 =>
      'Parolunuzu unutsanız, Fuzzzy Ink-i və Seyfimi açır.';

  @override
  String get accessPrintLine2 =>
      'Bu açara və telefonunuza sahib olan hər kəs hər şeyi aça bilər. Onu telefonunuzdan uzaq saxlayın.';

  @override
  String get accessPrintLine3 =>
      'Parolunuzu və bu açarı itirsəniz, heç nə bərpa edilə bilməz.';

  @override
  String accessPrintMade(String date) {
    return 'Yaradılıb: $date. Ayarlarda yeni açar yaratsanız, bu açar işləməyəcək.';
  }

  @override
  String get accessPrintHint =>
      'Telefonunuzun paylaşma menyusu açılır. Orada Şəkillərdə saxla və ya bulud tətbiqini yox, Çap et seçin.';

  @override
  String get accessPrintHintIos =>
      'Printer seçin. Açar birbaşa ona gedir, heç bir nüsxə saxlanmır.';

  @override
  String get accessPrintHintMac =>
      'Çap pəncərəsi açılır. PDF kimi saxla yox, printerinizi seçin.';

  @override
  String get accessPrintFailed =>
      'Çap vərəqini yaratmaq mümkün olmadı. Fayl kimi saxla seçimini yoxlayın.';

  @override
  String get accessStepQuickUnlock => 'Sürətli açılış';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID ilə kilid açılsın?',
        'touchId': 'Touch ID ilə kilid açılsın?',
        'fingerprint': 'Barmaq izinizlə kilid açılsın?',
        'face': 'Üzünüzlə kilid açılsın?',
        'other': 'Barmaq izi və ya üzünüzlə kilid açılsın?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Parolunuz da həmişə işləyir.';

  @override
  String get accessBioTip => '5 dəqiqə istifadə edilmədikdə özünü kilidləyir';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID istifadə et',
        'touchId': 'Touch ID istifadə et',
        'fingerprint': 'Barmaq izi istifadə et',
        'face': 'Üz ilə açma istifadə et',
        'other': 'Barmaq izi və ya üz istifadə et',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'İndi yox';

  @override
  String get accessReadyTitle => 'Hazırsınız';

  @override
  String get accessAddFirstPerson => 'İlk şəxsinizi əlavə edin';

  @override
  String get accessLookAround => 'Əvvəlcə tanış olun';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink kilidlidir';

  @override
  String get accessWrongPassword => 'Düz deyil. Yenidən cəhd edin.';

  @override
  String get accessTooManyTries => 'Həddindən çox cəhd.';

  @override
  String get accessForgotPassword => 'Parolu unutmusunuz?';

  @override
  String get accessLinkWaiting => 'Link gözləyir. Açmaq üçün kilidi açın.';

  @override
  String get accessFileWaiting => 'Fayl gözləyir. Açmaq üçün kilidi açın.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID dəyişdi, ona görə sürətli açılış söndürüldü. Ayarlarda yenidən aktiv edin.',
        'touchId':
            'Touch ID dəyişdi, ona görə sürətli açılış söndürüldü. Ayarlarda yenidən aktiv edin.',
        'fingerprint':
            'Barmaq izləriniz dəyişdi, ona görə sürətli açılış söndürüldü. Ayarlarda yenidən aktiv edin.',
        'face':
            'Üz ilə açma məlumatınız dəyişdi, ona görə sürətli açılış söndürüldü. Ayarlarda yenidən aktiv edin.',
        'other':
            'Barmaq iziniz və ya üzünüz dəyişdi, ona görə sürətli açılış söndürüldü. Ayarlarda yenidən aktiv edin.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Yeniləmə sürətli açılışı daha təhlükəsiz etmək üçün onu söndürdü. Ayarlarda yenidən aktiv edin.';

  @override
  String get accessRecoveryKeyHeader => 'Bərpa açarı';

  @override
  String get accessTypeRecoveryKey => 'Bərpa açarınızı yazın';

  @override
  String get accessSpacesDontMatter => 'Boşluqlar və böyük hərflər fərq etmir.';

  @override
  String get accessNoKeyNothing => 'Açar yoxdur? Onda onu heç nə aça bilməz.';

  @override
  String get accessKeyTooShort =>
      'Bərpa açarı 4 simvolluq 8 qrupdan ibarətdir.';

  @override
  String get accessKeyDoesntMatch =>
      'Bu açar uyğun gəlmir. Hər qrupu yoxlayın.';

  @override
  String get accessNewMasterPassword => 'Yeni əsas parol';

  @override
  String get accessKeyAccepted => 'Açar qəbul edildi.';

  @override
  String get accessSaveNewPassword => 'Yeni parolu saxla';

  @override
  String get accessNewPasswordSaved => 'Yeni əsas parol saxlanıldı.';

  @override
  String get accessSettingsKeepingSafe => 'Qoruma';

  @override
  String get accessChangeIt => 'Dəyiş';

  @override
  String get accessMakeNewOne => 'Yenisini yarat';

  @override
  String get accessNoKeyYet => 'Hələ yoxdur';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Barmaq izi',
        'face': 'Üz ilə açma',
        'other': 'Barmaq izi və ya üz',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Bu cihazda yoxdur';

  @override
  String get accessLockTheApp => 'Tətbiqi kilidlə';

  @override
  String accessLockAfter(String time) {
    return '$time sonra';
  }

  @override
  String get accessLockNow => 'İndi kilidlə';

  @override
  String get accessLockAfterTitle => 'Tətbiq nə vaxt kilidlənsin';

  @override
  String get accessRightAway => 'Dərhal';

  @override
  String get accessOneMinute => '1 dəqiqə';

  @override
  String get accessFiveMinutes => '5 dəqiqə';

  @override
  String get accessFifteenMinutes => '15 dəqiqə';

  @override
  String get accessOneHour => '1 saat';

  @override
  String get accessRecommended => 'tövsiyə olunur';

  @override
  String get accessOpensWith => 'Açılma üsulu';

  @override
  String get accessItsOwnPassword => 'Öz parolu';

  @override
  String get accessCopyPasswords => 'Parolları kopyala';

  @override
  String get accessClearsAfter30 => '30 saniyədən sonra silinir';

  @override
  String get accessOff => 'Deaktiv';

  @override
  String get accessSoftSoundsSoon => 'Yeniləmədə gələcək';

  @override
  String get accessHelp => 'Kömək';

  @override
  String get accessHowFuzzzyInkWorks => 'Fuzzzy Ink necə işləyir';

  @override
  String get accessPrivacyTermsSupport => 'Məxfilik, şərtlər və dəstək';

  @override
  String get accessOpensYourBrowser => 'Brauzerinizi açır';

  @override
  String get accessBrowserTip =>
      'Brauzerinizi açır. Tətbiqin özü heç vaxt onlayn olmur.';

  @override
  String get accessDeveloper => 'Tərtibatçı';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · versiya $version (build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID-ni aktiv et',
        'touchId': 'Touch ID-ni aktiv et',
        'fingerprint': 'Barmaq izini aktiv et',
        'face': 'Üz ilə açmanı aktiv et',
        'other': 'Barmaq izi və ya üzü aktiv et',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Əsas parolunuzu bir dəfə yazın.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Seyfim üçün Face ID',
        'touchId': 'Seyfim üçün Touch ID',
        'fingerprint': 'Seyfim üçün barmaq izi',
        'face': 'Seyfim üçün üz ilə açma',
        'other': 'Seyfim üçün barmaq izi və ya üz',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine => 'Seyfimin öz parolunu bir dəfə yazın.';

  @override
  String get accessTurnOn => 'Aktiv et';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID aktivdir.',
        'touchId': 'Touch ID aktivdir.',
        'fingerprint': 'Barmaq izi aktivdir.',
        'face': 'Üz ilə açma aktivdir.',
        'other': 'Barmaq izi və ya üz aktivdir.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Seyfimin parolu';

  @override
  String get accessChangeMasterPassword => 'Əsas parolu dəyiş';

  @override
  String get accessCurrentPassword => 'Cari parol';

  @override
  String get accessNewPassword => 'Yeni parol';

  @override
  String get accessRecoveryKeepsWorking =>
      'Bərpa açarınız işləməyə davam edir.';

  @override
  String get accessChangePassword => 'Parolu dəyiş';

  @override
  String get accessMasterPasswordChanged => 'Əsas parol dəyişdirildi.';

  @override
  String get accessMakeNewKey => 'Yeni açar yarat';

  @override
  String get accessOldKeyStops => 'Köhnə açar işləməyəcək.';

  @override
  String get accessSafePasswordToo =>
      'Seyfimin öz parolu var. Onu da yazın ki, yeni açar Seyfimi açsın.';

  @override
  String get accessYourNewKey => 'Yeni açarınız';

  @override
  String get accessNoPasswordNoKey => 'Parol və açar yoxdursa, giriş yoxdur.';

  @override
  String get accessNewKeyKept => 'Yeni bərpa açarınız təyin edildi.';

  @override
  String get accessSafeOpensWith => 'Seyfim nə ilə açılır';

  @override
  String get accessSimplestRecommended => 'Ən sadəsi. Tövsiyə olunur.';

  @override
  String get accessOneMoreToRemember => 'Yadda saxlamalı daha biri';

  @override
  String get accessSafePassword => 'Seyf parolu';

  @override
  String get accessSaveSafePassword => 'Seyf parolunu saxla';

  @override
  String get accessSafeHasOwnPassword => 'Seyfimin artıq öz parolu var.';

  @override
  String get accessSafeGetsNewKey =>
      'Sonra yeni bərpa açarı alacaqsınız. O, Seyfimi açır, köhnə açar isə işləməyəcək.';

  @override
  String get accessUseMasterPassword => 'Əsas paroldan istifadə et';

  @override
  String get accessSafeUsesMaster => 'Seyfim yenidən əsas parolunuzla açılır.';

  @override
  String get accessSafeNotMadeYet =>
      'Seyfim hələ yaradılmayıb. Onu bir dəfə öz bölməsindən açın.';

  @override
  String get accessMasterPasswordToConfirm => 'Təsdiq üçün əsas parolunuz';

  @override
  String get accessHowOnceTitle => 'Hər şey bir dəfə açılır';

  @override
  String get accessHowOnceBody =>
      'Açılış onun açarını sərf edir. Tarixçənizdə nüsxə qalır.';

  @override
  String get accessHowHistoryTitle => 'Tarixçə bu telefonda qalır';

  @override
  String get accessHowHistoryBody =>
      'Əsas parolunuzla kilidlənib. Yeni telefon onu oxuya bilməz. Nüsxə saxlamaq üçün şəxsin tarixçəsini fayl kimi saxlayın.';

  @override
  String get accessHowOrderTitle => 'Ardıcıllıqla açın';

  @override
  String get accessHowOrderBody =>
      'Çox köhnə mesaj açmaq üçün çox köhnə ola bilər. Onda onlardan yenidən kilidləmələrini xahiş edin.';

  @override
  String get accessHowCheckTitle => 'Şəxsi yoxlamaq';

  @override
  String get accessHowCheckBody =>
      'Hər iki telefonda eyni şəkillər: heç kim aranıza girməyib. \"Yoxlanılıb\" sizin öz qeydinizdir.';

  @override
  String get accessHowLinksTitle => 'Linklər';

  @override
  String get accessHowLinksBody =>
      '# işarəsindən sonra gələn hissə heç vaxt veb saytımıza çatmır.';

  @override
  String get accessHowFilesTitle => 'Saxladığınız fayllar';

  @override
  String get accessHowFilesBody =>
      'Tətbiq yalnız kilidli faylları saxlayır. Saxlanmış nüsxəni qorumaq sizin işinizdir.';

  @override
  String get accessHowHoodTitle => 'Texniki təfərrüatlar';

  @override
  String get accessHowHoodBody =>
      'Mesajlar Olm double ratchet istifadə edir (vodozemac, müstəqil audit olunub): hər mesaj üçün yeni açar. Fayllar hissə-hissə XChaCha20-Poly1305 ilə möhürlənir. Parollar Argon2id-dən keçir. Açarlar tətbiqin nativ nüvəsində yaşayır və heç vaxt heç yerə göndərilmir.';

  @override
  String get accessMoreAboutEncryption => 'Şifrələmə haqqında ətraflı';

  @override
  String personMoreFor(String name) {
    return 'Daha çox: $name';
  }

  @override
  String get personNotCheckedLead => 'Hələ yoxlanılmayıb.';

  @override
  String get personNotCheckedAction => 'Şəkilləri yoxlayın.';

  @override
  String get historyFilterAll => 'Hamısı';

  @override
  String get historyFilterLocked => 'Kilidlənən';

  @override
  String get historyFilterOpened => 'Açılan';

  @override
  String get historyToday => 'Bu gün';

  @override
  String get historyYesterday => 'Dünən';

  @override
  String get historyEmpty => 'Hələ burada heç nə yoxdur.';

  @override
  String get historyEmptyLocked => 'Hələ heç nə kilidlənməyib.';

  @override
  String get historyEmptyOpened => 'Hələ heç nə açılmayıb.';

  @override
  String get historyStaysLocked => 'Tarixçə bu telefonda kilidli qalır.';

  @override
  String get historyLoadError => 'Tarixçəni yükləmək alınmadı.';

  @override
  String waitingCardTitle(String name) {
    return '$name tərəfindən qəbul gözlənilir';
  }

  @override
  String get waitingShareInviteAgain => 'Dəvəti yenidən paylaş';

  @override
  String get waitingGotReply => 'Qəbulu aldım';

  @override
  String get personMenuCheckNumbers => 'Şəkilləri yoxla';

  @override
  String get personMenuNotCheckedYet => 'Hələ yoxlanılmayıb';

  @override
  String get personMenuSendReplyAgain => 'Qəbulumu yenidən göndər';

  @override
  String get personMenuSaveHistory => 'Tarixçəni fayl kimi saxla';

  @override
  String get personMenuSaveHistoryHint => 'Parolla kilidlənir';

  @override
  String personMenuRemove(String name) {
    return 'Sil: $name';
  }

  @override
  String removePersonTitle(String name) {
    return '$name silinsin?';
  }

  @override
  String get removePersonBody =>
      'Onun tarixçəsi və faylları bu telefondan silinir. Geri qaytarmaq olmaz.';

  @override
  String get removePersonConfirm => 'Sil';

  @override
  String removePersonDone(String name) {
    return '$name silindi.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Silmək alınmadı: $name. Yenidən cəhd edin.';
  }

  @override
  String exportHistoryTitle(String name) {
    return '$name ilə tarixçəni saxla';
  }

  @override
  String get exportHistoryLine => 'Bir fayl, bu parolla kilidlənmiş.';

  @override
  String get exportHistoryPassword => 'Fayl üçün parol';

  @override
  String get exportHistorySave => 'Faylı saxla';

  @override
  String get exportHistorySaved => 'Tarixçə fayl kimi saxlanıldı.';

  @override
  String itemForName(String name) {
    return '$name üçün';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Siz kilidlədiniz · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Açıldı: $day · $time';
  }

  @override
  String get itemShareAgain => 'Yenidən paylaş';

  @override
  String get itemCopyLocked => 'Kilidli kopyala';

  @override
  String get itemOnlyLockedKept => 'Yalnız kilidli nüsxə saxlanılır.';

  @override
  String get itemSave => 'Saxla';

  @override
  String get itemUnreadable => 'Bu mesaj bu telefonda oxuna bilməz.';

  @override
  String get itemDone => 'Hazırdır';

  @override
  String get inviteStepName => 'Ad';

  @override
  String get inviteStepSend => 'Göndər';

  @override
  String get inviteWhoFor => 'Kim üçündür?';

  @override
  String get inviteTheirName => 'Onun adı';

  @override
  String get inviteNameHint => 'məs. Aysel';

  @override
  String get inviteOnlyYouSee => 'Onu yalnız siz görürsünüz.';

  @override
  String get inviteMake => 'Dəvət yarat';

  @override
  String get inviteNameTaken => 'Bu adda şəxs artıq var.';

  @override
  String get inviteMakeFailed => 'Dəvət yaratmaq alınmadı. Yenidən cəhd edin.';

  @override
  String inviteSendTo(String name) {
    return '$name üçün göndərin';
  }

  @override
  String get inviteDoneForNow => 'Hələlik bu qədər';

  @override
  String inviteGotNameReply(String name) {
    return '$name tərəfindən qəbulu aldım';
  }

  @override
  String get inviteSharedLine => 'Paylaşma menyusuna göndərildi.';

  @override
  String get inviteConnecting => 'Qoşulur…';

  @override
  String get inviteLoadFailed =>
      'Dəvəti oxumaq alınmadı. Bağlayıb yenidən açın.';

  @override
  String get replyOpenTitle => 'Qəbulu açın';

  @override
  String get pasteItHint => 'Kopyalanmış mətn və ya link';

  @override
  String get chooseFile => 'Fayl seçin';

  @override
  String get chooseFileHint => 'Onların göndərdiyi fayl';

  @override
  String get replyNothingToPaste =>
      'Yapışdırmaq üçün heç nə yoxdur. Əvvəlcə qəbulu kopyalayın.';

  @override
  String get inviteNothingToPaste =>
      'Yapışdırmaq üçün heç nə yoxdur. Əvvəlcə dəvəti kopyalayın.';

  @override
  String get notAReply => 'Bu, qəbul deyil. Yapışdırdığınızı yoxlayın.';

  @override
  String get couldNotReadFile => 'Bu faylı oxumaq alınmadı.';

  @override
  String get replyNotConnected => 'Bu qəbul sizi qoşmadı. Onu yenidən istəyin.';

  @override
  String get gotStepOpen => 'Açın';

  @override
  String get gotStepReply => 'Qəbul';

  @override
  String get gotOpenTitle => 'Dəvəti açın';

  @override
  String get gotInviteGood => 'Dəvət qaydasındadır.';

  @override
  String get gotInviteOlderApp =>
      'Bu dəvət Fuzzzy Ink-in köhnə versiyasındandır. Bu şəxsi yalnız tam nömrə ilə yoxlaya bilərsiniz.';

  @override
  String get gotWhoSent => 'Kim göndərib?';

  @override
  String get gotAccept => 'Qəbul et';

  @override
  String get gotOwnInviteTitle => 'Bu, öz dəvətinizdir';

  @override
  String get gotOwnInviteLine => 'Onu qarşı tərəfə göndərin.';

  @override
  String get gotAlreadyTitle => 'Artıq qoşulmusunuz';

  @override
  String get gotAlreadyLine => 'Bu dəvət artıq bu telefonda açıqdır.';

  @override
  String get gotDamagedTitle => 'Bunu açmaq olmur';

  @override
  String get gotDamagedLine =>
      'Yarımçıq ola və ya başqası üçün ola bilər. Onlardan yenidən göndərmələrini xahiş edin.';

  @override
  String get gotAcceptFailed =>
      'Dəvəti qəbul etmək alınmadı. Yenidən cəhd edin.';

  @override
  String replySendTo(String name) {
    return 'Qəbulunuzu $name üçün göndərin';
  }

  @override
  String get replySameWay => 'Dəvət necə gəlibsə, elə.';

  @override
  String get replyCheckTip => 'Sonra şəkilləri birlikdə yoxlayın.';

  @override
  String get stepInviteOpened => 'Dəvət açıldı';

  @override
  String get stepYouReply => 'Siz qəbul edirsiniz';

  @override
  String connectedWith(String name) {
    return '$name ilə qoşuldunuz';
  }

  @override
  String isItReally(String name) {
    return 'Bu, həqiqətən $name?';
  }

  @override
  String get checkTogether => 'Şəkilləri birlikdə yoxlayın.';

  @override
  String get checkNow => 'İndi yoxla';

  @override
  String get checkLater => 'Sonra';

  @override
  String get twiceTitle => 'Başqası qəbul etmiş ola bilər';

  @override
  String twiceLine(String name) {
    return '$name üçün dəvətiniz iki dəfə qəbul edilib.';
  }

  @override
  String twiceNoteLead(String name) {
    return '$name üçün hələ heç nə kilidləməyin.';
  }

  @override
  String get twiceNoteRest => 'Əvvəlcə şəkilləri yoxlayın.';

  @override
  String twiceRemove(String name) {
    return 'Silib yenidən dəvət et: $name';
  }

  @override
  String get safetyCompare => 'Zəng zamanı və ya yan-yana müqayisə edin.';

  @override
  String get safetySame => 'Nömrələr eynidir';

  @override
  String get safetyDifferent => 'Nömrələr fərqlidir';

  @override
  String get safetyMarkNotChecked => 'Yoxlanılmayıb kimi işarələ';

  @override
  String safetyCheckedBefore(String name) {
    return '$name əvvəl sizin tərəfinizdən yoxlanılıb.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return '$name indi: Yoxlanılmayıb.';
  }

  @override
  String get safetyLoadFailed =>
      'Nömrələri oxumaq alınmadı. Bağlayıb yenidən açın.';

  @override
  String get safetySaveFailed => 'Bunu saxlamaq alınmadı. Yenidən cəhd edin.';

  @override
  String get infoCheckPicturesTitle => 'Niyə şəkilləri yoxlamalı?';

  @override
  String get infoCheckPicturesLine2 =>
      'Hər iki telefonda eyni şəkillər: heç kim aranıza girməyib.';

  @override
  String get picturesCompare => 'Zəng zamanı dörd şəkli bir-birinizə deyin.';

  @override
  String get picturesSame => 'Şəkillər eynidir';

  @override
  String get picturesDifferent => 'Şəkillər fərqlidir';

  @override
  String picturesWaiting(String name) {
    return 'Şəkillər $name tərəfindən ilk mesaj gəldikdən sonra görünür.';
  }

  @override
  String get picturesBothPhones =>
      'Yalnız hər iki telefon dörd şəkil göstərirsə, eynidir.';

  @override
  String picturesWaitingSent(String name) {
    return '$name artıq mesaj göndərib?';
  }

  @override
  String get picturesHeldBackLead => 'Onda şəkillər burada olmalı idi.';

  @override
  String get picturesHeldBackRest =>
      'Kimsə aranızda ola bilər. Tam nömrəni müqayisə edin.';

  @override
  String get picturesFullNumberLink =>
      'Çox məxfidir? Tam nömrəni müqayisə edin.';

  @override
  String get picturesFullNumber => 'Tam nömrəni müqayisə et';

  @override
  String get picturesGridLabel => 'Təhlükəsizlik şəkilləri';

  @override
  String pictureLabel(int number, String name) {
    return 'Şəkil $number: $name';
  }

  @override
  String get picturesNone =>
      'Bu əlaqə üçün şəkil yoxdur. Əvəzində nömrələri müqayisə edin.';

  @override
  String get picturesMismatchTitle => 'Kimsə aranızda ola bilər';

  @override
  String picturesMismatchLine(String name) {
    return '$name tərəfindən gələn mesajlar qəbul etdiyiniz dəvətə uyğun gəlmir.';
  }

  @override
  String get picturesCompareAgain => 'Yenidən müqayisə et';

  @override
  String get picturesLoadFailed =>
      'Şəkilləri yükləmək alınmadı. Bağlayıb yenidən açın.';

  @override
  String mismatchLead(String name) {
    return '$name adlı şəxsə heç nə göndərməyin.';
  }

  @override
  String get mismatchRest =>
      'Kimsə aranızda ola bilər. Onu silib yenidən əlavə edin, ən yaxşısı üzbəüz.';

  @override
  String checkedTitle(String name) {
    return 'Bu, həqiqətən $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Bu faylı oxumaq alınmadı. Onu olduğu yerdən yenidən açın.';

  @override
  String get protectionFromStart => 'İlk mesajdan kvant qorumalıdır.';

  @override
  String get protectionOnLead => 'Kvant qorumalıdır.';

  @override
  String get protectionOnRest => 'Əvvəlki mesajlar olduğu kimi qalır.';

  @override
  String get protectionSendingLead => 'Mesajlarınız kvant qorumalıdır.';

  @override
  String protectionSendingRest(String name) {
    return '$name sizin mesajlarınızdan birini açan kimi onun mesajları da qorunacaq.';
  }

  @override
  String get protectionUpgradingLead => 'Kvant qoruması işə düşür.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Siz mesaj göndərib $name cavab verən kimi aktiv olacaq.';
  }

  @override
  String get protectionNotYetLead => 'Hələ kvant qorumalı deyil.';

  @override
  String protectionNotYetRest(String name) {
    return 'Hər şey yenə işləyir. $name Fuzzzy Ink-in ən yeni versiyasını quraşdırıb hər biriniz bir mesaj göndərən kimi qoruma özü işə düşəcək.';
  }

  @override
  String get quantumCheckOfferLead => 'Kvant qoruması aktivdir.';

  @override
  String get quantumCheckOfferAction =>
      'Təsdiqləmək üçün yeni nömrəni müqayisə edin.';

  @override
  String get quantumCheckOfferDismiss => 'İndi yox';

  @override
  String get safetyNumberV1 =>
      'Versiya 1. Digər telefonda versiya 3 görünürsə, hər biriniz bir mesaj göndərin, sonra yenidən müqayisə edin. Heç bir versiya görünmürsə, əvvəlcə hər iki tətbiqi yeniləyin.';

  @override
  String get safetyNumberV3FromStart =>
      'Versiya 3. Digər telefonda da versiya 3 görünməlidir. Versiya 1 görünürsə, yoxlanılmış kimi qeyd etməyin: kimsə aranızda ola bilər. Onu silib yenidən əlavə edin.';

  @override
  String get safetyNumberV3Upgraded =>
      'Versiya 3. Digər telefonda hələ versiya 1 görünürsə, hər biriniz bir mesaj göndərin, sonra yenidən müqayisə edin. Yalnız hər ikisində versiya 3 və eyni nömrələr görünəndə yoxlanılmış kimi qeyd edin.';

  @override
  String safetyQuantumRecheck(String name) {
    return '$name kvant qoruması işə düşməzdən əvvəl yoxlanılıb. Təsdiqləmək üçün bu nömrələri bir daha müqayisə edin.';
  }

  @override
  String picturesVersion(int version) {
    return 'Versiya $version. Hər iki telefonda eyni versiya görünməlidir.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return '$name kvant qoruması işə düşməzdən əvvəl yoxlanılıb. Təsdiqləmək üçün tam nömrəni müqayisə edin.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Kvant qorumalı deyil';

  @override
  String openErrorUnprotectedLine(String name) {
    return '$name ilə mesajlar artıq kvant qorumalıdır, ona görə bu mesaj açılmadı. $name adlı şəxsdən onu yenidən kilidləməsini xahiş edin.';
  }

  @override
  String get fileUnprotected =>
      'Bu fayl kvant qorumalı deyil, ona görə açılmadı. Onu yenidən kilidləmələrini xahiş edin.';

  @override
  String get gotInviteNotProtected =>
      'Bu dəvət Fuzzzy Ink-in köhnə versiyasındandır. Kvant qoruması olmadan başlayırsınız; qarşı tərəf tətbiqi yeniləyən kimi qoruma özü işə düşəcək.';

  @override
  String get itemNotQuantumProtected => 'Kvant qorumalı deyil';

  @override
  String get accessKeysMissing =>
      'Fuzzzy Ink-in açarları bu cihazın qorunan açar yaddaşında yoxdur, amma söhbətləriniz və ya seyfiniz hələ buradadır. Heç nə silinməyib. Yenidən cəhd edin və ya cihazı yenidən başladın. Açarlar yenə tapılmasa, buradakı heç nə açılmayacaq və hər şeyi silib yenidən başlamağı özünüz seçə bilərsiniz.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Ən azı $count simvol istifadə edin. Bir neçə təsadüfi söz yaxşı işləyir.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return '$count və ya daha çox simvolla daha güclü olar. Bir neçə təsadüfi söz yaxşı işləyir. Yenə də istifadə edə bilərsiniz.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return '$name adlı şəxsin telefonu yeni nömrəni yalnız sizin yeni mesajlarınızdan birini açandan sonra göstərir. O zaman müqayisə edin; o vaxta qədər nömrələr fərqli görünəcək.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Bu söhbətin necə qorunduğunu oxumaq mümkün olmadı, ona görə indi yoxlanılmış kimi qeyd etmək olmaz. Geri qayıdın və bu ekranı yenidən açın.';

  @override
  String get replyDowngraded =>
      'Bu cavab dəvətinizin istədiyi qorumalı növdən deyil. Arada kimsə ola bilər. Ondan istifadə etməyin; yeni dəvət yaradın, ən yaxşısı üz-üzə.';

  @override
  String get openErrorDowngradedTitle =>
      'Dəvətinizin istədiyi qorumalı cavab deyil';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Arada kimsə ola bilər. Ondan istifadə etməyin. $name barədə əmin deyilsinizsə, nömrələrinizi müqayisə edin, ən yaxşısı üz-üzə.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Çox köhnə ola, bu telefonda artıq açılmış ola və ya başqası üçün ola bilər.';

  @override
  String get historyNotSavedYet =>
      'İndi tarixçəyə əlavə etmək alınmadı. Təhlükəsiz saxlanılır və növbəti dəfə kilidi açanda əlavə olunacaq.';

  @override
  String get openErrorKeptTitle => 'Hələ açılmayıb';

  @override
  String get fileKeptInHistory =>
      'Təhlükəsiz saxlanılır. Onu həmin şəxslə tarixçədən açın.';

  @override
  String get eraseFailed =>
      'Hər şeyi silmək alınmadı. Yenidən başlamaq üçün cihaz ayarlarında Fuzzzy Ink-in yaddaşını təmizləyin və ya tətbiqi silib yenidən quraşdırın.';

  @override
  String get lockTextTooLong =>
      'Bu mətn bir mesaj kimi kilidləmək üçün çox uzundur. Qısaldın və ya fayl kimi saxlayıb faylı kilidləyin.';

  @override
  String get openErrorTooLongLine =>
      'Bu mətn kilidli mesajın ola biləcəyindən uzundur. Mesajdan artıq nəsə kopyalamısınızsa, yalnız mesajı kopyalayın. Bu, həqiqətən bir uzun mesajdırsa, göndərəndən mətni fayl kimi saxlayıb həmin faylı kilidləməsini xahiş edin.';

  @override
  String get historyTooLargeToKeep =>
      'Bu mesaj tarixçədə saxlamaq üçün çox böyük idi.';

  @override
  String dropForName(String name) {
    return '$name üçün kilidləmək, ya da açmaq üçün.';
  }

  @override
  String get dropUnreadable =>
      'Atdığınızı oxumaq alınmadı. Əvvəlcə onu bu kompüterdə saxlayın, sonra bura atın.';

  @override
  String get filesTitle => 'Fayllarınız';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kilidlənəcək $count fayl',
      one: 'Kilidlənəcək 1 fayl',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Açılacaq $count fayl',
      one: 'Açılacaq 1 fayl',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Bunları istifadə etmək olmur';

  @override
  String get filesNotOpened => 'Açılmayan';

  @override
  String get filesNotLocked => 'Kilidlənməyən';

  @override
  String get filesAdd => 'Fayllar əlavə et';

  @override
  String filesRemove(String file) {
    return 'Siyahıdan çıxar: $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fayl artıq siyahıda idi.',
      one: '1 fayl artıq siyahıda idi.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Əvvəlcə digər faylları kilidləyin və ya açın, ya da siyahıdan çıxarın.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Qoşulduqdan sonra $name üçün kilidləyə bilərsiniz.';
  }

  @override
  String fileFromOther(String name) {
    return 'Bunu $name göndərib, ona görə $name ilə tarixçəyə düşəcək.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Gələn mesaj: $name';
  }

  @override
  String get fileInvite => 'Dəvət';

  @override
  String fileReplyFor(String name) {
    return '$name üçün dəvətinizin qəbulu';
  }

  @override
  String fileRivalReplies(String name) {
    return '$name üçün dəvətinizə iki fərqli qəbul var, ona görə onu başqası qəbul etmiş ola bilər. $name adlı şəxsdən hansının özününkü olduğunu soruşun və digərini siyahıdan çıxarın.';
  }

  @override
  String get fileIsFolder => 'Bu, qovluqdur. İçindəki faylları əlavə edin.';

  @override
  String get fileMissing =>
      'Artıq yerində deyil. Köçürülmüş və ya silinmiş ola bilər.';

  @override
  String get fileOnlyNamedLocked =>
      'Adı .fuzz ilə bitir, amma onu Fuzzzy Ink kilidləməyib.';

  @override
  String get fileStopped => 'Açılmazdan əvvəl dayandırıldı.';

  @override
  String get fileNotLocked => 'Bunu kilidləmək alınmadı. Yenidən cəhd edin.';

  @override
  String get fileRead => 'Oxu';

  @override
  String fileOpenNamed(String file) {
    return 'Aç: $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Saxla: $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Fayl $position/$total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu $count fayl açmaq üçündür, kilidləmək üçün deyil',
      one: 'Bu fayl açmaq üçündür, kilidləmək üçün deyil',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Yenə də kilidlə';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name üçün $count fayl kilidləndi',
      one: '$name üçün 1 fayl kilidləndi',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fayl parolla kilidləndi',
      one: '1 fayl parolla kilidləndi',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Heç nə kilidlənmədi';

  @override
  String lockedOpenTogether(String name) {
    return '$name adlı şəxsdən hamısını birlikdə, ya da əvvəlcə ən köhnəsini açmasını xahiş edin. Kim əvvəlcə ən yenisini açsa, ən köhnəsini artıq aça bilməz.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kilidli faylı paylaş',
      one: '1 kilidli faylı paylaş',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Fayllar kimi göndər';

  @override
  String get shareSendFilesHint => 'Hamısı birlikdə';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fayl üçün parol lazımdır',
      one: '1 fayl üçün parol lazımdır',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bununla bəziləri açıldı. $count fayl üçün başqa parol lazımdır.',
      one: 'Bununla digərləri açıldı. 1 fayl üçün başqa parol lazımdır.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Hələ açılmayıb. Əvvəlcə $name tərəfindən gələn daha köhnə mesaj və ya fayl açılmalıdır.';
  }

  @override
  String get openOlderTitle => 'Daha köhnə bir şey çatışmır';

  @override
  String openOlderMissing(String name) {
    return '$name tərəfindən gələn daha köhnə mesaj və ya fayllar burada deyil. Sizə başqa nəsə də göndəribsə, əvvəlcə onu açın: bunlardan sonra artıq açılmaya bilər.';
  }

  @override
  String get openAnyway => 'Yenə də aç';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Bəzi faylların adı eyni idi, ona görə onlardan $count ədədi gəlmədi. Onları bir-bir yenidən seçin.',
      one:
          'İki faylın adı eyni idi, ona görə yalnız biri gəldi. Digərini yenidən seçin.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fayl hazır olmamış tətbiq kilidləndi. Onları yenidən seçin.',
      one: '1 fayl hazır olmamış tətbiq kilidləndi. Onu yenidən seçin.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'İndi onları göndərin.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Onları yalnız $name aça bilər, hər birini bir dəfə.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Onları yalnız $name aça bilər.';
  }

  @override
  String queueLockingFor(String name) {
    return '$name üçün kilidlənir';
  }

  @override
  String queueOpeningFrom(String name) {
    return '$name tərəfindən gələn fayllar açılır';
  }

  @override
  String get queueLockingWithPassword => 'Parolla kilidlənir';

  @override
  String get queueOpeningWithPassword => 'Parolla açılır';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count qalıb',
      one: '1 qalıb',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Gözləyir';

  @override
  String get queueGoesOn =>
      'Bu səhifədən çıxa bilərsiniz. Fayllarla iş davam edəcək.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fayl kilidləndi',
      one: '1 fayl kilidləndi',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fayl açıldı',
      one: '1 fayl açıldı',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tamamlanmadı',
      one: '1 tamamlanmadı',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Bu nəticələri təmizlə';

  @override
  String get queueStoppedBeforeLock => 'Kilidlənməzdən əvvəl dayandırıldı.';

  @override
  String get queueTakeOffTitle => 'Siyahıdan çıxarılsın?';

  @override
  String queueTakeOffLine(String name) {
    return '$name tərəfindən gələn başqaları da açılmağı gözləyir. Onlar açıldıqdan sonra bu və ya burada olmayan daha köhnəsi artıq açılmaya bilər.';
  }

  @override
  String get queueKeepOnList => 'Qalsın';

  @override
  String get queueTakeOff => 'Çıxar';
}
