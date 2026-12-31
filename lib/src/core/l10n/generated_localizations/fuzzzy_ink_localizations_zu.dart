// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Zulu (`zu`).
class FuzzzyInkLocalizationsZu extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsZu([String locale = 'zu']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Emuva';

  @override
  String get failedToCreateChat =>
      'Akukwazekanga ukwengeza umuntu. Zama futhi.';

  @override
  String get failedToReadAcceptance => 'Akukwazekanga ukufunda isivumo.';

  @override
  String get deleteChat => 'Susa umuntu';

  @override
  String get cancel => 'Khansela';

  @override
  String get delete => 'Susa';

  @override
  String get copiedToTheClipboard => 'Kukopishelwe ebhodini lokunamathisela.';

  @override
  String get copy => 'Kopisha';

  @override
  String get share => 'Yabelana';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Susa $personName?';
  }

  @override
  String get failedToGetAcceptance => 'Akukwazekanga ukuthola isivumo.';

  @override
  String get errorPickingFiles => 'Iphutha ekukhetheni amafayela.';

  @override
  String get loading => 'Iyalayisha';

  @override
  String get failedToProcessFiles => 'Kwehlulekile ukucubungula amafayela';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Usuvele unomuntu onaleli gama.';

  @override
  String get open => 'Vula';

  @override
  String get dropFilesHere => 'Donsela amafayela lapha';

  @override
  String get basicEncryption => 'Ukubethela okuyisisekelo';

  @override
  String get customKey => 'Ukhiye wakho';

  @override
  String get enterYourSecretKey => 'Faka ukhiye wakho oyimfihlo';

  @override
  String get textToEncryptDecrypt =>
      'Umbhalo wokubethela noma wokususa ukubethela';

  @override
  String get encryptText => 'Bethela umbhalo';

  @override
  String get decryptText => 'Susa ukubethela';

  @override
  String get result => 'Umphumela';

  @override
  String get processSelectedFiles => 'Cubungula amafayela akhethiwe';

  @override
  String get pleaseEnterAKey => 'Sicela ufake ukhiye';

  @override
  String get pleaseSelectFilesToProcess =>
      'Sicela ukhethe amafayela azocubungulwa';

  @override
  String get anUnknownErrorOccurred => 'Kwenzeke iphutha elingaziwa';

  @override
  String get textAndKeyCannotBeEmpty =>
      'Umbhalo nokhiye akufanele kube ngenalutho';

  @override
  String get encryptionFailed => 'Ukubethela kwehlulekile';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Umbhalo obethelwe nokhiye akufanele kube ngenalutho';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Ukususa ukubethela kwehlulekile. Hlola ukhiye wakho noma umbhalo obethelwe.';

  @override
  String get next => 'Okulandelayo';

  @override
  String get settings => 'Izilungiselelo';

  @override
  String get invalidLink => 'Le linki ayivumelekile noma yonakele.';

  @override
  String get alreadyConnected => 'Senixhumene kakade!';

  @override
  String get cantAcceptOwnInvitation => 'Awukwazi ukuvuma isimemo sakho.';

  @override
  String get chatNotFoundForAcceptance =>
      'Lesi sivumo asihambisani nanoma yisiphi isimemo osithumelile.';

  @override
  String get failedToProcessAcceptance =>
      'Akukwazekanga ukufunda le linki yesivumo.';

  @override
  String get vaultUntitled => 'Akunasihloko';

  @override
  String get vaultSave => 'Londoloza';

  @override
  String get vaultPasswords => 'Amaphasiwedi';

  @override
  String get vaultNotes => 'Amanothi';

  @override
  String get vaultFiles => 'Amafayela';

  @override
  String get vaultFileLabel => 'Ifayela';

  @override
  String get vaultAll => 'Konke';

  @override
  String get vaultPasswordLabel => 'Iphasiwedi';

  @override
  String get vaultNoteLabel => 'Inothi';

  @override
  String get vaultIncorrectPassword => 'Iphasiwedi engalungile';

  @override
  String get vaultForgotPassword =>
      'Ukhohlwe iphasiwedi? Idatha yakho ibethelwe futhi ayikwazi ukubuyiswa.';

  @override
  String get unknownError => 'Iphutha elingaziwa';

  @override
  String get keyStrengthWeak => 'Buthakathaka (Kufushane kakhulu)';

  @override
  String get keyStrengthModerate =>
      'Kuphakathi (Cabanga ukwengeza izinombolo noma izinhlamvu)';

  @override
  String get keyStrengthStrong => 'Kuqinile';

  @override
  String get keyStrengthGood => 'Kuhle';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Kucubungulwa: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Ukucubungula kwehlulekile';

  @override
  String get chatUnlockTitle => 'Vula i-Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Iphasiwedi engalungile';

  @override
  String get chatAuthUnlock => 'Vula';

  @override
  String get chatAuthResecuringKeys => 'Kuvikelwa kabusha okhiye bakho…';

  @override
  String get benchmarkFileEncryption =>
      'Hlola isivinini sokukhiya amafayela (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Ikhiya futhi ivule ifayela lokuhlola elingu-64 MiB, bese ibika i-MB/s';

  @override
  String get benchmarkResult => 'Umphumela wokuhlola isivinini';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Ukubethela: $encrypt MB/s · Ukususa ukubethela: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (akubalwanga ku-MB/s)\n$device · $buildMode build';
  }

  @override
  String get close => 'Vala';

  @override
  String get chatAuthPasswordTooWeak =>
      'Iphasiwedi ibuthakathaka kakhulu. Sebenzisa ende enezinhlamvu, izinombolo nezimpawu.';

  @override
  String get accessPasswordFirst => 'Qala ngokuthayipha iphasiwedi.';

  @override
  String get biometricNotStrongEnough =>
      'Ukuvula ngesigxivizo somunwe noma ngobuso kule divayisi akuqinile ngokwanele ukuvikela iphasiwedi yakho. Qhubeka uvula ngephasiwedi yakho.';

  @override
  String get biometricNotTurnedOn => 'Ukuvula okusheshayo akuqaliswanga.';

  @override
  String get vaultBiometricInvalidated =>
      'Isigxivizo sakho somunwe noma ubuso kushintshile, ngakho ukuvula okusheshayo kuvaliwe. Kuqalise futhi ezilungiselelweni.';

  @override
  String get invitationAlreadyUsed => 'Lesi simemo sesisetshenzisiwe.';

  @override
  String get invalidInvitation => 'Lesi simemo asivumelekile noma sonakele.';

  @override
  String get invalidAcceptance => 'Lesi sivumo asivumelekile noma sonakele.';

  @override
  String get wrongChatBlob => 'Lokhu kungokomunye umuntu.';

  @override
  String get corruptBlob => 'Lokhu akuwona umlayezo okhiyiwe ovumelekile.';

  @override
  String get safetyNumberTitle => 'Inombolo yokuphepha';

  @override
  String safetyNumberVersion(int version) {
    return 'Inguqulo $version. Uma omunye umuntu ebona enye inguqulo, noma engaboni lutho, buyekezani zombili ama-app ngaphambi kokuqhathanisa.';
  }

  @override
  String get wrongPasswordFile =>
      'Iphasiwedi engalungile — leli fayela alivuleki ngayo.';

  @override
  String get fileStillArriving =>
      'Leli fayela lisabhalwa — linda lize lifike lonke, bese uzama futhi.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Leli fayela alikwazi ukuvulwa; cela othumele ukuthi alithumele futhi.';

  @override
  String get basicsWrongPassword =>
      'Ukhiye ongalungile — lo mbhalo awuvuleki ngawo.';

  @override
  String get forwardSecrecyTitle => 'Kuvulwa kanye, kule divayisi';

  @override
  String get forwardSecrecyNotice =>
      'Umlayezo ngamunye okhiyiwe ungavulwa kanye kuphela, kule divayisi kuphela. Umlando wakho uhlala ku-app — khipha i-archive ukuze ube nekhophi yawo. Idivayisi entsha ayikwazi ukufunda imilayezo emidala.';

  @override
  String get aboutEncryptionTitle => 'Mayelana nokubethela';

  @override
  String get aboutEncryptionHistoryTitle => 'Umlando wakho kule divayisi';

  @override
  String get aboutEncryptionBodyHistory =>
      'Yonke imibhalo oyikhiyayo noma oyivulayo igcinwa ku-app, ivalelwe umuntu ngamunye ngaphansi kokhiye ophethwe yile divayisi kuphela. Iphasiwedi yakho enkulu ivikela bonke okhiye: ngaphandle kwayo, noma kokhiye wakho wokubuyisa, akukho okugcinwe lapha okungavulwa. Isisefo Sami sivuleka ngephasiwedi enkulu noma ngephasiwedi yaso; ukusinika iphasiwedi yaso kusinika nokhiye omusha kanye nokhiye omusha wokubuyisa. Amafayela agcinwa ngendlela efanayo: i-app igcina ifayela elivalelwe kuphela futhi ilivula ngesikhathi olivula ngaso, olilondoloza ngaso noma owabelana ngalo ngaso. Ifayela olilondolozayo noma owabelana ngalo ngelakho — liphuma ku-app njengefayela elijwayelekile, ngakho livikele njenganoma yiliphi elinye ifayela. I-app iyazikhiya ngemva kwesikhathi sokungasebenzi osikhethayo, nalapho ibe ngemuva isikhashana. Uma uqalisa ukuvula ngesigxivizo somunwe noma ngobuso, iphasiwedi yakho igcinwa kule divayisi ukuze isigxivizo sakho somunwe noma ubuso kuyikhulule.';

  @override
  String get aboutEncryptionWindowTitle => 'Vula ngokulandelana';

  @override
  String get aboutEncryptionBodyWindow =>
      'I-app igcina okhiye bemilayezo eyeqiwe, kodwa hhayi ngaphandle komkhawulo. Umlayezo osemuva ngaphezu kwemilayezo engu-63 kunowakamuva kakhulu osuwuvulile kulowo muntu awusakwazi ukuvulwa — i-app ithi kumdala kakhulu — futhi kugcinwa imilayezo eyeqiwe engekho ngaphezu kwengu-40 ngesikhathi esisodwa. Awukwazi nokuvula imilayezo yakho oyithumele; yingakho i-app igcina lokho okuthumele.';

  @override
  String get aboutEncryptionLinksTitle => 'Amalinki emilayezo';

  @override
  String get aboutEncryptionBodyLinks =>
      'Ilinki iphatha umlayezo okhiyiwe kuphela, ngemva kuka-# — ingxenye isiphequluli esingayithumeli kunoma iyiphi iseva. Ilinki ayilokothi ivule lutho iyodwa: i-app ikhombisa ukuthi ivela kubani futhi iyivula kuphela uma uthepha okuthi Vula. Ilinki yesivumo ikuxhuma kuphela uma uthepha okuthi Xhuma.';

  @override
  String get aboutEncryptionErrorsTitle => 'Okushiwo amaphutha';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Kuvuliwe kakade”: lo mlayezo wavulwa kule divayisi ngaphambilini, noma ukhiye wawo wokusebenza kanye awusekho — kweqiwe imilayezo engaphezu kwengu-40 ngaphambi kwawo, noma ingxoxo isiqhubekile imijikelezo eminingana kusukela lapho — ngakho awusoze wafundwa lapha. “Akuwona umlayezo okhiyiwe ovumelekile”: wonakele, awuphelele, noma ungowomunye umuntu — i-app ayikwazi ukuhlukanisa lokhu. “Kumdala kakhulu”: usemuva ngaphezu kwemilayezo engu-63 kunowakamuva kakhulu osuwuvulile kulowo muntu. “Ukhiye ongalungile” / “Iphasiwedi engalungile” (Okuyisisekelo): ukhiye noma iphasiwedi akuhambisani, noma umbhalo noma ifayela lonakele — i-app ayikwazi ukuhlukanisa nalokhu. Kumafayela, ukwamukela okwehlulekayo noma okukhanselwa ngemva kokuqala sekuwusebenzisile ukhiye wefayela wokusebenza kanye: cela othumele ukuthi alithumele futhi ifayela.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Umuntu ngamunye oxhumana naye unezithombe zokuphepha ezine nenombolo yokuphepha enamadijithi angu-60, kokubili kutholakala okhiyeni bobunikazi bezidivayisi zombili. Tshelanani izithombe ocingweni, noma niqhathanise inombolo ngezwi noma nibonana ubuso nobuso: uma zifana, akekho owayehlezi phakathi kwenu lapho nixhumana. Umuntu ovume isimemo ubona izithombe ngemva komlayezo wokuqala ovela kumuntu osithumele. “Kuhloliwe” yinothi yakho uqobo yokuthi ukwenzile lokhu — i-app ayikwazi ukukuhlolela.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Okungaphakathi';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Imilayezo isebenzisa i-Olm double ratchet (vodozemac, ehlolwe ngokuzimela) — ukhiye omusha emlayezweni ngamunye, yilokho okwenza umlayezo okhiyiwe usebenze kanye kuphela. Amafayela avalelwa nge-XChaCha20-Poly1305 ngezingxenye; ifayela elonakele liyenqatshwa futhi akukho okusala kudiski. Amaphasiwedi adlula ku-Argon2id. Okhiye bakho abayimfihlo bahlala emnyombweni womdabu we-app futhi abathunyelwa ndawo. Ayikho inguqulo yewebhu: umnyombo uyikhodi yomdabu.';

  @override
  String get alreadyReceived =>
      'Leli fayela selamukelwe kakade kule divayisi — alikwazi ukuvulwa okwesibili.';

  @override
  String get fileTooOld =>
      'Leli fayela lidala kakhulu ukuthi livulwe — kwavulwa kuqala imilayezo eminingi emisha.';

  @override
  String get fileCorrupt =>
      'Leli akulona ifayela elikhiyiwe elivumelekile — lonakele, alipheleli, noma livela komunye umuntu.';

  @override
  String get fileCancelled =>
      'Ukwamukela kukhanseliwe — leli fayela alikwazi ukuvulwa kule divayisi manje; cela othumele ukuthi alithumele futhi.';

  @override
  String get exportChatArchiveFailed =>
      'Akukwazekanga ukulondoloza umlando njengefayela.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Akukabikho umlando ongawulondoloza.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Vula i-Fuzzzy Ink kuqala — umlando wakho awukwazi ukufundwa uma ikhiyiwe.';

  @override
  String get couldNotOpenFile => 'Akukwazekanga ukuvula ifayela.';

  @override
  String get privacyPolicy => 'Inqubomgomo yobumfihlo';

  @override
  String get termsOfUse => 'Imigomo yokusebenzisa';

  @override
  String get support => 'Ukwesekwa';

  @override
  String get dataDeletion => 'Ukususa idatha yakho';

  @override
  String get couldNotOpenLink => 'Akukwazekanga ukuvula ilinki.';

  @override
  String get biometricUnlockChats =>
      'Qinisekisa ukuthi nguwe ukuze uvule i-Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Qinisekisa ukuthi nguwe ukuze uvule Isisefo Sami';

  @override
  String get biometricUnlockVaultTitle => 'Vula Isisefo Sami';

  @override
  String get biometricSavePassword =>
      'Qinisekisa ukuthi nguwe ukuze uqalise ukuvula okusheshayo';

  @override
  String get vaultMoveUnfinishedTitle => 'Isisefo Sami asihanjiswanga';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Isisefo Sami asikwazanga ukuhanjiswa siye endaweni yaso evikelekile ku-app. Akukho okususiwe. Vala i-app bese uyivula futhi ukuze uzame futhi.';

  @override
  String get copyRefused => 'Kungakopishwa umbhalo ovalelwe kuphela.';

  @override
  String get vaultCopyPassword => 'Kopisha iphasiwedi';

  @override
  String get saveFile => 'Londoloza';

  @override
  String get fileSaved => 'Kulondoloziwe.';

  @override
  String get couldNotSaveFile => 'Akukwazekanga ukulondoloza ifayela.';

  @override
  String get unfuzzingFile => 'Kuyavulwa…';

  @override
  String get fileNoPreview =>
      'Leli fayela alikwazi ukuboniswa ku-app. Lilondoloze ukuze ulivule ngenye i-app.';

  @override
  String get basicsFuzzedFilesTitle => 'Amafayela akhiyiwe agcinwe ku-app';

  @override
  String get masterPassword => 'Iphasiwedi enkulu';

  @override
  String get masterPasswordPreviousData =>
      'Le nguqulo isebenzisa iphasiwedi enkulu. Abantu, umlando neSisefo Sami kusuka kunguqulo yokuhlola yangaphambili akukwazi ukuvulwa ngayo, ngakho kuzosuswa. Amafayela owalondolozile ahlala lapho ekhona.';

  @override
  String get accessSetupInterrupted =>
      'Ukusetha akuphelanga ngesikhathi esedlule. Ukhiye wokubuyisa owawubona ngaleso sikhathi ngeke usebenze. Uzothola omusha.';

  @override
  String get masterPasswordFailed =>
      'Okhiye bakho abakwazanga ukwenziwa. Zama futhi.';

  @override
  String get recoveryKeyTitle => 'Ukhiye wokubuyisa';

  @override
  String get recoveryKeySaveFailed => 'Ukhiye wokubuyisa awulondolozwanga.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Ukhiye wokubuyisa we-Fuzzzy Ink\n\n$key\n\nUma ukhohlwa iphasiwedi yakho enkulu, lo khiye ukuvumela ukuthi usethe entsha. Wugcine endaweni ephephile, kude nedivayisi. Ngaphandle kwephasiwedi yakho noma kwalo khiye wokubuyisa, akekho — ngisho nathi — ongabuyisa idatha yakho.\n';
  }

  @override
  String get recoveryKeyField => 'Ukhiye wokubuyisa';

  @override
  String get recoveryKeyTypo =>
      'Lo khiye wokubuyisa unephutha lokubhala. Hlola iqembu ngalinye lezine.';

  @override
  String get recoveryKeyWrong => 'Lo khiye wokubuyisa awuyivuli le app.';

  @override
  String get chatUnlockErase => 'Sula konke uqale phansi';

  @override
  String get eraseTitle => 'Sula konke?';

  @override
  String get eraseMessage =>
      'Abantu bakho, umlando, Isisefo Sami nezilungiselelo kuphuma kule divayisi unomphela. Akukho ukuhlehlisa. Amafayela owalondolozile ahlala lapho ekhona.';

  @override
  String get eraseConfirm => 'Sula konke';

  @override
  String get storageUnavailable =>
      'I-Fuzzzy Ink ayikwazi ukufunda isitoreji sokhiye esivikelekile sale divayisi, ngakho ihlala ikhiyiwe. Zama futhi; uma kuqhubeka kwenzeka, qala kabusha idivayisi.';

  @override
  String get tryAgain => 'Zama futhi';

  @override
  String get appLockNow => 'Khiya i-Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'Isilungiselelo asilondolozwanga.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Vula Isisefo Sami ngephasiwedi yami enkulu';

  @override
  String get vaultRecoverySubmit => 'Vula Isisefo Sami';

  @override
  String get tabHome => 'Ikhaya';

  @override
  String get tabMySafe => 'Isisefo Sami';

  @override
  String get tabSettings => 'Izilungiselelo';

  @override
  String get homeLockTitle => 'Khiya';

  @override
  String get homeLockSubtitle => 'Komuntu oyedwa';

  @override
  String get homeOpenTitle => 'Vula';

  @override
  String get homeOpenSubtitle => 'Okutholile';

  @override
  String get homePeople => 'Abantu';

  @override
  String homePeopleCount(int count) {
    return 'Abantu · $count';
  }

  @override
  String get homeAdd => 'Engeza';

  @override
  String get homeAddPerson => 'Engeza umuntu';

  @override
  String get homeNoOneYet => 'Akekho okwamanje';

  @override
  String get homeLoadError =>
      'Akukwazekanga ukulayisha abantu bakho. Vala i-app bese uyivula futhi.';

  @override
  String get stepYouSendInvite => 'Uthumela isimemo';

  @override
  String get stepTheyReply => 'Bayavuma';

  @override
  String get stepInviteSent => 'Isimemo sithunyelwe';

  @override
  String stepNameReplies(String name) {
    return '$name uyavuma';
  }

  @override
  String get stepLockForEachOther => 'Khiyelanani';

  @override
  String stepsProgress(int step, int total) {
    return 'Isinyathelo $step / $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Isinyathelo $step / $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Kwenziwe: $step';
  }

  @override
  String stepNext(String step) {
    return 'Okulandelayo: $step';
  }

  @override
  String get addSendInvite => 'Thumela isimemo';

  @override
  String get addYouStart => 'Uqala wena';

  @override
  String get addGotInvite => 'Ngithole isimemo';

  @override
  String get addTheyStarted => 'Baqale bona';

  @override
  String get chipWaitingForReply => 'Kulindwe isivumo';

  @override
  String get chipChecked => 'Kuhloliwe';

  @override
  String get chipNotChecked => 'Akuhloliwe';

  @override
  String get personRowWaitingLine => 'Bese ningakhiyelana';

  @override
  String waitNoteReply(String name) {
    return 'Uma $name esevumile, ningakhiyelana imilayezo.';
  }

  @override
  String get waitNoteAnyWay =>
      'Thumela isimemo nganoma iyiphi indlela, ngisho obala. Sihlala siphephile.';

  @override
  String get linkWhy => 'Kungani?';

  @override
  String get linkHow => 'Kanjani?';

  @override
  String get linkMore => 'Okwengeziwe';

  @override
  String get linkOpensExplanation => 'Kuvula incazelo';

  @override
  String get gotIt => 'Ngiyaqonda';

  @override
  String get infoNoResetTitle => 'Kungani kungasethwa kabusha?';

  @override
  String get infoNoResetLine1 =>
      'Iphasiwedi yakho ayilokothi iphume kule foni.';

  @override
  String get infoNoResetLine2 =>
      'Asiyiboni, ngakho akekho ongayisetha kabusha.';

  @override
  String get infoNoResetLine3 =>
      'Ukhiye wakho wokubuyisa uwukuphela kwesipele.';

  @override
  String get infoRecoveryKeyTitle => 'Ukhiye wakho wokubuyisa';

  @override
  String get infoRecoveryKeyLine1 => 'Isipele sakho uma ukhohlwa iphasiwedi.';

  @override
  String get infoRecoveryKeyLine2 => 'Uvula i-Fuzzzy Ink, kanye neSisefo Sami.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Wuphrinte noma uwulondoloze ngaphandle kwale foni. Noma ubani onawo kanye nefoni yakho angavula konke.';

  @override
  String get infoOpensOnceTitle => 'Kungani kanye kuphela?';

  @override
  String get infoOpensOnceLine1 => 'Into ngayinye ekhiyiwe inokhiye wayo.';

  @override
  String get infoOpensOnceLine2 =>
      'Ukuyivula kuqeda ukhiye, kunoma iyiphi ifoni.';

  @override
  String get infoOpensOnceLine3 => 'Ikhophi ihlala emlandweni wakho, ikhiyiwe.';

  @override
  String get infoSafeAnywhereTitle => 'Kuphephile ukuthumela noma kuphi';

  @override
  String get infoSafeAnywhereLine1 => 'Isimemo asikwazi ukuvula lutho.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Isivumo sabo kuphela esinixhumanisayo nobabili.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Bese nihlola izithombe ndawonye, ukuze wazi ukuthi yibo ngempela.';

  @override
  String get infoCheckNumbersTitle => 'Kungani kuhlolwa izinombolo?';

  @override
  String get infoCheckNumbersLine1 =>
      'Noma ubani obone isimemo sakho angasivuma.';

  @override
  String get infoCheckNumbersLine2 =>
      'Izinombolo ezifanayo kuwo womabili amafoni: akekho ongene phakathi.';

  @override
  String get infoFilesTitle => 'Amafayela aya kuphi?';

  @override
  String get infoFilesLine1 => 'I-Fuzzzy Ink igcina ikhophi ekhiyiwe kuphela.';

  @override
  String get infoFilesLine2 =>
      'Okuthi Vula kulibonisa lapha. Akukho okulondolozwayo.';

  @override
  String get infoFilesLine3 =>
      'Okuthi Londoloza kukunika ikhophi ejwayelekile. Kusukela lapho, ukuyivikela kungumsebenzi wakho.';

  @override
  String get infoNoCopyingTitle => 'Kungani kungakopishwa?';

  @override
  String get infoNoCopyingLine1 =>
      'Okuvulayo kuhlala ngaphakathi ku-Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Kungakopishwa umbhalo okhiyiwe kuphela. Uphephile noma kuphi.';

  @override
  String get infoPasswordLockingTitle => 'Ukukhiya ngephasiwedi';

  @override
  String get infoPasswordLockingLine1 => 'Noma ubani onephasiwedi angakuvula.';

  @override
  String get infoPasswordLockingLine2 =>
      'Yisho iphasiwedi. Ungalokothi uyithumele nento ekhiyiwe.';

  @override
  String get infoSafePasswordTitle => 'Iphasiwedi yeSisefo Sami uqobo';

  @override
  String get infoSafePasswordLine1 => 'Enye iphasiwedi ofanele uyikhumbule.';

  @override
  String get infoSafePasswordLine2 =>
      'Uyikhohliwe? Ukhiye wakho wokubuyisa uvula neSisefo Sami.';

  @override
  String get tagNoCopyNoScreenshots => 'Akukopishwa · azikho izithombe-skrini';

  @override
  String get tagNoCopy => 'Akukopishwa';

  @override
  String get lockWhoTitle => 'Kungokabani?';

  @override
  String get lockWithPassword => 'Khiya ngephasiwedi';

  @override
  String get lockNoInviteNeeded => 'Asikho isimemo esidingekayo';

  @override
  String get lockAddPersonFirst => 'Engeza umuntu kuqala';

  @override
  String get orDivider => 'noma';

  @override
  String get openWhatYouGot => 'Vula okutholile';

  @override
  String get openPasteIt => 'Namathisela';

  @override
  String get openPasteItHint => 'Umbhalo okhiyiwe, isimemo noma isivumo';

  @override
  String get openLinksTip =>
      'Amalinki namakhodi e-QR afika lapha. Akukho okuvulekayo uze uthephe okuthi Vula.';

  @override
  String get openNothingToPaste =>
      'Akukho ongakunamathisela. Kopisha umbhalo okhiyiwe kuqala.';

  @override
  String get openLockedWithPassword => 'Kukhiywe ngephasiwedi';

  @override
  String get lockStepWho => 'Ubani';

  @override
  String get lockStepWhat => 'Ini';

  @override
  String lockForName(String name) {
    return 'Khiyela $name';
  }

  @override
  String get lockKindMessage => 'Umlayezo';

  @override
  String get lockKindFile => 'Ifayela';

  @override
  String get lockWriteMessageHint => 'Bhala umlayezo wakho…';

  @override
  String lockOnlyNameOnce(String name) {
    return '$name kuphela ongakuvula, kanye.';
  }

  @override
  String get lockChooseFile => 'Khetha amafayela';

  @override
  String get lockDropHint => 'Noma uwadonsele lapha ekhompyutheni';

  @override
  String get lockChangeFile => 'Shintsha';

  @override
  String get lockPasswordLabel => 'Iphasiwedi yalokhu';

  @override
  String get lockSayPassword => 'Yisho iphasiwedi. Ungayithumeli.';

  @override
  String get lockAction => 'Khiya';

  @override
  String get lockWriteSomethingFirst => 'Bhala okuthile kuqala.';

  @override
  String get lockChooseFileFirst => 'Khetha ifayela kuqala.';

  @override
  String get lockPasswordNotGood => 'Kumele ifike ezingeni elithi Kuhle.';

  @override
  String get lockFailed => 'Akukwazekanga ukukukhiya. Zama futhi.';

  @override
  String get lockStoppedNothingKept => 'Kumisiwe. Akukho okugciniwe.';

  @override
  String get workingLocking => 'Kuyakhiywa';

  @override
  String get workingOpening => 'Kuyavulwa';

  @override
  String get workingStarting => 'Kuyaqala…';

  @override
  String get workingPause => 'Misa kancane';

  @override
  String get workingGoOn => 'Qhubeka';

  @override
  String get workingPaused => 'Kumiswe kancane';

  @override
  String lockedForName(String name) {
    return 'Kukhiyelwe $name';
  }

  @override
  String get lockedWithPassword => 'Kukhiywe ngephasiwedi';

  @override
  String get lockedNowSendIt => 'Manje kuthumele.';

  @override
  String get lockedSentToShareMenu => 'Kuthunyelwe kumenyu yakho yokwabelana.';

  @override
  String get lockedShareAgain => 'Yabelana futhi';

  @override
  String get lockedCopyText => 'Kopisha umbhalo okhiyiwe';

  @override
  String get lockedSaveFile => 'Londoloza ifayela elikhiyiwe';

  @override
  String get flowDone => 'Kwenziwe';

  @override
  String get openChooseFile => 'Khetha amafayela';

  @override
  String get openChooseFileHint => 'Ifayela le-.fuzz elilodwa noma ngaphezulu';

  @override
  String get openReading => 'Kuyafundwa…';

  @override
  String openLinkTitle(String name) {
    return 'Vula umlayezo ovela ku-$name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Vula ifayela elivela ku-$name?';
  }

  @override
  String get openLinkLine =>
      'Kuvuleka kanye, bese kuhlala emlandweni wakho naye.';

  @override
  String get openLinkOpen => 'Vula';

  @override
  String get openLinkNotNow => 'Hhayi manje';

  @override
  String replyLinkTitle(String name) {
    return 'Xhuma no-$name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Xhuma kuphela uma $name ekuthumelele lesi sivumo.';
  }

  @override
  String get replyLinkConnect => 'Xhuma';

  @override
  String get linkWaitsForSafe =>
      'Kunelinki elindile. Izovuleka uma uphuma kule nto yesisefo.';

  @override
  String get fileWaitsForSafe =>
      'Kunefayela elilindile. Lizovuleka uma uphuma kule nto yesisefo.';

  @override
  String openedFromName(String name) {
    return 'Kuvela ku-$name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Manje nje · kugcinwe emlandweni ka-$name';
  }

  @override
  String get openedWithPassword => 'Kuvulwe ngephasiwedi';

  @override
  String get openedNotKept => 'Manje nje · akugcinwanga';

  @override
  String openedInHistoryNow(String name) {
    return 'Manje kusemlandweni ka-$name.';
  }

  @override
  String get openedSaveTip =>
      'Okuthi Londoloza kukunika ikhophi ejwayelekile. Bese iba ngeyakho.';

  @override
  String get openPasswordTitle => 'Iyini iphasiwedi?';

  @override
  String get openPasswordLabel => 'Iphasiwedi';

  @override
  String get openPasswordWrong => 'Ayikuvuli lokhu. Yihlole bese uzama futhi.';

  @override
  String get openErrorAlreadyTitle => 'Kuvuliwe kakade';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Into ngayinye ekhiyiwe ivuleka kanye. Isemlandweni ka-$name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Akuveli kubantu bakho';

  @override
  String get openErrorNotYoursLine => 'Bacele isimemo kuqala.';

  @override
  String get openErrorDamagedTitle => 'Lokhu akuvuleki';

  @override
  String get openErrorDamagedLine =>
      'Kungenzeka kunqamukile, kudala kakhulu noma kungokomunye umuntu. Bacele bakukhiye futhi.';

  @override
  String get openErrorOldTitle => 'Kumdala kakhulu ukuthi kuvulwe';

  @override
  String openErrorOldLine(String name) {
    return 'Cela $name akukhiye futhi.';
  }

  @override
  String get openErrorNewerTitle => 'Kudingeka i-Fuzzzy Ink entsha';

  @override
  String get openErrorNewerLine => 'Buyekeza i-app, bese uzama futhi.';

  @override
  String get openErrorOwnTitle => 'Leso yisimemo sakho';

  @override
  String get openErrorOwnLine => 'Sithumele komunye umuntu.';

  @override
  String get openErrorConnectedTitle => 'Senixhumene kakade';

  @override
  String openErrorConnectedLine(String name) {
    return 'Wena no-$name senixhumene kakade.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Lokhu akuveli ku-Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Vula umbhalo okhiyiwe, isimemo noma isivumo.';

  @override
  String get openErrorArrivingTitle => 'Kusafika';

  @override
  String get openErrorArrivingLine =>
      'Linda kuze kufike ifayela lonke, bese uzama futhi.';

  @override
  String get openErrorResendTitle => 'Leli fayela alivulekanga';

  @override
  String get openErrorResendLine =>
      'Alikwazi ukuvuleka kule foni manje. Bacele balithumele futhi.';

  @override
  String openErrorGoToName(String name) {
    return 'Iya ku-$name';
  }

  @override
  String get openErrorOk => 'Kulungile';

  @override
  String get openFailed => 'Akukwazekanga ukukuvula. Zama futhi.';

  @override
  String get shareTitleInvite => 'Yabelana ngesimemo';

  @override
  String get shareTitleReply => 'Yabelana ngesivumo';

  @override
  String get shareTitleMessage => 'Yabelana ngomlayezo okhiyiwe';

  @override
  String get shareTitleFile => 'Yabelana ngefayela elikhiyiwe';

  @override
  String get shareLineInvite => 'Nganoma iyiphi indlela. Ngisho obala.';

  @override
  String get shareLineReply => 'Nganoma iyiphi indlela oyithandayo.';

  @override
  String shareLineForName(String name) {
    return '$name kuphela ongakuvula.';
  }

  @override
  String get shareLinePassword => 'Badinga iphasiwedi.';

  @override
  String get shareSendLink => 'Thumela ilinki';

  @override
  String get shareSendLinkHint => 'Ivuleka ku-app';

  @override
  String get shareShowQr => 'Bonisa ikhodi ye-QR';

  @override
  String get shareShowQrHint => 'Bayayiskena';

  @override
  String get shareSendFile => 'Thumela njengefayela';

  @override
  String get shareSendFileHint => 'Ifayela elincane';

  @override
  String get shareCopyText => 'Kopisha njengombhalo';

  @override
  String get shareCopyTextHint => 'Uhlala ukhiyiwe noma kuphi';

  @override
  String get shareCopiedStaysLocked => 'Kukopishiwe. Kuhlala kukhiyiwe.';

  @override
  String get qrLabelInvite => 'Isimemo sakho';

  @override
  String get qrLabelReply => 'Isivumo sakho';

  @override
  String get qrLabelMessage => 'Umlayezo okhiyiwe';

  @override
  String qrLetNameScan(String name) {
    return 'Vumela $name ayiskene.';
  }

  @override
  String get qrLetThemScan => 'Bavumele bayiskene.';

  @override
  String get qrSafeToShowAnyone =>
      'Kuphephile ukuyibonisa noma ubani. Isivumo sabo kuphela esinixhumanisayo.';

  @override
  String get qrOnlyRightPerson => 'Yibonise umuntu ofanele kuphela.';

  @override
  String get historyYouLockedMessage => 'Umlayezo owukhiyile';

  @override
  String get historyYouOpenedMessage => 'Umlayezo owuvulile';

  @override
  String historyYouLockedFile(String file) {
    return 'Ifayela olikhiyile: $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Ifayela olivulile: $file';
  }

  @override
  String get historyTapToRead => 'thepha ukuze ufunde';

  @override
  String get historyTapToSee => 'thepha ukuze ubone';

  @override
  String get fileCardLocked => 'Kukhiyiwe';

  @override
  String get fileCardKeptInSafe => 'Kugcinwe kukhiyiwe kuSisefo Sami';

  @override
  String get lockedPreviewLabel =>
      'Inguqulo ekhiyiwe · kuphephile ukuyithumela';

  @override
  String get confirmCopied => 'Kukopishiwe';

  @override
  String get confirmHandedOver => 'Kunikeziwe';

  @override
  String get safetyGridLabel => 'Izinombolo zokuphepha';

  @override
  String lockoutWaitLeft(String time) {
    return 'Linda $time';
  }

  @override
  String get settingsLookAndLanguage => 'Ukubukeka nolimi';

  @override
  String get settingsLook => 'Ukubukeka';

  @override
  String get settingsLanguage => 'Ulimi';

  @override
  String get lookLikeMyPhone => 'Njengefoni yami';

  @override
  String get lookLight => 'Kukhanyayo';

  @override
  String get lookDark => 'Kumnyama';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Abalingiswa abancane bagada isisefo sakho nezinto ezikhiyiwe. Kungokuzijabulisa nje.';

  @override
  String get fuzzzyCastOn =>
      'I-Fuzzzy Cast iyasebenza. Abalindi bakho bayaqapha.';

  @override
  String get softSounds => 'Imisindo ethambile';

  @override
  String get safeLockedTitle => 'Isisefo Sami sikhiyiwe';

  @override
  String get safeLockButton => 'Khiya Isisefo Sami';

  @override
  String get safeOpensWithMaster => 'Sivuleka ngephasiwedi yakho enkulu.';

  @override
  String get safeOpensWithOwn => 'Sivuleka ngephasiwedi yesisefo.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Vula nge-Face ID',
        'touchId': 'Vula nge-Touch ID',
        'fingerprint': 'Vula ngesigxivizo somunwe',
        'face': 'Vula ngobuso',
        'other': 'Vula ngesigxivizo somunwe noma ngobuso',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Sebenzisa iphasiwedi enkulu';

  @override
  String get safeUseSafePassword => 'Sebenzisa iphasiwedi yesisefo';

  @override
  String get safePasswordField => 'Iphasiwedi yesisefo';

  @override
  String get safeOpenButton => 'Vula Isisefo Sami';

  @override
  String get safeUseRecoveryKey => 'Sebenzisa ukhiye wokubuyisa';

  @override
  String get safeWrongPassword => 'Akulungile. Zama futhi.';

  @override
  String get safeTooManyTries => 'Imizamo eminingi kakhulu.';

  @override
  String get safeCouldNotOpen =>
      'Akukwazekanga ukuvula Isisefo Sami. Zama futhi.';

  @override
  String get safeRecoveryTitle => 'Bhala ukhiye wakho wokubuyisa';

  @override
  String get safeRecoveryLine => 'Izikhala nezinhlamvu ezinkulu azinandaba.';

  @override
  String get safeRecoveryNoKey =>
      'Awunawo ukhiye? Khona-ke akukho okungasivula.';

  @override
  String get safeRecoveryNewPassword => 'Iphasiwedi entsha yesisefo';

  @override
  String get safeSearch => 'Sesha';

  @override
  String get safeAllGroups => 'Wonke amaqembu';

  @override
  String get safeNewGroup => 'Iqembu elisha';

  @override
  String get safeEmptyTitle => 'Akukabikho lutho lapha';

  @override
  String get safeEmptyLine => 'Thepha okuthi Engeza.';

  @override
  String get safeNothingFound => 'Akutholakalanga lutho';

  @override
  String get safeTryAnotherWord => 'Zama elinye igama.';

  @override
  String get safeLoadError =>
      'Akukwazekanga ukulayisha Isisefo Sami. Sikhiye bese usivula futhi.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Sizikhiya ngemva kwemizuzu engu-$minutes ungekho';
  }

  @override
  String get safeAdd => 'Engeza';

  @override
  String get safeAddTitle => 'Engeza kuSisefo Sami';

  @override
  String get safeUsername => 'Igama lomsebenzisi noma i-imeyili';

  @override
  String get safeWebsite => 'Iwebhusayithi';

  @override
  String get safeNotes => 'Amanothi';

  @override
  String get safeShowPassword => 'Bonisa iphasiwedi';

  @override
  String get safeHidePassword => 'Fihla iphasiwedi';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Kukopishiwe · kuyasulwa ngemva kuka-$seconds s';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Amaphasiwedi akopishiwe ayasulwa ngemva kwamasekhondi angu-$seconds.';
  }

  @override
  String get safeCleared => 'Kusuliwe.';

  @override
  String get safeCopyOff => 'Ukukopisha kuvaliwe ezilungiselelweni.';

  @override
  String get safeGroup => 'Iqembu';

  @override
  String get safeNoGroup => 'Alikho iqembu';

  @override
  String get safeMove => 'Hambisa';

  @override
  String get safeEdit => 'Hlela';

  @override
  String safeMoreFor(String title) {
    return 'Okwengeziwe: $title';
  }

  @override
  String get safeSaveTip =>
      'Okuthi Londoloza kukunika ikhophi ejwayelekile. Bese iba ngeyakho.';

  @override
  String get safeMoveToGroup => 'Hambisela eqenjini';

  @override
  String safeDeleteTitle(String title) {
    return 'Susa $title?';
  }

  @override
  String get safeDeleteLine =>
      'Kuphuma kuSisefo Sami unomphela. Akukho ukuhlehlisa.';

  @override
  String get safeDeleted => 'Kususiwe kuSisefo Sami.';

  @override
  String safeMovedTo(String group) {
    return 'Kuhanjiswe eqenjini: $group.';
  }

  @override
  String get safeMovedOut => 'Kukhishwe eqenjini lakho.';

  @override
  String get safeSaved => 'Kulondolozwe kuSisefo Sami.';

  @override
  String get safeItemLoadFailed => 'Akukwazekanga ukuvula lokhu. Zama futhi.';

  @override
  String get safeSaveFailed => 'Akukwazekanga ukulondoloza. Zama futhi.';

  @override
  String get safeGroupName => 'Igama leqembu';

  @override
  String get safeGroupHint => 'isib. Umndeni';

  @override
  String get safeAddGroup => 'Engeza iqembu';

  @override
  String get safeNewPasswordTitle => 'Iphasiwedi entsha';

  @override
  String get safeNewNoteTitle => 'Inothi elisha';

  @override
  String get safeNewFileTitle => 'Ifayela elisha';

  @override
  String get safeTitle => 'Isihloko';

  @override
  String get safeTitleHintPassword => 'isib. I-app yasebhange';

  @override
  String get safeTitleHintNote => 'isib. Inombolo yepasipoti';

  @override
  String get safeTitleHintFile => 'isib. Umshwalense wendlu';

  @override
  String get safeOptional => 'akuphoqelekile';

  @override
  String get safeNoteHint => 'Noma yini ofuna ukuyigcina iphephile';

  @override
  String get safeChooseFile => 'Khetha ifayela';

  @override
  String get safeOriginalStays => 'Elangempela lakho lihlala lapho likhona.';

  @override
  String get safeChangeFile => 'Shintsha';

  @override
  String get safeChooseFileFirst => 'Khetha ifayela kuqala.';

  @override
  String get accessWelcomeLine => 'Kukhiye. Yibo kuphela abangakuvula.';

  @override
  String get accessWelcomeTag =>
      'Awekho ama-akhawunti · akukho okuya ku-inthanethi';

  @override
  String get accessStart => 'Qala';

  @override
  String get accessHowItWorks => 'Kusebenza kanjani';

  @override
  String get accessHowAddPerson => 'Engeza umuntu';

  @override
  String get accessHowLockForThem => 'Bakhiyele';

  @override
  String get accessHowTheyOpenOnce => 'Bakuvula, kanye';

  @override
  String get accessWhyOnce => 'Kungani kanye?';

  @override
  String get accessHowTip =>
      'Iphasiwedi enkulu eyodwa ivikela konke. Uyenza ngokulandelayo.';

  @override
  String get accessContinue => 'Qhubeka';

  @override
  String get accessStepPassword => 'Iphasiwedi';

  @override
  String get accessMakeMasterPassword => 'Yenza iphasiwedi enkulu';

  @override
  String get accessTypeItAgain => 'Yibhale futhi';

  @override
  String get accessNoResetBold => 'Akukho ukusetha kabusha.';

  @override
  String get accessNoResetLine =>
      'Uma ulahlekelwa yiyo nokhiye wakho wokubuyisa, konke kuyalahleka.';

  @override
  String get accessUnderstandNoAccess =>
      'Ngiyaqonda: ukungabi nephasiwedi nokhiye kusho ukuthi akukho ukungena.';

  @override
  String get accessPasswordsDontMatch => 'Awakafani okwamanje.';

  @override
  String get accessStrengthWeak => 'Buthakathaka';

  @override
  String get accessStrengthFair => 'Kuphakathi';

  @override
  String get accessStrengthGood => 'Kuhle';

  @override
  String get accessStrengthStrong => 'Kuqinile';

  @override
  String get accessStrengthHintEmpty => 'Icebiso: amagama ambalwa angahleliwe.';

  @override
  String get accessStrengthHintWeak => 'Yenze ibe nde.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Kulula ukuyiqagela. Amagama ambalwa angahleliwe aqine kakhulu. Usengayisebenzisa.';

  @override
  String get accessStrengthHintFair => 'Engeza amanye amagama ambalwa.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Ingaqina kakhulu. Engeza amanye amagama ambalwa. Usengayisebenzisa.';

  @override
  String get accessStrengthHintGood => 'Kunzima ukuyiqagela.';

  @override
  String get accessStrengthHintStrong => 'Kunzima kakhulu ukuyiqagela.';

  @override
  String accessStrengthLabel(String level) {
    return 'Amandla ephasiwedi: $level';
  }

  @override
  String get accessShowPassword => 'Bonisa iphasiwedi';

  @override
  String get accessHidePassword => 'Fihla iphasiwedi';

  @override
  String get accessYourRecoveryKey => 'Ukhiye wakho wokubuyisa';

  @override
  String get accessRecoverySpare => 'Isipele sakho, uma ukhohlwa iphasiwedi.';

  @override
  String get accessPrint => 'Phrinta';

  @override
  String get accessSaveAsFile => 'Londoloza njengefayela';

  @override
  String get accessSaved => 'Kulondoloziwe';

  @override
  String get accessKeepOffPhone =>
      'Ungawugcini kule foni. Noma ubani onawo angavula konke.';

  @override
  String get accessKeptItSafe => 'Ngiwugcine uphephile';

  @override
  String get accessSkipForNow => 'Yeqa okwamanje';

  @override
  String get accessSkipKeyTitle => 'Yeqa ukhiye wokubuyisa?';

  @override
  String get accessSkipKeyMessage =>
      'Uma ukhohlwa iphasiwedi yakho ungenawo, konke kuyalahleka. Ungawenza kamuva ezilungiselelweni.';

  @override
  String get accessSkipKeyKeep => 'Wugcine manje';

  @override
  String get accessSkipKeyAnyway => 'Yeqa noma kunjalo';

  @override
  String get accessPrintPreview => 'Buka ngaphambi kokuphrinta';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · ukhiye wokubuyisa';

  @override
  String get accessPrintLine1 =>
      'Uvula i-Fuzzzy Ink neSisefo Sami uma ukhohlwa iphasiwedi yakho.';

  @override
  String get accessPrintLine2 =>
      'Noma ubani onalo khiye kanye nefoni yakho angavula konke. Wugcine kude nefoni yakho.';

  @override
  String get accessPrintLine3 =>
      'Uma ulahlekelwa iphasiwedi yakho nalo khiye, akukho okungabuyiswa.';

  @override
  String accessPrintMade(String date) {
    return 'Wenziwe: $date. Ukhiye omusha owenziwe ezilungiselelweni uyawumisa lo.';
  }

  @override
  String get accessPrintHint =>
      'Imenyu yokwabelana yefoni yakho iyavuleka. Khetha okuthi Phrinta lapho, hhayi ukulondoloza ezithombeni noma ku-app yamafu.';

  @override
  String get accessPrintHintIos =>
      'Khetha iphrinta. Ukhiye uya ngqo kuyo, kungalondolozwa khophi.';

  @override
  String get accessPrintHintMac =>
      'Iwindi lokuphrinta liyavuleka. Khetha iphrinta yakho, hhayi ukulondoloza njenge-PDF.';

  @override
  String get accessPrintFailed =>
      'Ishidi lokuphrinta alikwazanga ukwenziwa. Zama okuthi Londoloza njengefayela.';

  @override
  String get accessStepQuickUnlock => 'Ukuvula okusheshayo';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Vula nge-Face ID?',
        'touchId': 'Vula nge-Touch ID?',
        'fingerprint': 'Vula ngesigxivizo sakho somunwe?',
        'face': 'Vula ngobuso bakho?',
        'other': 'Vula ngesigxivizo somunwe noma ngobuso?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Iphasiwedi yakho nayo isebenza njalo.';

  @override
  String get accessBioTip => 'Izikhiya ngemva kwemizuzu emihlanu ungekho';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Sebenzisa i-Face ID',
        'touchId': 'Sebenzisa i-Touch ID',
        'fingerprint': 'Sebenzisa isigxivizo somunwe',
        'face': 'Sebenzisa ukuvula ngobuso',
        'other': 'Sebenzisa isigxivizo somunwe noma ubuso',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Hhayi manje';

  @override
  String get accessReadyTitle => 'Usulungile';

  @override
  String get accessAddFirstPerson => 'Engeza umuntu wakho wokuqala';

  @override
  String get accessLookAround => 'Qala ubuke nxazonke';

  @override
  String get accessLockedTitle => 'I-Fuzzzy Ink ikhiyiwe';

  @override
  String get accessWrongPassword => 'Akulungile. Zama futhi.';

  @override
  String get accessTooManyTries => 'Imizamo eminingi kakhulu.';

  @override
  String get accessForgotPassword => 'Ukhohlwe iphasiwedi yakho?';

  @override
  String get accessLinkWaiting =>
      'Kunelinki elindile. Vula i-app ukuze uyivule.';

  @override
  String get accessFileWaiting =>
      'Kunefayela elilindile. Vula i-app ukuze ulivule.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'I-Face ID ishintshile, ngakho ukuvula okusheshayo kuvaliwe. Kuqalise futhi ezilungiselelweni.',
        'touchId':
            'I-Touch ID ishintshile, ngakho ukuvula okusheshayo kuvaliwe. Kuqalise futhi ezilungiselelweni.',
        'fingerprint':
            'Izigxivizo zakho zeminwe zishintshile, ngakho ukuvula okusheshayo kuvaliwe. Kuqalise futhi ezilungiselelweni.',
        'face':
            'Ukuvula kwakho ngobuso kushintshile, ngakho ukuvula okusheshayo kuvaliwe. Kuqalise futhi ezilungiselelweni.',
        'other':
            'Isigxivizo sakho somunwe noma ubuso kushintshile, ngakho ukuvula okusheshayo kuvaliwe. Kuqalise futhi ezilungiselelweni.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Isibuyekezo sivale ukuvula okusheshayo ukuze kuphephe kakhudlwana. Kuqalise futhi ezilungiselelweni.';

  @override
  String get accessRecoveryKeyHeader => 'Ukhiye wokubuyisa';

  @override
  String get accessTypeRecoveryKey => 'Bhala ukhiye wakho wokubuyisa';

  @override
  String get accessSpacesDontMatter =>
      'Izikhala nezinhlamvu ezinkulu azinandaba.';

  @override
  String get accessNoKeyNothing =>
      'Awunawo ukhiye? Khona-ke akukho okungakuvula.';

  @override
  String get accessKeyTooShort =>
      'Ukhiye wokubuyisa unamaqembu angu-8 ezinhlamvu ezine.';

  @override
  String get accessKeyDoesntMatch =>
      'Lowo khiye awufani. Hlola iqembu ngalinye.';

  @override
  String get accessNewMasterPassword => 'Iphasiwedi enkulu entsha';

  @override
  String get accessKeyAccepted => 'Ukhiye wamukelwe.';

  @override
  String get accessSaveNewPassword => 'Londoloza iphasiwedi entsha';

  @override
  String get accessNewPasswordSaved => 'Iphasiwedi enkulu entsha ilondoloziwe.';

  @override
  String get accessSettingsKeepingSafe => 'Ukugcina kuphephile';

  @override
  String get accessChangeIt => 'Yishintshe';

  @override
  String get accessMakeNewOne => 'Yenza omusha';

  @override
  String get accessNoKeyYet => 'Akukabikho';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Isigxivizo somunwe',
        'face': 'Ukuvula ngobuso',
        'other': 'Isigxivizo somunwe noma ubuso',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Akutholakali kule divayisi';

  @override
  String get accessLockTheApp => 'Khiya i-app';

  @override
  String accessLockAfter(String time) {
    return 'Ngemva: $time';
  }

  @override
  String get accessLockNow => 'Khiya manje';

  @override
  String get accessLockAfterTitle =>
      'Khiya i-app ngemva kwesikhathi esingakanani';

  @override
  String get accessRightAway => 'Ngokushesha';

  @override
  String get accessOneMinute => 'Umzuzu owodwa';

  @override
  String get accessFiveMinutes => 'Imizuzu emi-5';

  @override
  String get accessFifteenMinutes => 'Imizuzu eyi-15';

  @override
  String get accessOneHour => 'Ihora elilodwa';

  @override
  String get accessRecommended => 'kunconyiwe';

  @override
  String get accessOpensWith => 'Indlela yokuvula';

  @override
  String get accessItsOwnPassword => 'Iphasiwedi yaso';

  @override
  String get accessCopyPasswords => 'Kopisha amaphasiwedi';

  @override
  String get accessClearsAfter30 => 'Kusulwa ngemva kwamasekhondi angu-30';

  @override
  String get accessOff => 'Kuvaliwe';

  @override
  String get accessSoftSoundsSoon => 'Kuza esibuyekezweni';

  @override
  String get accessHelp => 'Usizo';

  @override
  String get accessHowFuzzzyInkWorks => 'Indlela i-Fuzzzy Ink esebenza ngayo';

  @override
  String get accessPrivacyTermsSupport => 'Ubumfihlo, imigomo nokwesekwa';

  @override
  String get accessOpensYourBrowser => 'Ivula isiphequluli sakho';

  @override
  String get accessBrowserTip =>
      'Ivula isiphequluli sakho. I-app uqobo ayilokothi iye ku-inthanethi.';

  @override
  String get accessDeveloper => 'Unjiniyela';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · inguqulo $version (build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Qalisa i-Face ID',
        'touchId': 'Qalisa i-Touch ID',
        'fingerprint': 'Qalisa isigxivizo somunwe',
        'face': 'Qalisa ukuvula ngobuso',
        'other': 'Qalisa isigxivizo somunwe noma ubuso',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Bhala iphasiwedi yakho enkulu kanye.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'I-Face ID yeSisefo Sami',
        'touchId': 'I-Touch ID yeSisefo Sami',
        'fingerprint': 'Isigxivizo somunwe seSisefo Sami',
        'face': 'Ukuvula ngobuso kweSisefo Sami',
        'other': 'Isigxivizo somunwe noma ubuso kweSisefo Sami',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine => 'Bhala iphasiwedi yeSisefo Sami kanye.';

  @override
  String get accessTurnOn => 'Qalisa';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'I-Face ID iyasebenza.',
        'touchId': 'I-Touch ID iyasebenza.',
        'fingerprint': 'Isigxivizo somunwe siyasebenza.',
        'face': 'Ukuvula ngobuso kuyasebenza.',
        'other': 'Isigxivizo somunwe noma ubuso kuyasebenza.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Iphasiwedi yeSisefo Sami';

  @override
  String get accessChangeMasterPassword => 'Shintsha iphasiwedi enkulu';

  @override
  String get accessCurrentPassword => 'Iphasiwedi yamanje';

  @override
  String get accessNewPassword => 'Iphasiwedi entsha';

  @override
  String get accessRecoveryKeepsWorking =>
      'Ukhiye wakho wokubuyisa uyaqhubeka usebenza.';

  @override
  String get accessChangePassword => 'Shintsha iphasiwedi';

  @override
  String get accessMasterPasswordChanged => 'Iphasiwedi enkulu ishintshiwe.';

  @override
  String get accessMakeNewKey => 'Yenza ukhiye omusha';

  @override
  String get accessOldKeyStops => 'Ukhiye omdala uyayeka ukusebenza.';

  @override
  String get accessSafePasswordToo =>
      'Isisefo Sami sinephasiwedi yaso. Yibhale nayo, ukuze ukhiye omusha uvule Isisefo Sami.';

  @override
  String get accessYourNewKey => 'Ukhiye wakho omusha';

  @override
  String get accessNoPasswordNoKey =>
      'Ukungabi nephasiwedi nokhiye kusho ukuthi akukho ukungena.';

  @override
  String get accessNewKeyKept => 'Ukhiye wakho omusha wokubuyisa usulungisiwe.';

  @override
  String get accessSafeOpensWith => 'Isisefo Sami sivuleka ngalokhu';

  @override
  String get accessSimplestRecommended => 'Kulula kakhulu. Kunconyiwe.';

  @override
  String get accessOneMoreToRemember => 'Enye ofanele uyikhumbule';

  @override
  String get accessSafePassword => 'Iphasiwedi yesisefo';

  @override
  String get accessSaveSafePassword => 'Londoloza iphasiwedi yesisefo';

  @override
  String get accessSafeHasOwnPassword =>
      'Isisefo Sami manje sinephasiwedi yaso.';

  @override
  String get accessSafeGetsNewKey =>
      'Okulandelayo uthola ukhiye omusha wokubuyisa. Uvula Isisefo Sami, futhi ukhiye omdala uyayeka ukusebenza.';

  @override
  String get accessUseMasterPassword => 'Sebenzisa iphasiwedi enkulu';

  @override
  String get accessSafeUsesMaster =>
      'Isisefo Sami siphinde sivuleka ngephasiwedi yakho enkulu.';

  @override
  String get accessSafeNotMadeYet =>
      'Isisefo Sami asikenziwa. Sivule kanye kuthebhu yaso.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Iphasiwedi yakho enkulu, ukuze uqinisekise';

  @override
  String get accessHowOnceTitle => 'Into ngayinye ivuleka kanye';

  @override
  String get accessHowOnceBody =>
      'Ukuvula kuqeda ukhiye wayo. Ikhophi ihlala emlandweni wakho.';

  @override
  String get accessHowHistoryTitle => 'Umlando uhlala kule foni';

  @override
  String get accessHowHistoryBody =>
      'Ukhiywe ngephasiwedi yakho enkulu. Ifoni entsha ayikwazi ukuwufunda. Londoloza umlando womuntu njengefayela ukuze ube nekhophi.';

  @override
  String get accessHowOrderTitle => 'Vula izinto ngokulandelana';

  @override
  String get accessHowOrderBody =>
      'Umlayezo omdala kakhulu ungase ube mdala kakhulu ukuthi uvulwe. Khona-ke bacele bawukhiye futhi.';

  @override
  String get accessHowCheckTitle => 'Ukuhlola umuntu';

  @override
  String get accessHowCheckBody =>
      'Izithombe ezifanayo kuwo womabili amafoni: akekho ongene phakathi. \"Kuhloliwe\" yinothi yakho uqobo.';

  @override
  String get accessHowLinksTitle => 'Amalinki';

  @override
  String get accessHowLinksBody =>
      'Okuza ngemva kuka-# akulokothi kufike kuwebhusayithi yethu.';

  @override
  String get accessHowFilesTitle => 'Amafayela owalondolozayo';

  @override
  String get accessHowFilesBody =>
      'I-app igcina amafayela akhiyiwe kuphela. Ikhophi elondoloziwe ukuyivikela kungumsebenzi wakho.';

  @override
  String get accessHowHoodTitle => 'Okungaphakathi';

  @override
  String get accessHowHoodBody =>
      'Imilayezo isebenzisa i-Olm double ratchet (vodozemac, ehlolwe ngokuzimela): ukhiye omusha emlayezweni ngamunye. Amafayela avalelwa nge-XChaCha20-Poly1305 ngezingcezu. Amaphasiwedi adlula ku-Argon2id. Okhiye bahlala emnyombweni womdabu we-app futhi abalokothi bathunyelwe ndawo.';

  @override
  String get accessMoreAboutEncryption => 'Okwengeziwe mayelana nokubethela';

  @override
  String personMoreFor(String name) {
    return 'Okwengeziwe: $name';
  }

  @override
  String get personNotCheckedLead => 'Akakahlolwa.';

  @override
  String get personNotCheckedAction => 'Hlola izithombe.';

  @override
  String get historyFilterAll => 'Konke';

  @override
  String get historyFilterLocked => 'Okukhiyiwe';

  @override
  String get historyFilterOpened => 'Okuvuliwe';

  @override
  String get historyToday => 'Namuhla';

  @override
  String get historyYesterday => 'Izolo';

  @override
  String get historyEmpty => 'Akukabikho lutho lapha.';

  @override
  String get historyEmptyLocked => 'Akukakhiywa lutho.';

  @override
  String get historyEmptyOpened => 'Akukavulwa lutho.';

  @override
  String get historyStaysLocked => 'Umlando uhlala ukhiyiwe kule foni.';

  @override
  String get historyLoadError => 'Akukwazekanga ukulayisha umlando.';

  @override
  String waitingCardTitle(String name) {
    return 'Kulindwe isivumo sika-$name';
  }

  @override
  String get waitingShareInviteAgain => 'Yabelana ngesimemo futhi';

  @override
  String get waitingGotReply => 'Ngisitholile isivumo';

  @override
  String get personMenuCheckNumbers => 'Hlola izithombe';

  @override
  String get personMenuNotCheckedYet => 'Akakahlolwa';

  @override
  String get personMenuSendReplyAgain => 'Thumela isivumo sami futhi';

  @override
  String get personMenuSaveHistory => 'Londoloza umlando njengefayela';

  @override
  String get personMenuSaveHistoryHint => 'Kukhiywe ngephasiwedi';

  @override
  String personMenuRemove(String name) {
    return 'Susa $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Susa $name?';
  }

  @override
  String get removePersonBody =>
      'Umlando namafayela abo kuphuma kule foni. Akukho ukuhlehlisa.';

  @override
  String get removePersonConfirm => 'Susa';

  @override
  String removePersonDone(String name) {
    return '$name ususiwe.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Akukwazekanga ukususa $name. Zama futhi.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Londoloza umlando ka-$name';
  }

  @override
  String get exportHistoryLine =>
      'Ifayela elilodwa, elikhiywe ngale phasiwedi.';

  @override
  String get exportHistoryPassword => 'Iphasiwedi yefayela';

  @override
  String get exportHistorySave => 'Londoloza ifayela';

  @override
  String get exportHistorySaved => 'Umlando ulondolozwe njengefayela.';

  @override
  String itemForName(String name) {
    return 'Okuka-$name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Ukukhiyile · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Kuvulwe $day · $time';
  }

  @override
  String get itemShareAgain => 'Yabelana futhi';

  @override
  String get itemCopyLocked => 'Kopisha okukhiyiwe';

  @override
  String get itemOnlyLockedKept => 'Kugcinwa ikhophi ekhiyiwe kuphela.';

  @override
  String get itemSave => 'Londoloza';

  @override
  String get itemUnreadable => 'Lo mlayezo awukwazi ukufundwa kule foni.';

  @override
  String get itemDone => 'Kwenziwe';

  @override
  String get inviteStepName => 'Igama';

  @override
  String get inviteStepSend => 'Thumela';

  @override
  String get inviteWhoFor => 'Kungokabani?';

  @override
  String get inviteTheirName => 'Igama labo';

  @override
  String get inviteNameHint => 'isib. Tamar';

  @override
  String get inviteOnlyYouSee => 'Nguwe kuphela olibonayo.';

  @override
  String get inviteMake => 'Yenza isimemo';

  @override
  String get inviteNameTaken => 'Usuvele unomuntu onaleli gama.';

  @override
  String get inviteMakeFailed => 'Akukwazekanga ukwenza isimemo. Zama futhi.';

  @override
  String inviteSendTo(String name) {
    return 'Sithumele ku-$name';
  }

  @override
  String get inviteDoneForNow => 'Kwanele okwamanje';

  @override
  String inviteGotNameReply(String name) {
    return 'Ngithole isivumo sika-$name';
  }

  @override
  String get inviteSharedLine => 'Kuthunyelwe kumenyu yakho yokwabelana.';

  @override
  String get inviteConnecting => 'Kuyaxhunywa…';

  @override
  String get inviteLoadFailed =>
      'Akukwazekanga ukufunda isimemo. Sivale bese usivula futhi.';

  @override
  String get replyOpenTitle => 'Vula isivumo';

  @override
  String get pasteItHint => 'Umbhalo okopishiwe noma ilinki';

  @override
  String get chooseFile => 'Khetha ifayela';

  @override
  String get chooseFileHint => 'Ifayela abalithumele';

  @override
  String get replyNothingToPaste =>
      'Akukho ongakunamathisela. Kopisha isivumo kuqala.';

  @override
  String get inviteNothingToPaste =>
      'Akukho ongakunamathisela. Kopisha isimemo kuqala.';

  @override
  String get notAReply =>
      'Lokho akusona isivumo. Hlola lokho okunamathiselile.';

  @override
  String get couldNotReadFile => 'Akukwazekanga ukufunda lelo fayela.';

  @override
  String get replyNotConnected =>
      'Leso sivumo asinixhumanisanga. Sicele futhi.';

  @override
  String get gotStepOpen => 'Sivule';

  @override
  String get gotStepReply => 'Isivumo';

  @override
  String get gotOpenTitle => 'Vula isimemo';

  @override
  String get gotInviteGood => 'Isimemo silungile.';

  @override
  String get gotInviteOlderApp =>
      'Lesi simemo sivela ku-Fuzzzy Ink endala. Ungahlola lo muntu ngenombolo ephelele kuphela.';

  @override
  String get gotWhoSent => 'Ubani osithumele?';

  @override
  String get gotAccept => 'Vuma';

  @override
  String get gotOwnInviteTitle => 'Leso yisimemo sakho';

  @override
  String get gotOwnInviteLine => 'Sithumele komunye umuntu.';

  @override
  String get gotAlreadyTitle => 'Senixhumene kakade';

  @override
  String get gotAlreadyLine => 'Lesi simemo sesivuliwe kule foni.';

  @override
  String get gotDamagedTitle => 'Lokhu akuvuleki';

  @override
  String get gotDamagedLine =>
      'Kungenzeka kunqamukile noma kungokomunye umuntu. Bacele bakuthumele futhi.';

  @override
  String get gotAcceptFailed => 'Akukwazekanga ukuvuma isimemo. Zama futhi.';

  @override
  String replySendTo(String name) {
    return 'Thumela isivumo sakho ku-$name';
  }

  @override
  String get replySameWay => 'Ngendlela efanayo naleyo isimemo esafika ngayo.';

  @override
  String get replyCheckTip => 'Bese nihlola izithombe ndawonye.';

  @override
  String get stepInviteOpened => 'Isimemo sivuliwe';

  @override
  String get stepYouReply => 'Uyavuma';

  @override
  String connectedWith(String name) {
    return 'Uxhumene no-$name';
  }

  @override
  String isItReally(String name) {
    return 'Ingabe ngempela ngu-$name?';
  }

  @override
  String get checkTogether => 'Hlolani izithombe ndawonye.';

  @override
  String get checkNow => 'Hlola manje';

  @override
  String get checkLater => 'Kamuva';

  @override
  String get twiceTitle => 'Kungenzeka kukhona omunye ovumile';

  @override
  String twiceLine(String name) {
    return 'Isimemo sakho ku-$name sivunywe kabili.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Ungakhiyeli $name lutho okwamanje.';
  }

  @override
  String get twiceNoteRest => 'Hlola izithombe kuqala.';

  @override
  String twiceRemove(String name) {
    return 'Susa $name, bese umema futhi';
  }

  @override
  String get safetyCompare =>
      'Qhathanisani ocingweni, noma nibeke amafoni eceleni.';

  @override
  String get safetySame => 'Izinombolo ezifanayo';

  @override
  String get safetyDifferent => 'Izinombolo ezihlukile';

  @override
  String get safetyMarkNotChecked => 'Maka ngokuthi Akuhloliwe';

  @override
  String safetyCheckedBefore(String name) {
    return 'Wamhlola $name ngaphambilini.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return '$name manje uboniswa ngokuthi Akuhloliwe.';
  }

  @override
  String get safetyLoadFailed =>
      'Akukwazekanga ukufunda izinombolo. Zivale bese uzivula futhi.';

  @override
  String get safetySaveFailed =>
      'Akukwazekanga ukulondoloza lokho. Zama futhi.';

  @override
  String get infoCheckPicturesTitle => 'Kungani kuhlolwa izithombe?';

  @override
  String get infoCheckPicturesLine2 =>
      'Izithombe ezifanayo kuwo womabili amafoni: akekho ongene phakathi.';

  @override
  String get picturesCompare => 'Ocingweni, tshelanani izithombe ezine.';

  @override
  String get picturesSame => 'Izithombe ezifanayo';

  @override
  String get picturesDifferent => 'Izithombe ezihlukile';

  @override
  String picturesWaiting(String name) {
    return 'Izithombe zivela ngemva komlayezo wokuqala ka-$name.';
  }

  @override
  String get picturesBothPhones =>
      'Kufana kuphela uma womabili amafoni ebonisa izithombe ezine.';

  @override
  String picturesWaitingSent(String name) {
    return 'Ingabe $name useke wathumela umlayezo?';
  }

  @override
  String get picturesHeldBackLead =>
      'Khona-ke izithombe bezifanele ukuba lapha.';

  @override
  String get picturesHeldBackRest =>
      'Kungenzeka kukhona umuntu ophakathi. Qhathanisa inombolo ephelele.';

  @override
  String get picturesFullNumberLink =>
      'Kuyimfihlo kakhulu? Qhathanisa inombolo ephelele.';

  @override
  String get picturesFullNumber => 'Qhathanisa inombolo ephelele';

  @override
  String get picturesGridLabel => 'Izithombe zokuphepha';

  @override
  String pictureLabel(int number, String name) {
    return 'Isithombe $number: $name';
  }

  @override
  String get picturesNone =>
      'Azikho izithombe zalokhu kuxhumana. Qhathanisa izinombolo esikhundleni salokho.';

  @override
  String get picturesMismatchTitle => 'Kungenzeka kukhona umuntu ophakathi';

  @override
  String picturesMismatchLine(String name) {
    return 'Imilayezo ka-$name ayihambisani nesimemo osivumile.';
  }

  @override
  String get picturesCompareAgain => 'Qhathanisa futhi';

  @override
  String get picturesLoadFailed =>
      'Akukwazekanga ukulayisha izithombe. Zivale bese uzivula futhi.';

  @override
  String mismatchLead(String name) {
    return 'Ungathumeleli $name lutho.';
  }

  @override
  String get mismatchRest =>
      'Kungenzeka kukhona umuntu ophakathi. Basuse bese ubengeza futhi, kungcono nibonane ubuso nobuso.';

  @override
  String checkedTitle(String name) {
    return 'Ngempela ngu-$name';
  }

  @override
  String get incomingFileUnreadable =>
      'Akukwazekanga ukufunda lelo fayela. Liphinde ulivule lapho likhona.';

  @override
  String get protectionFromStart =>
      'Kuvikelwe nge-quantum kusukela kumlayezo wokuqala.';

  @override
  String get protectionOnLead => 'Kuvikelwe nge-quantum.';

  @override
  String get protectionOnRest => 'Imilayezo yangaphambili ihlala injalo.';

  @override
  String get protectionSendingLead => 'Imilayezo yakho ivikelwe nge-quantum.';

  @override
  String protectionSendingRest(String name) {
    return 'Eka-$name izovikelwa nayo uma evula owodwa wemilayezo yakho.';
  }

  @override
  String get protectionUpgradingLead => 'Ukuvikelwa kwe-quantum kuyavulwa.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Kuzovuleka uma uthumela umlayezo bese $name ephendula.';
  }

  @override
  String get protectionNotYetLead => 'Akukavikelwa nge-quantum.';

  @override
  String protectionNotYetRest(String name) {
    return 'Konke kusasebenza. Kuzovuleka ngokwako uma $name esene-Fuzzzy Ink entsha kakhulu futhi ngamunye wenu ethumele umlayezo.';
  }

  @override
  String get quantumCheckOfferLead => 'Ukuvikelwa kwe-quantum kuvuliwe.';

  @override
  String get quantumCheckOfferAction =>
      'Qhathanisa inombolo entsha ukuze ukuqinisekise.';

  @override
  String get quantumCheckOfferDismiss => 'Hhayi manje';

  @override
  String get safetyNumberV1 =>
      'Inguqulo 1. Uma enye ifoni ibonisa inguqulo 3, ngamunye makathumele umlayezo, bese niqhathanisa futhi. Uma ingaboni nguqulo, qala ubuyekeze zombili ama-app.';

  @override
  String get safetyNumberV3FromStart =>
      'Inguqulo 3. Enye ifoni nayo kumele ibonise inguqulo 3. Uma ibonisa inguqulo 1, ungakumaki njengokuhloliwe: kungenzeka kukhona umuntu ophakathi. Basuse bese ubengeza futhi.';

  @override
  String get safetyNumberV3Upgraded =>
      'Inguqulo 3. Uma enye ifoni isabonisa inguqulo 1, ngamunye makathumele umlayezo, bese niqhathanisa futhi. Kumake njengokuhloliwe kuphela uma zombili zibonisa inguqulo 3 nezinombolo ezifanayo.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Wamhlola $name ngaphambi kokuthi ukuvikelwa kwe-quantum kuvulwe. Qhathanisa lezi zinombolo futhi ukuze ukuqinisekise.';
  }

  @override
  String picturesVersion(int version) {
    return 'Inguqulo $version. Zombili izingcingo kumele zibonise inguqulo efanayo.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Wamhlola $name ngaphambi kokuthi ukuvikelwa kwe-quantum kuvulwe. Qhathanisa inombolo ephelele ukuze ukuqinisekise.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Akuvikelwe nge-quantum';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Imilayezo no-$name manje ivikelwe nge-quantum, ngakho lona awuvulwanga. Cela $name awukhiye futhi.';
  }

  @override
  String get fileUnprotected =>
      'Leli fayela alivikelwe nge-quantum, ngakho alivulwanga. Bacele balikhiye futhi.';

  @override
  String get gotInviteNotProtected =>
      'Lesi simemo sivela ku-Fuzzzy Ink endala. Niqala ngaphandle kokuvikelwa kwe-quantum; kuzovuleka ngokwako uma sebebuyekezile.';

  @override
  String get itemNotQuantumProtected => 'Akuvikelwe nge-quantum';

  @override
  String get accessKeysMissing =>
      'Okhiye be-Fuzzzy Ink abekho esitoreji sokhiye esivikelekile sale divayisi, kodwa izingxoxo zakho noma isisefo sakho kusekhona. Akukho okusuliwe. Zama futhi, noma uqale kabusha idivayisi. Uma okhiye beqhubeka bengekho, akukho okungavulwa lapha, futhi ungakhetha ukusula konke uqale phansi.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Sebenzisa okungenani izinhlamvu ezingu-$count. Amagama ambalwa angahleliwe asebenza kahle.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Iqina kakhulu uma inezinhlamvu ezingu-$count noma ngaphezulu. Amagama ambalwa angahleliwe asebenza kahle. Usengayisebenzisa.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Ifoni ka-$name ikhombisa inombolo entsha kuphela ngemva kokuvula omunye wemilayezo yakho emisha. Qhathanisa ngaleso sikhathi; ngaphambi kwalokho izinombolo zizohluka.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Akukwazanga ukufunda ukuthi le ngxoxo ivikelwe kanjani, ngakho ayikwazi ukumakwa njengehloliwe manje. Buyela emuva bese uvula lesi sikrini futhi.';

  @override
  String get replyDowngraded =>
      'Le mpendulo akulona uhlobo oluvikelwe olwalucelwa yisimemo sakho. Kungenzeka kukhona umuntu phakathi. Ungayisebenzisi; yenza isimemo esisha, kungcono ubuso nobuso.';

  @override
  String get openErrorDowngradedTitle =>
      'Akuyona impendulo evikelwe eyayicelwa yisimemo sakho';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Kungenzeka kukhona umuntu phakathi. Ungayisebenzisi. Uma ungaqinisekile ngo-$name, qhathanisani izinombolo zenu, kungcono ubuso nobuso.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Kungenzeka kudala kakhulu, sekuvuliwe kule foni, noma kungokomunye umuntu.';

  @override
  String get historyNotSavedYet =>
      'Akukwazanga ukungezwa emlandweni manje. Kugcinwe kuphephile futhi kuzongezwa lapho uvula futhi.';

  @override
  String get openErrorKeptTitle => 'Akukavulwa';

  @override
  String get fileKeptInHistory =>
      'Kugcinwe kuphephile. Kuvule emlandweni walowo muntu.';

  @override
  String get eraseFailed =>
      'Akukwazanga ukusula konke. Ukuze uqale kabusha, sula isitoreji se-Fuzzzy Ink kuzilungiselelo zedivayisi, noma ususe uhlelo bese ulufaka futhi.';

  @override
  String get lockTextTooLong =>
      'Lo mbhalo mude kakhulu ukuthi ukhiywe njengomlayezo. Wenze ube mfushane, noma uwulondoloze njengefayela bese ukhiya ifayela.';

  @override
  String get openErrorTooLongLine =>
      'Lo mbhalo mude kunalokho umlayezo okhiyiwe ongaba yikho. Uma ukopishe okungaphezu komlayezo, kopisha umlayezo kuphela. Uma ngempela kungumlayezo owodwa omude, cela umthumeli alondoloze umbhalo njengefayela bese ekhiya lelo fayela.';

  @override
  String get historyTooLargeToKeep =>
      'Lo mlayezo wawumkhulu kakhulu ukuthi ungagcinwa emlandweni.';

  @override
  String dropForName(String name) {
    return 'Ukuze ukhiyele $name, noma uvule.';
  }

  @override
  String get dropUnreadable =>
      'Akukwazekanga ukufunda okudonsele lapha. Kulondoloze kule khompyutha kuqala, bese ukudonsela lapha.';

  @override
  String get filesTitle => 'Amafayela akho';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amafayela angu-$count azokhiywa',
      one: 'Ifayela elingu-1 elizokhiywa',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amafayela angu-$count azovulwa',
      one: 'Ifayela elingu-1 elizovulwa',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Lokhu akusebenziseki';

  @override
  String get filesNotOpened => 'Okungavulwanga';

  @override
  String get filesNotLocked => 'Okungakhiywanga';

  @override
  String get filesAdd => 'Engeza amafayela';

  @override
  String filesRemove(String file) {
    return 'Susa $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amafayela angu-$count abesohlwini kakade.',
      one: 'Ifayela elingu-1 belisohlwini kakade.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Khiya noma uvule amanye amafayela kuqala, noma uwasuse.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Ungakwazi ukukhiyela $name uma senixhumene.';
  }

  @override
  String fileFromOther(String name) {
    return 'Kuvela ku-$name, ngakho kungena emlandweni ka-$name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Umlayezo ovela ku-$name';
  }

  @override
  String get fileInvite => 'Isimemo';

  @override
  String fileReplyFor(String name) {
    return 'Isivumo sesimemo sakho ku-$name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Kunezivumo ezimbili ezehlukene zesimemo sakho ku-$name, ngakho kungenzeka kukhona omunye osivumile. Buza $name ukuthi yisiphi esakhe bese ususa esinye.';
  }

  @override
  String get fileIsFolder => 'Lena yifolda. Engeza amafayela akuyo.';

  @override
  String get fileMissing =>
      'Alisekho lapho. Kungenzeka lishintshelwe kwenye indawo noma lisuliwe.';

  @override
  String get fileOnlyNamedLocked =>
      'Libizwa nge-.fuzz, kodwa i-Fuzzzy Ink ayilikhiyanga.';

  @override
  String get fileStopped => 'Kumisiwe ngaphambi kokuba livulwe.';

  @override
  String get fileNotLocked => 'Akukwazekanga ukukhiya leli. Lizame futhi.';

  @override
  String get fileRead => 'Funda';

  @override
  String fileOpenNamed(String file) {
    return 'Vula $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Londoloza $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Ifayela $position / $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La mafayela angu-$count ngawokuvula, hhayi awokukhiya',
      one: 'Leli fayela ngelokuvula, hhayi elokukhiya',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Khiya noma kunjalo';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amafayela angu-$count akhiyelwe $name',
      one: 'Ifayela elingu-1 likhiyelwe $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amafayela angu-$count akhiywe ngephasiwedi',
      one: 'Ifayela elingu-1 likhiywe ngephasiwedi',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Akukho okukhiyiwe';

  @override
  String lockedOpenTogether(String name) {
    return 'Cela $name awavule wonke kanyekanye, noma avule amadala kakhulu kuqala. Ovula amasha kakhulu kuqala angeke esakwazi ukuvula amadala kakhulu.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yabelana ngamafayela angu-$count akhiyiwe',
      one: 'Yabelana ngefayela elingu-1 elikhiyiwe',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Thumela njengamafayela';

  @override
  String get shareSendFilesHint => 'Wonke kanyekanye';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amafayela angu-$count adinga iphasiwedi',
      one: 'Ifayela elingu-1 lidinga iphasiwedi yalo',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Lokho kuvule amanye awo. Amafayela angu-$count adinga enye iphasiwedi.',
      one: 'Lokho kuvule amanye. Ifayela elingu-1 lidinga enye iphasiwedi.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Akukavulwa. Okudala okuvela ku-$name kumele kuvuleke kuqala.';
  }

  @override
  String get openOlderTitle => 'Kukhona okudala okushodayo';

  @override
  String openOlderMissing(String name) {
    return 'Izinto ezindala ezivela ku-$name azikho lapha. Uma ekuthumele okunye, kuvule kuqala: ngemva kwalokhu, kungenzeka kungabe kusavuleka.';
  }

  @override
  String get openAnyway => 'Vula noma kunjalo';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Amanye amafayela abenegama elifanayo, ngakho angu-$count kuwo awafikanga. Phinda ukhethe lawo, ngalinye ngalinye.',
      one:
          'Amafayela amabili abenegama elifanayo, ngakho kufike elilodwa kuphela. Phinda ukhethe elinye.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'I-app ikhiyeke ngaphambi kokuba amafayela angu-$count aqedwe. Phinda uwakhethe.',
      one:
          'I-app ikhiyeke ngaphambi kokuba ifayela elingu-1 liqedwe. Phinda ulikhethe.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Manje wathumele.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return '$name kuphela ongawavula, ngalinye kanye.';
  }

  @override
  String shareLineFilesForName(String name) {
    return '$name kuphela ongawavula.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Kukhiyelwa $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Kuvulwa okuvela ku-$name';
  }

  @override
  String get queueLockingWithPassword => 'Kukhiywa ngephasiwedi';

  @override
  String get queueOpeningWithPassword => 'Kuvulwa ngephasiwedi';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kusele angu-$count',
      one: 'kusele eli-1',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Kulindile';

  @override
  String get queueGoesOn => 'Ungaphuma kuleli khasi. Amafayela ayaqhubeka.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kukhiywe amafayela angu-$count',
      one: 'Kukhiywe ifayela eli-1',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kuvulwe amafayela angu-$count',
      one: 'Kuvulwe ifayela eli-1',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'angu-$count awenziwanga',
      one: 'eli-1 alenziwanga',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Sula le miphumela';

  @override
  String get queueStoppedBeforeLock => 'Kumisiwe ngaphambi kokukhiywa.';

  @override
  String get queueTakeOffTitle => 'Kususe ohlwini?';

  @override
  String queueTakeOffLine(String name) {
    return 'Kunokunye okuvela ku-$name okulinde ukuvulwa. Ngemva kwalokho, kungenzeka ukuthi lokhu, noma okunye okudala okungekho lapha, kungasavuleki.';
  }

  @override
  String get queueKeepOnList => 'Kugcine';

  @override
  String get queueTakeOff => 'Kususe';
}
