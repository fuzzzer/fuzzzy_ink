// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swahili (`sw`).
class FuzzzyInkLocalizationsSw extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsSw([String locale = 'sw']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Rudi';

  @override
  String get failedToCreateChat =>
      'Imeshindwa kumwongeza mtu huyu. Jaribu tena.';

  @override
  String get failedToReadAcceptance => 'Imeshindwa kusoma ukubali.';

  @override
  String get deleteChat => 'Ondoa mtu';

  @override
  String get cancel => 'Ghairi';

  @override
  String get delete => 'Futa';

  @override
  String get copiedToTheClipboard => 'Imenakiliwa kwenye ubao wa kunakili.';

  @override
  String get copy => 'Nakili';

  @override
  String get share => 'Shiriki';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Ungependa kumwondoa $personName?';
  }

  @override
  String get failedToGetAcceptance => 'Imeshindwa kupata ukubali.';

  @override
  String get errorPickingFiles => 'Hitilafu katika kuchagua faili.';

  @override
  String get loading => 'Inapakia';

  @override
  String get failedToProcessFiles => 'Imeshindwa kuchakata faili';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Tayari una mtu mwenye jina hili.';

  @override
  String get open => 'Fungua';

  @override
  String get dropFilesHere => 'Dondosha faili hapa';

  @override
  String get basicEncryption => 'Usimbaji wa Msingi';

  @override
  String get customKey => 'Ufunguo Maalum';

  @override
  String get enterYourSecretKey => 'Weka ufunguo wako wa siri';

  @override
  String get textToEncryptDecrypt => 'Maandishi ya kusimba au kusimbua';

  @override
  String get encryptText => 'Simba Maandishi';

  @override
  String get decryptText => 'Simbua Maandishi';

  @override
  String get result => 'Matokeo';

  @override
  String get processSelectedFiles => 'Chakata Faili Ulizochagua';

  @override
  String get pleaseEnterAKey => 'Tafadhali weka ufunguo';

  @override
  String get pleaseSelectFilesToProcess =>
      'Tafadhali chagua faili za kuchakata';

  @override
  String get anUnknownErrorOccurred => 'Hitilafu isiyojulikana imetokea';

  @override
  String get textAndKeyCannotBeEmpty =>
      'Maandishi na ufunguo haviwezi kuwa tupu';

  @override
  String get encryptionFailed => 'Usimbaji umeshindwa';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Maandishi yaliyosimbwa na ufunguo haviwezi kuwa tupu';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Usimbuaji umeshindwa. Kagua ufunguo wako au maandishi yaliyosimbwa.';

  @override
  String get next => 'Endelea';

  @override
  String get settings => 'Mipangilio';

  @override
  String get invalidLink => 'Kiungo hiki si sahihi au kimeharibika.';

  @override
  String get alreadyConnected => 'Tayari mmeunganishwa!';

  @override
  String get cantAcceptOwnInvitation =>
      'Huwezi kukubali mwaliko wako mwenyewe.';

  @override
  String get chatNotFoundForAcceptance =>
      'Ukubali huu haulingani na mwaliko wowote uliotuma.';

  @override
  String get failedToProcessAcceptance =>
      'Imeshindwa kusoma kiungo hiki cha ukubali.';

  @override
  String get vaultUntitled => 'Bila jina';

  @override
  String get vaultSave => 'Hifadhi';

  @override
  String get vaultPasswords => 'Manenosiri';

  @override
  String get vaultNotes => 'Madokezo';

  @override
  String get vaultFiles => 'Faili';

  @override
  String get vaultFileLabel => 'Faili';

  @override
  String get vaultAll => 'Zote';

  @override
  String get vaultPasswordLabel => 'Nenosiri';

  @override
  String get vaultNoteLabel => 'Dokezo';

  @override
  String get vaultIncorrectPassword => 'Nenosiri si sahihi';

  @override
  String get vaultForgotPassword =>
      'Umesahau nenosiri? Data yako imesimbwa na haiwezi kurejeshwa.';

  @override
  String get unknownError => 'Hitilafu isiyojulikana';

  @override
  String get keyStrengthWeak => 'Dhaifu (Fupi mno)';

  @override
  String get keyStrengthModerate =>
      'Wastani (Fikiria kuongeza nambari au herufi)';

  @override
  String get keyStrengthStrong => 'Imara';

  @override
  String get keyStrengthGood => 'Nzuri';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Inachakata: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Uchakataji Umeshindwa';

  @override
  String get chatUnlockTitle => 'Fungua Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Nenosiri si sahihi';

  @override
  String get chatAuthUnlock => 'Fungua';

  @override
  String get chatAuthResecuringKeys => 'Inalinda funguo zako upya…';

  @override
  String get benchmarkFileEncryption => 'Pima kasi ya kufunga faili (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Hufunga na kufungua faili ya majaribio ya 64 MiB na kuripoti MB/s';

  @override
  String get benchmarkResult => 'Matokeo ya kipimo';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Kusimba: $encrypt MB/s · Kusimbua: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (haimo kwenye MB/s)\n$device · muundo wa $buildMode';
  }

  @override
  String get close => 'Funga';

  @override
  String get chatAuthPasswordTooWeak =>
      'Nenosiri ni dhaifu mno. Tumia refu zaidi lenye herufi, nambari na alama.';

  @override
  String get accessPasswordFirst => 'Andika nenosiri kwanza.';

  @override
  String get biometricNotStrongEnough =>
      'Kufungua kwa alama ya kidole au uso kwenye kifaa hiki si imara vya kutosha kulinda nenosiri lako. Endelea kufungua kwa nenosiri lako.';

  @override
  String get biometricNotTurnedOn => 'Kufungua haraka hakukuwashwa.';

  @override
  String get vaultBiometricInvalidated =>
      'Alama ya kidole au uso wako umebadilika, kwa hivyo kufungua haraka kumezimwa. Kiwashe tena katika Mipangilio.';

  @override
  String get invitationAlreadyUsed => 'Mwaliko huu tayari umetumika.';

  @override
  String get invalidInvitation => 'Mwaliko huu si sahihi au umeharibika.';

  @override
  String get invalidAcceptance => 'Ukubali huu si sahihi au umeharibika.';

  @override
  String get wrongChatBlob => 'Hiki ni cha mtu mwingine.';

  @override
  String get corruptBlob => 'Huu si ujumbe uliofungwa halali.';

  @override
  String get safetyNumberTitle => 'Nambari ya usalama';

  @override
  String safetyNumberVersion(int version) {
    return 'Toleo $version. Mtu mwingine akiona toleo jingine, au asione lolote, sasisheni programu zote mbili kabla ya kulinganisha.';
  }

  @override
  String get wrongPasswordFile =>
      'Nenosiri si sahihi — faili hii haifunguki nalo.';

  @override
  String get fileStillArriving =>
      'Faili hii bado inaandikwa — subiri hadi ifike kikamilifu, kisha ujaribu tena.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Faili hii haiwezi kufunguliwa; mwombe aliyetuma aitume tena.';

  @override
  String get basicsWrongPassword =>
      'Ufunguo si sahihi — maandishi haya hayafunguki nao.';

  @override
  String get forwardSecrecyTitle => 'Hufunguliwa mara moja, kwenye kifaa hiki';

  @override
  String get forwardSecrecyNotice =>
      'Kila ujumbe uliofungwa unaweza kufunguliwa mara moja, kwenye kifaa hiki pekee. Historia yako inabaki kwenye programu — hamisha kumbukumbu ili kuihifadhi nakala. Kifaa kipya hakiwezi kusoma jumbe za zamani.';

  @override
  String get aboutEncryptionTitle => 'Kuhusu usimbaji';

  @override
  String get aboutEncryptionHistoryTitle => 'Historia yako kwenye kifaa hiki';

  @override
  String get aboutEncryptionBodyHistory =>
      'Kila maandishi unayofunga au kufungua huhifadhiwa kwenye programu, yakiwa yamefungwa kwa kila mtu kwa ufunguo ambao kifaa hiki pekee kinao. Nenosiri lako kuu linalinda kila ufunguo: bila hilo, au ufunguo wako wa kurejesha, hakuna kilichohifadhiwa hapa kinachoweza kufunguliwa. Sefu Yangu hufunguka kwa nenosiri kuu au kwa nenosiri lake lenyewe; kuipa nenosiri lake lenyewe pia kunaipa ufunguo mpya na ufunguo mpya wa kurejesha. Faili huhifadhiwa vivyo hivyo: programu huweka faili iliyofungwa pekee na kuifungua kwa muda tu unapoifungua, kuihifadhi au kuishiriki. Faili unayohifadhi au kushiriki ni yako — inatoka kwenye programu kama faili ya kawaida, kwa hivyo ilinde kama faili nyingine yoyote. Programu hujifunga yenyewe baada ya muda wa kutotumika unaouchagua, na inapokaa chinichini kwa muda. Ukiwasha kufungua kwa alama ya kidole au uso, nenosiri lako huhifadhiwa kwenye kifaa hiki ili alama ya kidole au uso wako uweze kulitoa.';

  @override
  String get aboutEncryptionWindowTitle => 'Fungua kwa mpangilio';

  @override
  String get aboutEncryptionBodyWindow =>
      'Programu huweka funguo za jumbe zilizorukwa, lakini si bila kikomo. Ujumbe ulio nyuma zaidi ya jumbe 63 kutoka ule mpya zaidi ambao tayari umefungua kutoka kwa mtu huyo hauwezi kufunguliwa tena — programu itasema ni wa zamani mno — na hazihifadhiwi zaidi ya jumbe 40 zilizorukwa kwa wakati mmoja. Pia huwezi kufungua jumbe zako mwenyewe ulizotuma; ndiyo sababu programu huweka ulichotuma.';

  @override
  String get aboutEncryptionLinksTitle => 'Viungo vya jumbe';

  @override
  String get aboutEncryptionBodyLinks =>
      'Kiungo hubeba ujumbe uliofungwa pekee, baada ya # — sehemu ambayo kivinjari hakitumi kamwe kwa seva yoyote. Kiungo hakifungui chochote chenyewe: programu inaonyesha kimetoka kwa nani na kukifungua tu unapogusa Fungua. Kiungo cha ukubali kinakuunganisha tu unapogusa Unganisha.';

  @override
  String get aboutEncryptionErrorsTitle => 'Maana ya hitilafu';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Tayari imefunguliwa”: ujumbe huu ulifunguliwa kwenye kifaa hiki awali, au ufunguo wake wa mara moja umetoweka — zaidi ya jumbe 40 kabla yake zilirukwa, au mazungumzo yamesonga mbele mizunguko kadhaa tangu hapo — kwa hivyo hauwezi kusomwa hapa kamwe. “Si ujumbe uliofungwa halali”: umeharibika, haujakamilika, au ni wa mtu mwingine — programu haiwezi kutofautisha haya. “Wa zamani mno”: uko nyuma zaidi ya jumbe 63 kutoka ule mpya zaidi ambao tayari umefungua kutoka kwa mtu huyo. “Ufunguo si sahihi” / “Nenosiri si sahihi” (Msingi): ufunguo au nenosiri halilingani, au maandishi au faili imeharibika — programu haiwezi kutofautisha haya pia. Kwa faili, upokeaji unaoshindwa au kughairiwa baada ya kuanza tayari umetumia ufunguo wa mara moja wa faili: mwombe aliyetuma aitume faili tena.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Kila mtu unayeunganishwa naye ana picha nne za usalama na nambari ya usalama ya tarakimu 60, zote zikitokana na funguo za utambulisho za vifaa hivyo viwili. Tajianeni picha hizo kwenye simu, au linganisheni nambari kwa sauti au ana kwa ana: zikilingana, hakuna aliyekaa katikati mlipounganishwa. Aliyekubali mwaliko huona picha baada ya ujumbe wa kwanza kutoka kwa aliyeutuma. “Imekaguliwa” ni dokezo lako mwenyewe kwamba ulifanya hivi — programu haiwezi kukukagulia.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Kwa ndani';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Jumbe hutumia Olm double ratchet (vodozemac, iliyokaguliwa na wataalamu huru) — ufunguo mpya kwa kila ujumbe, ndio unaofanya ujumbe uliofungwa utumike mara moja tu. Faili hufungwa kwa XChaCha20-Poly1305 vipande vipande; faili iliyoharibika hukataliwa na hakuna kinachobaki kwenye diski. Manenosiri hupitia Argon2id. Funguo zako za siri ziko kwenye kiini asilia cha programu na hazitumwi popote kamwe. Hakuna toleo la wavuti: kiini ni msimbo asilia.';

  @override
  String get alreadyReceived =>
      'Faili hii tayari ilipokelewa kwenye kifaa hiki — haiwezi kufunguliwa mara ya pili.';

  @override
  String get fileTooOld =>
      'Faili hii ni ya zamani mno kufunguliwa — jumbe nyingi mpya zaidi zilifunguliwa kwanza.';

  @override
  String get fileCorrupt =>
      'Hii si faili iliyofungwa halali — imeharibika, haijakamilika, au ni ya mtu mwingine.';

  @override
  String get fileCancelled =>
      'Upokeaji ulighairiwa — faili hii haiwezi kufunguliwa kwenye kifaa hiki sasa; mwombe aliyetuma aitume tena.';

  @override
  String get exportChatArchiveFailed =>
      'Imeshindwa kuhifadhi historia kama faili.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Bado hakuna historia ya kuhifadhi.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Fungua Fuzzzy Ink kwanza — historia yako haiwezi kusomwa ikiwa imefungwa.';

  @override
  String get couldNotOpenFile => 'Imeshindwa kufungua faili.';

  @override
  String get privacyPolicy => 'Sera ya faragha';

  @override
  String get termsOfUse => 'Masharti ya matumizi';

  @override
  String get support => 'Usaidizi';

  @override
  String get dataDeletion => 'Kufuta data yako';

  @override
  String get couldNotOpenLink => 'Imeshindwa kufungua kiungo.';

  @override
  String get biometricUnlockChats =>
      'Thibitisha kuwa ni wewe ili kufungua Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Thibitisha kuwa ni wewe ili kufungua Sefu Yangu';

  @override
  String get biometricUnlockVaultTitle => 'Fungua Sefu Yangu';

  @override
  String get biometricSavePassword =>
      'Thibitisha kuwa ni wewe ili kuwasha kufungua haraka';

  @override
  String get vaultMoveUnfinishedTitle => 'Sefu Yangu haikuhamishwa';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Sefu Yangu haikuweza kuhamishiwa mahali pake palipolindwa kwenye programu. Hakuna kilichofutwa. Funga programu na uifungue tena ili ujaribu tena.';

  @override
  String get copyRefused =>
      'Maandishi yaliyofungwa pekee ndiyo yanaweza kunakiliwa.';

  @override
  String get vaultCopyPassword => 'Nakili nenosiri';

  @override
  String get saveFile => 'Hifadhi';

  @override
  String get fileSaved => 'Imehifadhiwa.';

  @override
  String get couldNotSaveFile => 'Imeshindwa kuhifadhi faili.';

  @override
  String get unfuzzingFile => 'Inafungua…';

  @override
  String get fileNoPreview =>
      'Faili hii haiwezi kuonyeshwa kwenye programu. Ihifadhi ili uifungue kwa programu nyingine.';

  @override
  String get basicsFuzzedFilesTitle =>
      'Faili zilizofungwa zilizowekwa kwenye programu';

  @override
  String get masterPassword => 'Nenosiri kuu';

  @override
  String get masterPasswordPreviousData =>
      'Toleo hili linatumia nenosiri kuu. Watu, historia na Sefu Yangu kutoka toleo la majaribio la awali haviwezi kufunguliwa nalo, kwa hivyo vitaondolewa. Faili ulizohifadhi zinabaki zilipo.';

  @override
  String get accessSetupInterrupted =>
      'Usanidi haukukamilika mara ya mwisho. Ufunguo wa kurejesha uliouona wakati huo hautafanya kazi. Utapata mpya.';

  @override
  String get masterPasswordFailed =>
      'Funguo zako hazikuweza kuundwa. Jaribu tena.';

  @override
  String get recoveryKeyTitle => 'Ufunguo wa kurejesha';

  @override
  String get recoveryKeySaveFailed => 'Ufunguo wa kurejesha haukuhifadhiwa.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Ufunguo wa kurejesha wa Fuzzzy Ink\n\n$key\n\nUkisahau nenosiri lako kuu, ufunguo huu unakuruhusu kuweka jipya. Uweke mahali salama, mbali na kifaa. Bila nenosiri lako au ufunguo huu wa kurejesha, hakuna mtu — hata sisi — anayeweza kurejesha data yako.\n';
  }

  @override
  String get recoveryKeyField => 'Ufunguo wa kurejesha';

  @override
  String get recoveryKeyTypo =>
      'Ufunguo huu wa kurejesha una kosa la uandishi. Kagua kila kikundi cha herufi nne.';

  @override
  String get recoveryKeyWrong =>
      'Ufunguo huu wa kurejesha haufungui programu hii.';

  @override
  String get chatUnlockErase => 'Futa kila kitu na uanze upya';

  @override
  String get eraseTitle => 'Ungependa kufuta kila kitu?';

  @override
  String get eraseMessage =>
      'Watu wako, historia, Sefu Yangu na mipangilio vinaondoka kwenye kifaa hiki kabisa. Hakuna kutendua. Faili ulizohifadhi zinabaki zilipo.';

  @override
  String get eraseConfirm => 'Futa kila kitu';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink haiwezi kusoma hifadhi salama ya funguo ya kifaa hiki, kwa hivyo inabaki imefungwa. Jaribu tena; ikiendelea kutokea, zima kifaa na ukiwashe tena.';

  @override
  String get tryAgain => 'Jaribu tena';

  @override
  String get appLockNow => 'Funga Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'Mpangilio haukuhifadhiwa.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Fungua Sefu Yangu kwa nenosiri langu kuu';

  @override
  String get vaultRecoverySubmit => 'Fungua Sefu Yangu';

  @override
  String get tabHome => 'Mwanzo';

  @override
  String get tabMySafe => 'Sefu Yangu';

  @override
  String get tabSettings => 'Mipangilio';

  @override
  String get homeLockTitle => 'Funga';

  @override
  String get homeLockSubtitle => 'Kwa mtu mmoja';

  @override
  String get homeOpenTitle => 'Fungua';

  @override
  String get homeOpenSubtitle => 'Ulichopokea';

  @override
  String get homePeople => 'Watu';

  @override
  String homePeopleCount(int count) {
    return 'Watu · $count';
  }

  @override
  String get homeAdd => 'Ongeza';

  @override
  String get homeAddPerson => 'Ongeza mtu';

  @override
  String get homeNoOneYet => 'Bado hakuna mtu';

  @override
  String get homeLoadError =>
      'Imeshindwa kupakia watu wako. Funga programu na uifungue tena.';

  @override
  String get stepYouSendInvite => 'Unatuma mwaliko';

  @override
  String get stepTheyReply => 'Wanakubali';

  @override
  String get stepInviteSent => 'Mwaliko umetumwa';

  @override
  String stepNameReplies(String name) {
    return '$name anakubali';
  }

  @override
  String get stepLockForEachOther => 'Fungiana';

  @override
  String stepsProgress(int step, int total) {
    return 'Hatua $step kati ya $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Hatua $step kati ya $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Imekamilika: $step';
  }

  @override
  String stepNext(String step) {
    return 'Inayofuata: $step';
  }

  @override
  String get addSendInvite => 'Tuma mwaliko';

  @override
  String get addYouStart => 'Unaanza wewe';

  @override
  String get addGotInvite => 'Nimepata mwaliko';

  @override
  String get addTheyStarted => 'Wameanza wao';

  @override
  String get chipWaitingForReply => 'Inasubiri ukubali';

  @override
  String get chipChecked => 'Imekaguliwa';

  @override
  String get chipNotChecked => 'Haijakaguliwa';

  @override
  String get personRowWaitingLine => 'Kisha mnaweza kufungiana';

  @override
  String waitNoteReply(String name) {
    return '$name akishakubali, mnaweza kufungiana jumbe.';
  }

  @override
  String get waitNoteAnyWay =>
      'Tuma mwaliko kwa njia yoyote, hata hadharani. Unabaki salama.';

  @override
  String get linkWhy => 'Kwa nini?';

  @override
  String get linkHow => 'Vipi?';

  @override
  String get linkMore => 'Zaidi';

  @override
  String get linkOpensExplanation => 'Hufungua maelezo';

  @override
  String get gotIt => 'Nimeelewa';

  @override
  String get infoNoResetTitle => 'Kwa nini hakuna kuweka upya?';

  @override
  String get infoNoResetLine1 =>
      'Nenosiri lako haliondoki kamwe kwenye simu hii.';

  @override
  String get infoNoResetLine2 =>
      'Hatuwezi kuliona, kwa hivyo hakuna mtu anayeweza kuliweka upya.';

  @override
  String get infoNoResetLine3 => 'Ufunguo wako wa kurejesha ndio akiba pekee.';

  @override
  String get infoRecoveryKeyTitle => 'Ufunguo wako wa kurejesha';

  @override
  String get infoRecoveryKeyLine1 => 'Akiba yako ukisahau nenosiri.';

  @override
  String get infoRecoveryKeyLine2 => 'Unafungua Fuzzzy Ink, na Sefu Yangu pia.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Uchapishe au uuhifadhi nje ya simu hii. Yeyote aliye nao pamoja na simu yako anaweza kufungua kila kitu.';

  @override
  String get infoOpensOnceTitle => 'Kwa nini mara moja tu?';

  @override
  String get infoOpensOnceLine1 => 'Kila kitu kilichofungwa kina ufunguo wake.';

  @override
  String get infoOpensOnceLine2 =>
      'Kukifungua kunamaliza ufunguo, kwenye simu yoyote.';

  @override
  String get infoOpensOnceLine3 =>
      'Nakala inabaki kwenye historia yako, ikiwa imefungwa.';

  @override
  String get infoSafeAnywhereTitle => 'Salama kutuma popote';

  @override
  String get infoSafeAnywhereLine1 => 'Mwaliko hauwezi kufungua chochote.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Ukubali wao pekee ndio unaowaunganisha ninyi wawili.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Kisha mnakagua picha pamoja, ili ujue ni wao.';

  @override
  String get infoCheckNumbersTitle => 'Kwa nini ukague nambari?';

  @override
  String get infoCheckNumbersLine1 =>
      'Yeyote aliyeona mwaliko wako angeweza kuukubali.';

  @override
  String get infoCheckNumbersLine2 =>
      'Nambari sawa kwenye simu zote mbili: hakuna aliyeingia katikati.';

  @override
  String get infoFilesTitle => 'Faili huenda wapi?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink huweka nakala iliyofungwa pekee.';

  @override
  String get infoFilesLine2 =>
      'Fungua huionyesha hapa. Hakuna kinachohifadhiwa.';

  @override
  String get infoFilesLine3 =>
      'Hifadhi hukupa nakala ya kawaida. Kuanzia hapo ni jukumu lako kuilinda.';

  @override
  String get infoNoCopyingTitle => 'Kwa nini hakuna kunakili?';

  @override
  String get infoNoCopyingLine1 => 'Unachofungua kinabaki ndani ya Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Maandishi yaliyofungwa pekee ndiyo yanaweza kunakiliwa. Ni salama popote.';

  @override
  String get infoPasswordLockingTitle => 'Kufunga kwa nenosiri';

  @override
  String get infoPasswordLockingLine1 =>
      'Yeyote aliye na nenosiri anaweza kukifungua.';

  @override
  String get infoPasswordLockingLine2 =>
      'Litamke nenosiri. Usilitume kamwe pamoja na kitu kilichofungwa.';

  @override
  String get infoSafePasswordTitle => 'Nenosiri la Sefu Yangu';

  @override
  String get infoSafePasswordLine1 => 'Nenosiri moja zaidi la kukumbuka.';

  @override
  String get infoSafePasswordLine2 =>
      'Umelisahau? Ufunguo wako wa kurejesha hufungua Sefu Yangu pia.';

  @override
  String get tagNoCopyNoScreenshots =>
      'Hakuna kunakili · hakuna picha za skrini';

  @override
  String get tagNoCopy => 'Hakuna kunakili';

  @override
  String get lockWhoTitle => 'Ni kwa ajili ya nani?';

  @override
  String get lockWithPassword => 'Funga kwa nenosiri';

  @override
  String get lockNoInviteNeeded => 'Hakuna haja ya mwaliko';

  @override
  String get lockAddPersonFirst => 'Ongeza mtu kwanza';

  @override
  String get orDivider => 'au';

  @override
  String get openWhatYouGot => 'Fungua ulichopokea';

  @override
  String get openPasteIt => 'Bandika';

  @override
  String get openPasteItHint => 'Maandishi yaliyofungwa, mwaliko au ukubali';

  @override
  String get openLinksTip =>
      'Viungo na misimbo ya QR huja hapa. Hakuna kinachofunguka hadi uguse Fungua.';

  @override
  String get openNothingToPaste =>
      'Hakuna cha kubandika. Nakili maandishi yaliyofungwa kwanza.';

  @override
  String get openLockedWithPassword => 'Imefungwa kwa nenosiri';

  @override
  String get lockStepWho => 'Nani';

  @override
  String get lockStepWhat => 'Nini';

  @override
  String lockForName(String name) {
    return 'Funga kwa ajili ya $name';
  }

  @override
  String get lockKindMessage => 'Ujumbe';

  @override
  String get lockKindFile => 'Faili';

  @override
  String get lockWriteMessageHint => 'Andika ujumbe wako…';

  @override
  String lockOnlyNameOnce(String name) {
    return '$name pekee ndiye anayeweza kuufungua, mara moja.';
  }

  @override
  String get lockChooseFile => 'Chagua faili';

  @override
  String get lockDropHint => 'Au zidondoshe hapa ukiwa kwenye kompyuta';

  @override
  String get lockChangeFile => 'Badilisha';

  @override
  String get lockPasswordLabel => 'Nenosiri la hiki';

  @override
  String get lockSayPassword => 'Litamke nenosiri. Usilitume.';

  @override
  String get lockAction => 'Funga';

  @override
  String get lockWriteSomethingFirst => 'Andika kitu kwanza.';

  @override
  String get lockChooseFileFirst => 'Chagua faili kwanza.';

  @override
  String get lockPasswordNotGood => 'Linahitaji kufika Nzuri.';

  @override
  String get lockFailed => 'Imeshindwa kukifunga. Jaribu tena.';

  @override
  String get lockStoppedNothingKept => 'Imesimamishwa. Hakuna kilichowekwa.';

  @override
  String get workingLocking => 'Inafunga';

  @override
  String get workingOpening => 'Inafungua';

  @override
  String get workingStarting => 'Inaanza…';

  @override
  String get workingPause => 'Sitisha';

  @override
  String get workingGoOn => 'Endelea';

  @override
  String get workingPaused => 'Imesitishwa';

  @override
  String lockedForName(String name) {
    return 'Imefungwa kwa ajili ya $name';
  }

  @override
  String get lockedWithPassword => 'Imefungwa kwa nenosiri';

  @override
  String get lockedNowSendIt => 'Sasa kitume.';

  @override
  String get lockedSentToShareMenu =>
      'Imetumwa kwenye menyu yako ya kushiriki.';

  @override
  String get lockedShareAgain => 'Shiriki tena';

  @override
  String get lockedCopyText => 'Nakili maandishi yaliyofungwa';

  @override
  String get lockedSaveFile => 'Hifadhi faili iliyofungwa';

  @override
  String get flowDone => 'Imekamilika';

  @override
  String get openChooseFile => 'Chagua faili';

  @override
  String get openChooseFileHint => 'Faili moja au zaidi za .fuzz';

  @override
  String get openReading => 'Inasoma…';

  @override
  String openLinkTitle(String name) {
    return 'Ungependa kufungua ujumbe kutoka kwa $name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Ungependa kufungua faili kutoka kwa $name?';
  }

  @override
  String get openLinkLine =>
      'Unafunguka mara moja, kisha unabaki kwenye historia yako naye.';

  @override
  String get openLinkOpen => 'Fungua';

  @override
  String get openLinkNotNow => 'Si sasa';

  @override
  String replyLinkTitle(String name) {
    return 'Ungependa kuunganishwa na $name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Unganisha tu kama $name ndiye aliyekutumia ukubali huu.';
  }

  @override
  String get replyLinkConnect => 'Unganisha';

  @override
  String get linkWaitsForSafe =>
      'Kiungo kinasubiri. Kitafunguka utakapoondoka kwenye kipengee hiki cha sefu.';

  @override
  String get fileWaitsForSafe =>
      'Faili inasubiri. Itafunguka utakapoondoka kwenye kipengee hiki cha sefu.';

  @override
  String openedFromName(String name) {
    return 'Kutoka kwa $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Sasa hivi · imewekwa kwenye historia na $name';
  }

  @override
  String get openedWithPassword => 'Imefunguliwa kwa nenosiri';

  @override
  String get openedNotKept => 'Sasa hivi · haikuwekwa';

  @override
  String openedInHistoryNow(String name) {
    return 'Sasa iko kwenye historia na $name.';
  }

  @override
  String get openedSaveTip =>
      'Hifadhi hukupa nakala ya kawaida. Kisha ni yako.';

  @override
  String get openPasswordTitle => 'Nenosiri ni lipi?';

  @override
  String get openPasswordLabel => 'Nenosiri';

  @override
  String get openPasswordWrong =>
      'Hilo halikifungui. Likague kisha ujaribu tena.';

  @override
  String get openErrorAlreadyTitle => 'Tayari imefunguliwa';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Kila kitu kilichofungwa hufunguka mara moja. Kiko kwenye historia na $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Si kutoka kwa watu wako';

  @override
  String get openErrorNotYoursLine => 'Waombe mwaliko kwanza.';

  @override
  String get openErrorDamagedTitle => 'Haiwezi kufunguliwa';

  @override
  String get openErrorDamagedLine =>
      'Huenda kimekatika, ni cha zamani mno au ni cha mtu mwingine. Waombe wakifunge tena.';

  @override
  String get openErrorOldTitle => 'Ni ya zamani mno kufunguliwa';

  @override
  String openErrorOldLine(String name) {
    return 'Mwombe $name akifunge tena.';
  }

  @override
  String get openErrorNewerTitle => 'Inahitaji Fuzzzy Ink mpya zaidi';

  @override
  String get openErrorNewerLine => 'Sasisha programu, kisha ujaribu tena.';

  @override
  String get openErrorOwnTitle => 'Huo ni mwaliko wako mwenyewe';

  @override
  String get openErrorOwnLine => 'Mtumie mtu mwingine.';

  @override
  String get openErrorConnectedTitle => 'Tayari mmeunganishwa';

  @override
  String openErrorConnectedLine(String name) {
    return 'Wewe na $name tayari mmeunganishwa.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Hiki hakitoki kwa Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Fungua maandishi yaliyofungwa, mwaliko au ukubali.';

  @override
  String get openErrorArrivingTitle => 'Bado inafika';

  @override
  String get openErrorArrivingLine =>
      'Subiri hadi faili ifike kikamilifu, kisha ujaribu tena.';

  @override
  String get openErrorResendTitle => 'Faili hii haikufunguka';

  @override
  String get openErrorResendLine =>
      'Haiwezi kufunguka kwenye simu hii sasa. Waombe waitume tena.';

  @override
  String openErrorGoToName(String name) {
    return 'Nenda kwa $name';
  }

  @override
  String get openErrorOk => 'Sawa';

  @override
  String get openFailed => 'Imeshindwa kukifungua. Jaribu tena.';

  @override
  String get shareTitleInvite => 'Shiriki mwaliko';

  @override
  String get shareTitleReply => 'Shiriki ukubali';

  @override
  String get shareTitleMessage => 'Shiriki ujumbe uliofungwa';

  @override
  String get shareTitleFile => 'Shiriki faili iliyofungwa';

  @override
  String get shareLineInvite => 'Kwa njia yoyote. Hata hadharani.';

  @override
  String get shareLineReply => 'Kwa njia yoyote unayopenda.';

  @override
  String shareLineForName(String name) {
    return '$name pekee ndiye anayeweza kuufungua.';
  }

  @override
  String get shareLinePassword => 'Wanahitaji nenosiri.';

  @override
  String get shareSendLink => 'Tuma kiungo';

  @override
  String get shareSendLinkHint => 'Hufunguka kwenye programu';

  @override
  String get shareShowQr => 'Onyesha msimbo wa QR';

  @override
  String get shareShowQrHint => 'Wanauchanganua';

  @override
  String get shareSendFile => 'Tuma kama faili';

  @override
  String get shareSendFileHint => 'Faili ndogo';

  @override
  String get shareCopyText => 'Nakili kama maandishi';

  @override
  String get shareCopyTextHint => 'Hubaki imefungwa popote';

  @override
  String get shareCopiedStaysLocked => 'Imenakiliwa. Inabaki imefungwa.';

  @override
  String get qrLabelInvite => 'Mwaliko wako';

  @override
  String get qrLabelReply => 'Ukubali wako';

  @override
  String get qrLabelMessage => 'Ujumbe uliofungwa';

  @override
  String qrLetNameScan(String name) {
    return 'Mwache $name auchanganue huu.';
  }

  @override
  String get qrLetThemScan => 'Waache wauchanganue huu.';

  @override
  String get qrSafeToShowAnyone =>
      'Ni salama kumwonyesha mtu yeyote. Ukubali wao pekee ndio unaowaunganisha.';

  @override
  String get qrOnlyRightPerson => 'Mwonyeshe mtu sahihi pekee.';

  @override
  String get historyYouLockedMessage => 'Ulifunga ujumbe';

  @override
  String get historyYouOpenedMessage => 'Ulifungua ujumbe';

  @override
  String historyYouLockedFile(String file) {
    return 'Ulifunga $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Ulifungua $file';
  }

  @override
  String get historyTapToRead => 'gusa ili usome';

  @override
  String get historyTapToSee => 'gusa ili uone';

  @override
  String get fileCardLocked => 'Imefungwa';

  @override
  String get fileCardKeptInSafe => 'Imewekwa ikiwa imefungwa katika Sefu Yangu';

  @override
  String get lockedPreviewLabel => 'Toleo lililofungwa · salama kutuma';

  @override
  String get confirmCopied => 'Imenakiliwa';

  @override
  String get confirmHandedOver => 'Imekabidhiwa';

  @override
  String get safetyGridLabel => 'Nambari za usalama';

  @override
  String lockoutWaitLeft(String time) {
    return 'Subiri $time';
  }

  @override
  String get settingsLookAndLanguage => 'Mwonekano na lugha';

  @override
  String get settingsLook => 'Mwonekano';

  @override
  String get settingsLanguage => 'Lugha';

  @override
  String get lookLikeMyPhone => 'Kama simu yangu';

  @override
  String get lookLight => 'Mwanga';

  @override
  String get lookDark => 'Giza';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Wahusika wadogo hulinda sefu na kufuli zako. Ni kwa burudani tu.';

  @override
  String get fuzzzyCastOn => 'Fuzzzy Cast imewashwa. Walinzi wako wako zamu.';

  @override
  String get softSounds => 'Sauti laini';

  @override
  String get safeLockedTitle => 'Sefu Yangu imefungwa';

  @override
  String get safeLockButton => 'Funga Sefu Yangu';

  @override
  String get safeOpensWithMaster => 'Hufunguka kwa nenosiri lako kuu.';

  @override
  String get safeOpensWithOwn => 'Hufunguka kwa nenosiri la sefu yako.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Fungua kwa Face ID',
        'touchId': 'Fungua kwa Touch ID',
        'fingerprint': 'Fungua kwa alama ya kidole',
        'face': 'Fungua kwa uso',
        'other': 'Fungua kwa alama ya kidole au uso',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Tumia nenosiri kuu';

  @override
  String get safeUseSafePassword => 'Tumia nenosiri la sefu';

  @override
  String get safePasswordField => 'Nenosiri la sefu';

  @override
  String get safeOpenButton => 'Fungua Sefu Yangu';

  @override
  String get safeUseRecoveryKey => 'Tumia ufunguo wa kurejesha';

  @override
  String get safeWrongPassword => 'Si sahihi. Jaribu tena.';

  @override
  String get safeTooManyTries => 'Majaribio mengi mno.';

  @override
  String get safeCouldNotOpen => 'Imeshindwa kufungua Sefu Yangu. Jaribu tena.';

  @override
  String get safeRecoveryTitle => 'Andika ufunguo wako wa kurejesha';

  @override
  String get safeRecoveryLine => 'Nafasi na herufi kubwa hazijalishi.';

  @override
  String get safeRecoveryNoKey =>
      'Huna ufunguo? Basi hakuna kinachoweza kuifungua.';

  @override
  String get safeRecoveryNewPassword => 'Nenosiri jipya la sefu';

  @override
  String get safeSearch => 'Tafuta';

  @override
  String get safeAllGroups => 'Vikundi vyote';

  @override
  String get safeNewGroup => 'Kikundi kipya';

  @override
  String get safeEmptyTitle => 'Bado hakuna kitu hapa';

  @override
  String get safeEmptyLine => 'Gusa Ongeza.';

  @override
  String get safeNothingFound => 'Hakuna kilichopatikana';

  @override
  String get safeTryAnotherWord => 'Jaribu neno jingine.';

  @override
  String get safeLoadError =>
      'Imeshindwa kupakia Sefu Yangu. Ifunge na uifungue tena.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Hujifunga baada ya dakika $minutes bila kutumika';
  }

  @override
  String get safeAdd => 'Ongeza';

  @override
  String get safeAddTitle => 'Ongeza kwenye Sefu Yangu';

  @override
  String get safeUsername => 'Jina la mtumiaji au barua pepe';

  @override
  String get safeWebsite => 'Tovuti';

  @override
  String get safeNotes => 'Madokezo';

  @override
  String get safeShowPassword => 'Onyesha nenosiri';

  @override
  String get safeHidePassword => 'Ficha nenosiri';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Imenakiliwa · itafutwa baada ya sekunde $seconds';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Manenosiri yaliyonakiliwa hufutwa baada ya sekunde $seconds.';
  }

  @override
  String get safeCleared => 'Imefutwa.';

  @override
  String get safeCopyOff => 'Kunakili kumezimwa katika Mipangilio.';

  @override
  String get safeGroup => 'Kikundi';

  @override
  String get safeNoGroup => 'Hakuna kikundi';

  @override
  String get safeMove => 'Hamisha';

  @override
  String get safeEdit => 'Hariri';

  @override
  String safeMoreFor(String title) {
    return 'Zaidi kwa $title';
  }

  @override
  String get safeSaveTip => 'Hifadhi hukupa nakala ya kawaida. Kisha ni yako.';

  @override
  String get safeMoveToGroup => 'Hamishia kwenye kikundi';

  @override
  String safeDeleteTitle(String title) {
    return 'Ungependa kufuta $title?';
  }

  @override
  String get safeDeleteLine =>
      'Kinaondoka kwenye Sefu Yangu kabisa. Hakuna kutendua.';

  @override
  String get safeDeleted => 'Kimefutwa kutoka Sefu Yangu.';

  @override
  String safeMovedTo(String group) {
    return 'Kimehamishiwa $group.';
  }

  @override
  String get safeMovedOut => 'Kimeondolewa kwenye kikundi chake.';

  @override
  String get safeSaved => 'Kimehifadhiwa katika Sefu Yangu.';

  @override
  String get safeItemLoadFailed => 'Imeshindwa kufungua hiki. Jaribu tena.';

  @override
  String get safeSaveFailed => 'Imeshindwa kuhifadhi. Jaribu tena.';

  @override
  String get safeGroupName => 'Jina la kikundi';

  @override
  String get safeGroupHint => 'k.m. Familia';

  @override
  String get safeAddGroup => 'Ongeza kikundi';

  @override
  String get safeNewPasswordTitle => 'Nenosiri jipya';

  @override
  String get safeNewNoteTitle => 'Dokezo jipya';

  @override
  String get safeNewFileTitle => 'Faili mpya';

  @override
  String get safeTitle => 'Kichwa';

  @override
  String get safeTitleHintPassword => 'k.m. Programu ya benki';

  @override
  String get safeTitleHintNote => 'k.m. Nambari ya pasipoti';

  @override
  String get safeTitleHintFile => 'k.m. Bima ya nyumba';

  @override
  String get safeOptional => 'si lazima';

  @override
  String get safeNoteHint => 'Chochote cha kuweka salama';

  @override
  String get safeChooseFile => 'Chagua faili';

  @override
  String get safeOriginalStays => 'Faili yako asili inabaki ilipo.';

  @override
  String get safeChangeFile => 'Badilisha';

  @override
  String get safeChooseFileFirst => 'Chagua faili kwanza.';

  @override
  String get accessWelcomeLine =>
      'Kifunge. Wao pekee ndio wanaoweza kukifungua.';

  @override
  String get accessWelcomeTag =>
      'Hakuna akaunti · hakuna kinachoenda mtandaoni';

  @override
  String get accessStart => 'Anza';

  @override
  String get accessHowItWorks => 'Jinsi inavyofanya kazi';

  @override
  String get accessHowAddPerson => 'Ongeza mtu';

  @override
  String get accessHowLockForThem => 'Wafungie';

  @override
  String get accessHowTheyOpenOnce => 'Wanakifungua, mara moja';

  @override
  String get accessWhyOnce => 'Kwa nini mara moja?';

  @override
  String get accessHowTip =>
      'Nenosiri kuu moja linalinda vyote. Utaliunda sasa hivi.';

  @override
  String get accessContinue => 'Endelea';

  @override
  String get accessStepPassword => 'Nenosiri';

  @override
  String get accessMakeMasterPassword => 'Unda nenosiri kuu';

  @override
  String get accessTypeItAgain => 'Liandike tena';

  @override
  String get accessNoResetBold => 'Hakuna kuweka upya.';

  @override
  String get accessNoResetLine =>
      'Ukilipoteza pamoja na ufunguo wako wa kurejesha, kila kitu kimepotea.';

  @override
  String get accessUnderstandNoAccess =>
      'Ninaelewa: bila nenosiri na bila ufunguo, hakuna kuingia.';

  @override
  String get accessPasswordsDontMatch => 'Bado hayalingani.';

  @override
  String get accessStrengthWeak => 'Dhaifu';

  @override
  String get accessStrengthFair => 'Wastani';

  @override
  String get accessStrengthGood => 'Nzuri';

  @override
  String get accessStrengthStrong => 'Imara';

  @override
  String get accessStrengthHintEmpty => 'Kidokezo: maneno machache ya nasibu.';

  @override
  String get accessStrengthHintWeak => 'Liongeze urefu.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Ni rahisi kubahatisha. Maneno machache ya nasibu ni imara zaidi. Bado unaweza kulitumia.';

  @override
  String get accessStrengthHintFair => 'Ongeza maneno machache zaidi.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Linaweza kuwa imara zaidi. Ongeza maneno machache zaidi. Bado unaweza kulitumia.';

  @override
  String get accessStrengthHintGood => 'Ni vigumu kubahatisha.';

  @override
  String get accessStrengthHintStrong => 'Ni vigumu sana kubahatisha.';

  @override
  String accessStrengthLabel(String level) {
    return 'Uimara wa nenosiri: $level';
  }

  @override
  String get accessShowPassword => 'Onyesha nenosiri';

  @override
  String get accessHidePassword => 'Ficha nenosiri';

  @override
  String get accessYourRecoveryKey => 'Ufunguo wako wa kurejesha';

  @override
  String get accessRecoverySpare => 'Akiba yako, ukisahau nenosiri.';

  @override
  String get accessPrint => 'Chapisha';

  @override
  String get accessSaveAsFile => 'Hifadhi kama faili';

  @override
  String get accessSaved => 'Imehifadhiwa';

  @override
  String get accessKeepOffPhone =>
      'Uweke nje ya simu hii. Yeyote aliye nao anaweza kufungua kila kitu.';

  @override
  String get accessKeptItSafe => 'Nimeuweka salama';

  @override
  String get accessSkipForNow => 'Ruka kwa sasa';

  @override
  String get accessSkipKeyTitle => 'Ungependa kuruka ufunguo wa kurejesha?';

  @override
  String get accessSkipKeyMessage =>
      'Ukisahau nenosiri lako bila ufunguo huu, kila kitu kinapotea. Unaweza kuunda mmoja baadaye katika Mipangilio.';

  @override
  String get accessSkipKeyKeep => 'Uweke sasa';

  @override
  String get accessSkipKeyAnyway => 'Ruka hata hivyo';

  @override
  String get accessPrintPreview => 'Onyesho la kuchapisha';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · ufunguo wa kurejesha';

  @override
  String get accessPrintLine1 =>
      'Hufungua Fuzzzy Ink na Sefu Yangu ukisahau nenosiri lako.';

  @override
  String get accessPrintLine2 =>
      'Yeyote aliye na ufunguo huu pamoja na simu yako anaweza kufungua kila kitu. Uweke mbali na simu yako.';

  @override
  String get accessPrintLine3 =>
      'Ukipoteza nenosiri lako na ufunguo huu, hakuna kinachoweza kurejeshwa.';

  @override
  String accessPrintMade(String date) {
    return 'Uliundwa $date. Ufunguo mpya kutoka Mipangilio unausimamisha huu.';
  }

  @override
  String get accessPrintHint =>
      'Menyu ya kushiriki ya simu yako itafunguka. Chagua Chapisha hapo, si Hifadhi kwenye Picha wala programu ya wingu.';

  @override
  String get accessPrintHintIos =>
      'Chagua printa. Ufunguo unaenda moja kwa moja kwake, bila nakala kuhifadhiwa.';

  @override
  String get accessPrintHintMac =>
      'Dirisha la kuchapisha litafunguka. Chagua printa yako, si Hifadhi kama PDF.';

  @override
  String get accessPrintFailed =>
      'Karatasi ya kuchapisha haikuweza kuundwa. Jaribu Hifadhi kama faili.';

  @override
  String get accessStepQuickUnlock => 'Kufungua haraka';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Ungependa kufungua kwa Face ID?',
        'touchId': 'Ungependa kufungua kwa Touch ID?',
        'fingerprint': 'Ungependa kufungua kwa alama ya kidole chako?',
        'face': 'Ungependa kufungua kwa uso wako?',
        'other': 'Ungependa kufungua kwa alama ya kidole au uso wako?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Nenosiri lako hufanya kazi kila wakati pia.';

  @override
  String get accessBioTip => 'Hujifunga baada ya dakika 5 bila kutumika';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Tumia Face ID',
        'touchId': 'Tumia Touch ID',
        'fingerprint': 'Tumia alama ya kidole',
        'face': 'Tumia kufungua kwa uso',
        'other': 'Tumia alama ya kidole au uso',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Si sasa';

  @override
  String get accessReadyTitle => 'Uko tayari';

  @override
  String get accessAddFirstPerson => 'Ongeza mtu wako wa kwanza';

  @override
  String get accessLookAround => 'Angalia kwanza';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink imefungwa';

  @override
  String get accessWrongPassword => 'Si sahihi. Jaribu tena.';

  @override
  String get accessTooManyTries => 'Majaribio mengi mno.';

  @override
  String get accessForgotPassword => 'Umesahau nenosiri lako?';

  @override
  String get accessLinkWaiting =>
      'Kiungo kinasubiri. Fungua programu ili ukifungue.';

  @override
  String get accessFileWaiting =>
      'Faili inasubiri. Fungua programu ili uifungue.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID imebadilika, kwa hivyo kufungua haraka kumezimwa. Kiwashe tena katika Mipangilio.',
        'touchId':
            'Touch ID imebadilika, kwa hivyo kufungua haraka kumezimwa. Kiwashe tena katika Mipangilio.',
        'fingerprint':
            'Alama zako za vidole zimebadilika, kwa hivyo kufungua haraka kumezimwa. Kiwashe tena katika Mipangilio.',
        'face':
            'Kufungua kwako kwa uso kumebadilika, kwa hivyo kufungua haraka kumezimwa. Kiwashe tena katika Mipangilio.',
        'other':
            'Alama ya kidole au uso wako umebadilika, kwa hivyo kufungua haraka kumezimwa. Kiwashe tena katika Mipangilio.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Sasisho lilizima kufungua haraka ili kuifanya salama zaidi. Kiwashe tena katika Mipangilio.';

  @override
  String get accessRecoveryKeyHeader => 'Ufunguo wa kurejesha';

  @override
  String get accessTypeRecoveryKey => 'Andika ufunguo wako wa kurejesha';

  @override
  String get accessSpacesDontMatter => 'Nafasi na herufi kubwa hazijalishi.';

  @override
  String get accessNoKeyNothing =>
      'Huna ufunguo? Basi hakuna kinachoweza kuifungua.';

  @override
  String get accessKeyTooShort =>
      'Ufunguo wa kurejesha una vikundi 8 vya herufi 4.';

  @override
  String get accessKeyDoesntMatch =>
      'Ufunguo huo haulingani. Kagua kila kikundi.';

  @override
  String get accessNewMasterPassword => 'Nenosiri kuu jipya';

  @override
  String get accessKeyAccepted => 'Ufunguo umekubaliwa.';

  @override
  String get accessSaveNewPassword => 'Hifadhi nenosiri jipya';

  @override
  String get accessNewPasswordSaved => 'Nenosiri kuu jipya limehifadhiwa.';

  @override
  String get accessSettingsKeepingSafe => 'Kuiweka salama';

  @override
  String get accessChangeIt => 'Libadilishe';

  @override
  String get accessMakeNewOne => 'Unda mpya';

  @override
  String get accessNoKeyYet => 'Bado hakuna';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Alama ya kidole',
        'face': 'Kufungua kwa uso',
        'other': 'Alama ya kidole au uso',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Haipo kwenye kifaa hiki';

  @override
  String get accessLockTheApp => 'Funga programu';

  @override
  String accessLockAfter(String time) {
    return 'Baada ya $time';
  }

  @override
  String get accessLockNow => 'Funga sasa';

  @override
  String get accessLockAfterTitle => 'Funga programu baada ya';

  @override
  String get accessRightAway => 'Mara moja';

  @override
  String get accessOneMinute => 'Dakika 1';

  @override
  String get accessFiveMinutes => 'Dakika 5';

  @override
  String get accessFifteenMinutes => 'Dakika 15';

  @override
  String get accessOneHour => 'Saa 1';

  @override
  String get accessRecommended => 'inapendekezwa';

  @override
  String get accessOpensWith => 'Hufunguka kwa';

  @override
  String get accessItsOwnPassword => 'Nenosiri lake lenyewe';

  @override
  String get accessCopyPasswords => 'Nakili manenosiri';

  @override
  String get accessClearsAfter30 => 'Hufutwa baada ya sekunde 30';

  @override
  String get accessOff => 'Imezimwa';

  @override
  String get accessSoftSoundsSoon => 'Inakuja kwenye sasisho';

  @override
  String get accessHelp => 'Msaada';

  @override
  String get accessHowFuzzzyInkWorks => 'Jinsi Fuzzzy Ink inavyofanya kazi';

  @override
  String get accessPrivacyTermsSupport => 'Faragha, masharti na usaidizi';

  @override
  String get accessOpensYourBrowser => 'Hufungua kivinjari chako';

  @override
  String get accessBrowserTip =>
      'Hufungua kivinjari chako. Programu yenyewe haiendi mtandaoni kamwe.';

  @override
  String get accessDeveloper => 'Msanidi';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · toleo $version (muundo $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Washa Face ID',
        'touchId': 'Washa Touch ID',
        'fingerprint': 'Washa alama ya kidole',
        'face': 'Washa kufungua kwa uso',
        'other': 'Washa alama ya kidole au uso',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Andika nenosiri lako kuu mara moja.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID kwa Sefu Yangu',
        'touchId': 'Touch ID kwa Sefu Yangu',
        'fingerprint': 'Alama ya kidole kwa Sefu Yangu',
        'face': 'Kufungua kwa uso kwa Sefu Yangu',
        'other': 'Alama ya kidole au uso kwa Sefu Yangu',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Andika nenosiri la Sefu Yangu mara moja.';

  @override
  String get accessTurnOn => 'Washa';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID imewashwa.',
        'touchId': 'Touch ID imewashwa.',
        'fingerprint': 'Alama ya kidole imewashwa.',
        'face': 'Kufungua kwa uso kumewashwa.',
        'other': 'Alama ya kidole au uso imewashwa.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Nenosiri la Sefu Yangu';

  @override
  String get accessChangeMasterPassword => 'Badilisha nenosiri kuu';

  @override
  String get accessCurrentPassword => 'Nenosiri la sasa';

  @override
  String get accessNewPassword => 'Nenosiri jipya';

  @override
  String get accessRecoveryKeepsWorking =>
      'Ufunguo wako wa kurejesha unaendelea kufanya kazi.';

  @override
  String get accessChangePassword => 'Badilisha nenosiri';

  @override
  String get accessMasterPasswordChanged => 'Nenosiri kuu limebadilishwa.';

  @override
  String get accessMakeNewKey => 'Unda ufunguo mpya';

  @override
  String get accessOldKeyStops => 'Ufunguo wa zamani unaacha kufanya kazi.';

  @override
  String get accessSafePasswordToo =>
      'Sefu Yangu ina nenosiri lake lenyewe. Liandike pia, ili ufunguo mpya ufungue Sefu Yangu.';

  @override
  String get accessYourNewKey => 'Ufunguo wako mpya';

  @override
  String get accessNoPasswordNoKey =>
      'Bila nenosiri na bila ufunguo, hakuna kuingia.';

  @override
  String get accessNewKeyKept => 'Ufunguo wako mpya wa kurejesha umewekwa.';

  @override
  String get accessSafeOpensWith => 'Sefu Yangu hufunguka kwa';

  @override
  String get accessSimplestRecommended => 'Rahisi zaidi. Inapendekezwa.';

  @override
  String get accessOneMoreToRemember => 'Moja zaidi la kukumbuka';

  @override
  String get accessSafePassword => 'Nenosiri la sefu';

  @override
  String get accessSaveSafePassword => 'Hifadhi nenosiri la sefu';

  @override
  String get accessSafeHasOwnPassword =>
      'Sefu Yangu sasa ina nenosiri lake lenyewe.';

  @override
  String get accessSafeGetsNewKey =>
      'Kisha utapata ufunguo mpya wa kurejesha. Unafungua Sefu Yangu, na ufunguo wa zamani unaacha kufanya kazi.';

  @override
  String get accessUseMasterPassword => 'Tumia nenosiri kuu';

  @override
  String get accessSafeUsesMaster =>
      'Sefu Yangu inafunguka kwa nenosiri lako kuu tena.';

  @override
  String get accessSafeNotMadeYet =>
      'Sefu Yangu bado haijaundwa. Ifungue mara moja kutoka kwenye kichupo chake.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Nenosiri lako kuu, ili kuthibitisha';

  @override
  String get accessHowOnceTitle => 'Kila kitu hufunguka mara moja';

  @override
  String get accessHowOnceBody =>
      'Kukifungua kunamaliza ufunguo wake. Nakala inabaki kwenye historia yako.';

  @override
  String get accessHowHistoryTitle => 'Historia inabaki kwenye simu hii';

  @override
  String get accessHowHistoryBody =>
      'Imefungwa kwa nenosiri lako kuu. Simu mpya haiwezi kuisoma. Hifadhi historia ya mtu kama faili ili uweke nakala.';

  @override
  String get accessHowOrderTitle => 'Fungua vitu kwa mpangilio';

  @override
  String get accessHowOrderBody =>
      'Ujumbe wa zamani sana unaweza kuwa wa zamani mno kufunguliwa. Hapo waombe waufunge tena.';

  @override
  String get accessHowCheckTitle => 'Kumkagua mtu';

  @override
  String get accessHowCheckBody =>
      'Picha zilezile kwenye simu zote mbili: hakuna aliyeingia katikati. \"Imekaguliwa\" ni dokezo lako mwenyewe.';

  @override
  String get accessHowLinksTitle => 'Viungo';

  @override
  String get accessHowLinksBody =>
      'Kinachokuja baada ya # hakifiki kamwe kwenye tovuti yetu.';

  @override
  String get accessHowFilesTitle => 'Faili unazohifadhi';

  @override
  String get accessHowFilesBody =>
      'Programu huweka faili zilizofungwa pekee. Nakala iliyohifadhiwa ni jukumu lako kuilinda.';

  @override
  String get accessHowHoodTitle => 'Kwa ndani';

  @override
  String get accessHowHoodBody =>
      'Jumbe hutumia Olm double ratchet (vodozemac, iliyokaguliwa na wataalamu huru): ufunguo mpya kwa kila ujumbe. Faili hufungwa kwa XChaCha20-Poly1305 vipande vipande. Manenosiri hupitia Argon2id. Funguo ziko kwenye kiini asilia cha programu na hazitumwi popote kamwe.';

  @override
  String get accessMoreAboutEncryption => 'Zaidi kuhusu usimbaji';

  @override
  String personMoreFor(String name) {
    return 'Zaidi kwa $name';
  }

  @override
  String get personNotCheckedLead => 'Bado haijakaguliwa.';

  @override
  String get personNotCheckedAction => 'Kagua picha.';

  @override
  String get historyFilterAll => 'Zote';

  @override
  String get historyFilterLocked => 'Zilizofungwa';

  @override
  String get historyFilterOpened => 'Zilizofunguliwa';

  @override
  String get historyToday => 'Leo';

  @override
  String get historyYesterday => 'Jana';

  @override
  String get historyEmpty => 'Bado hakuna kitu hapa.';

  @override
  String get historyEmptyLocked => 'Bado hakuna kilichofungwa.';

  @override
  String get historyEmptyOpened => 'Bado hakuna kilichofunguliwa.';

  @override
  String get historyStaysLocked =>
      'Historia inabaki imefungwa kwenye simu hii.';

  @override
  String get historyLoadError => 'Imeshindwa kupakia historia.';

  @override
  String waitingCardTitle(String name) {
    return 'Inasubiri ukubali wa $name';
  }

  @override
  String get waitingShareInviteAgain => 'Shiriki mwaliko tena';

  @override
  String get waitingGotReply => 'Nimepata ukubali';

  @override
  String get personMenuCheckNumbers => 'Kagua picha';

  @override
  String get personMenuNotCheckedYet => 'Bado haijakaguliwa';

  @override
  String get personMenuSendReplyAgain => 'Tuma ukubali wangu tena';

  @override
  String get personMenuSaveHistory => 'Hifadhi historia kama faili';

  @override
  String get personMenuSaveHistoryHint => 'Imefungwa kwa nenosiri';

  @override
  String personMenuRemove(String name) {
    return 'Mwondoe $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Ungependa kumwondoa $name?';
  }

  @override
  String get removePersonBody =>
      'Historia na faili zao zinaondoka kwenye simu hii. Hakuna kutendua.';

  @override
  String get removePersonConfirm => 'Ondoa';

  @override
  String removePersonDone(String name) {
    return '$name ameondolewa.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Imeshindwa kumwondoa $name. Jaribu tena.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Hifadhi historia ya $name';
  }

  @override
  String get exportHistoryLine => 'Faili moja, iliyofungwa kwa nenosiri hili.';

  @override
  String get exportHistoryPassword => 'Nenosiri la faili';

  @override
  String get exportHistorySave => 'Hifadhi faili';

  @override
  String get exportHistorySaved => 'Historia imehifadhiwa kama faili.';

  @override
  String itemForName(String name) {
    return 'Kwa $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Ulifunga hiki · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Kilifunguliwa $day · $time';
  }

  @override
  String get itemShareAgain => 'Shiriki tena';

  @override
  String get itemCopyLocked => 'Nakili kilichofungwa';

  @override
  String get itemOnlyLockedKept => 'Nakala iliyofungwa pekee ndiyo huwekwa.';

  @override
  String get itemSave => 'Hifadhi';

  @override
  String get itemUnreadable => 'Ujumbe huu hauwezi kusomwa kwenye simu hii.';

  @override
  String get itemDone => 'Imekamilika';

  @override
  String get inviteStepName => 'Jina';

  @override
  String get inviteStepSend => 'Tuma';

  @override
  String get inviteWhoFor => 'Ni kwa ajili ya nani?';

  @override
  String get inviteTheirName => 'Jina lake';

  @override
  String get inviteNameHint => 'k.m. Amina';

  @override
  String get inviteOnlyYouSee => 'Unaliona wewe pekee.';

  @override
  String get inviteMake => 'Unda mwaliko';

  @override
  String get inviteNameTaken => 'Tayari una mtu mwenye jina hili.';

  @override
  String get inviteMakeFailed => 'Imeshindwa kuunda mwaliko. Jaribu tena.';

  @override
  String inviteSendTo(String name) {
    return 'Mtumie $name';
  }

  @override
  String get inviteDoneForNow => 'Imetosha kwa sasa';

  @override
  String inviteGotNameReply(String name) {
    return 'Nimepata ukubali wa $name';
  }

  @override
  String get inviteSharedLine => 'Imetumwa kwenye menyu yako ya kushiriki.';

  @override
  String get inviteConnecting => 'Inaunganisha…';

  @override
  String get inviteLoadFailed =>
      'Imeshindwa kusoma mwaliko. Ufunge na uufungue tena.';

  @override
  String get replyOpenTitle => 'Fungua ukubali';

  @override
  String get pasteItHint => 'Maandishi au kiungo ulichonakili';

  @override
  String get chooseFile => 'Chagua faili';

  @override
  String get chooseFileHint => 'Faili waliyotuma';

  @override
  String get replyNothingToPaste =>
      'Hakuna cha kubandika. Nakili ukubali kwanza.';

  @override
  String get inviteNothingToPaste =>
      'Hakuna cha kubandika. Nakili mwaliko kwanza.';

  @override
  String get notAReply => 'Huo si ukubali. Kagua ulichobandika.';

  @override
  String get couldNotReadFile => 'Imeshindwa kusoma faili hiyo.';

  @override
  String get replyNotConnected => 'Ukubali huo haukuwaunganisha. Uombe tena.';

  @override
  String get gotStepOpen => 'Ufungue';

  @override
  String get gotStepReply => 'Ukubali';

  @override
  String get gotOpenTitle => 'Fungua mwaliko';

  @override
  String get gotInviteGood => 'Mwaliko ni sahihi.';

  @override
  String get gotInviteOlderApp =>
      'Mwaliko huu unatoka kwa Fuzzzy Ink ya zamani. Unaweza kumkagua mtu huyu kwa nambari kamili pekee.';

  @override
  String get gotWhoSent => 'Nani aliyeutuma?';

  @override
  String get gotAccept => 'Kubali';

  @override
  String get gotOwnInviteTitle => 'Huo ni mwaliko wako mwenyewe';

  @override
  String get gotOwnInviteLine => 'Mtumie mtu mwingine.';

  @override
  String get gotAlreadyTitle => 'Tayari mmeunganishwa';

  @override
  String get gotAlreadyLine =>
      'Mwaliko huu tayari umefunguliwa kwenye simu hii.';

  @override
  String get gotDamagedTitle => 'Haiwezi kufunguliwa';

  @override
  String get gotDamagedLine =>
      'Huenda umekatika au ni wa mtu mwingine. Waombe wautume tena.';

  @override
  String get gotAcceptFailed => 'Imeshindwa kukubali mwaliko. Jaribu tena.';

  @override
  String replySendTo(String name) {
    return 'Mtumie $name ukubali wako';
  }

  @override
  String get replySameWay => 'Kwa njia ileile mwaliko ulivyokuja.';

  @override
  String get replyCheckTip => 'Kisha kagueni picha pamoja.';

  @override
  String get stepInviteOpened => 'Mwaliko umefunguliwa';

  @override
  String get stepYouReply => 'Unakubali';

  @override
  String connectedWith(String name) {
    return 'Mmeunganishwa na $name';
  }

  @override
  String isItReally(String name) {
    return 'Ni $name kweli?';
  }

  @override
  String get checkTogether => 'Kagueni picha pamoja.';

  @override
  String get checkNow => 'Kagua sasa';

  @override
  String get checkLater => 'Baadaye';

  @override
  String get twiceTitle => 'Huenda mtu mwingine amekubali';

  @override
  String twiceLine(String name) {
    return 'Mwaliko wako kwa $name ulikubaliwa mara mbili.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Usimfungie $name chochote bado.';
  }

  @override
  String get twiceNoteRest => 'Kagua picha kwanza.';

  @override
  String twiceRemove(String name) {
    return 'Mwondoe $name, alika tena';
  }

  @override
  String get safetyCompare => 'Linganisheni kwenye simu, au kando kwa kando.';

  @override
  String get safetySame => 'Nambari sawa';

  @override
  String get safetyDifferent => 'Nambari tofauti';

  @override
  String get safetyMarkNotChecked => 'Weka alama haijakaguliwa';

  @override
  String safetyCheckedBefore(String name) {
    return 'Ulimkagua $name awali.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return '$name sasa: Haijakaguliwa.';
  }

  @override
  String get safetyLoadFailed =>
      'Imeshindwa kusoma nambari. Zifunge na uzifungue tena.';

  @override
  String get safetySaveFailed => 'Imeshindwa kuhifadhi hilo. Jaribu tena.';

  @override
  String get infoCheckPicturesTitle => 'Kwa nini ukague picha?';

  @override
  String get infoCheckPicturesLine2 =>
      'Picha zilezile kwenye simu zote mbili: hakuna aliyeingia katikati.';

  @override
  String get picturesCompare => 'Kwenye simu, tajianeni picha hizo nne.';

  @override
  String get picturesSame => 'Picha zilezile';

  @override
  String get picturesDifferent => 'Picha tofauti';

  @override
  String picturesWaiting(String name) {
    return 'Picha zitaonekana baada ya ujumbe wa kwanza wa $name.';
  }

  @override
  String get picturesBothPhones =>
      'Ni sawa tu kama simu zote mbili zinaonyesha picha nne.';

  @override
  String picturesWaitingSent(String name) {
    return '$name ameshatuma ujumbe?';
  }

  @override
  String get picturesHeldBackLead => 'Basi picha zingepaswa kuwa hapa.';

  @override
  String get picturesHeldBackRest =>
      'Huenda mtu yuko katikati. Linganisha nambari kamili.';

  @override
  String get picturesFullNumberLink =>
      'Ni siri sana? Linganisha nambari kamili.';

  @override
  String get picturesFullNumber => 'Linganisha nambari kamili';

  @override
  String get picturesGridLabel => 'Picha za usalama';

  @override
  String pictureLabel(int number, String name) {
    return 'Picha $number: $name';
  }

  @override
  String get picturesNone =>
      'Hakuna picha za muunganisho huu. Linganisha nambari badala yake.';

  @override
  String get picturesMismatchTitle => 'Huenda mtu yuko katikati';

  @override
  String picturesMismatchLine(String name) {
    return 'Jumbe za $name hazilingani na mwaliko uliokubali.';
  }

  @override
  String get picturesCompareAgain => 'Linganisha tena';

  @override
  String get picturesLoadFailed =>
      'Imeshindwa kupakia picha. Zifunge na uzifungue tena.';

  @override
  String mismatchLead(String name) {
    return 'Usimtumie $name chochote.';
  }

  @override
  String get mismatchRest =>
      'Huenda mtu yuko katikati. Mwondoe kisha umwongeze tena, ikiwezekana ana kwa ana.';

  @override
  String checkedTitle(String name) {
    return 'Ni $name kweli';
  }

  @override
  String get incomingFileUnreadable =>
      'Imeshindwa kusoma faili hiyo. Ifungue tena kutoka mahali ilipo.';

  @override
  String get protectionFromStart =>
      'Imelindwa kikwantamu tangu ujumbe wa kwanza.';

  @override
  String get protectionOnLead => 'Imelindwa kikwantamu.';

  @override
  String get protectionOnRest => 'Jumbe za awali zinabaki kama zilivyokuwa.';

  @override
  String get protectionSendingLead => 'Jumbe zako zimelindwa kikwantamu.';

  @override
  String protectionSendingRest(String name) {
    return 'Za $name zitalindwa pia mara atakapofungua mojawapo ya zako.';
  }

  @override
  String get protectionUpgradingLead => 'Ulinzi wa kikwantamu unawashwa.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Utawaka mara utakapotuma ujumbe na $name akajibu.';
  }

  @override
  String get protectionNotYetLead => 'Bado haijalindwa kikwantamu.';

  @override
  String protectionNotYetRest(String name) {
    return 'Kila kitu bado kinafanya kazi. Utawaka wenyewe mara $name atakapokuwa na Fuzzzy Ink mpya zaidi na kila mmoja wenu atume ujumbe.';
  }

  @override
  String get quantumCheckOfferLead => 'Ulinzi wa kikwantamu umewashwa.';

  @override
  String get quantumCheckOfferAction =>
      'Linganisha nambari mpya ili kuuthibitisha.';

  @override
  String get quantumCheckOfferDismiss => 'Si sasa';

  @override
  String get safetyNumberV1 =>
      'Toleo 1. Simu nyingine ikionyesha toleo 3, kila mmoja atume ujumbe, kisha linganisheni tena. Isipoonyesha toleo lolote, sasisheni programu zote mbili kwanza.';

  @override
  String get safetyNumberV3FromStart =>
      'Toleo 3. Simu nyingine lazima ionyeshe toleo 3 pia. Ikionyesha toleo 1, usiweke alama ya kukaguliwa: huenda mtu yuko katikati. Mwondoe kisha umwongeze tena.';

  @override
  String get safetyNumberV3Upgraded =>
      'Toleo 3. Simu nyingine ikiwa bado inaonyesha toleo 1, kila mmoja atume ujumbe, kisha linganisheni tena. Weka alama ya kukaguliwa tu zote mbili zinapoonyesha toleo 3 na nambari sawa.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Ulimkagua $name kabla ulinzi wa kikwantamu haujawashwa. Linganisha nambari hizi mara moja zaidi ili kuuthibitisha.';
  }

  @override
  String picturesVersion(int version) {
    return 'Toleo $version. Simu zote mbili lazima zionyeshe toleo moja.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Ulimkagua $name kabla ulinzi wa kikwantamu haujawashwa. Linganisha nambari kamili ili kuuthibitisha.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Haijalindwa kikwantamu';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Jumbe na $name sasa zimelindwa kikwantamu, kwa hivyo huu haukufunguliwa. Mwombe $name aufunge tena.';
  }

  @override
  String get fileUnprotected =>
      'Faili hii haijalindwa kikwantamu, kwa hivyo haikufunguliwa. Waombe waifunge tena.';

  @override
  String get gotInviteNotProtected =>
      'Mwaliko huu unatoka kwa Fuzzzy Ink ya zamani. Mnaanza bila ulinzi wa kikwantamu; utawaka wenyewe mara watakaposasisha.';

  @override
  String get itemNotQuantumProtected => 'Haijalindwa kikwantamu';

  @override
  String get accessKeysMissing =>
      'Funguo za Fuzzzy Ink hazipo kwenye hifadhi salama ya funguo ya kifaa hiki, lakini mazungumzo yako au sefu yako bado ziko hapa. Hakuna kilichofutwa. Jaribu tena, au zima kifaa na ukiwashe tena. Funguo zikiendelea kukosekana, hakuna kitakachofunguka hapa, na unaweza kuchagua kufuta kila kitu na kuanza upya.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Tumia angalau herufi $count. Maneno machache ya nasibu yanafaa.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Ni imara zaidi likiwa na herufi $count au zaidi. Maneno machache ya nasibu yanafaa. Bado unaweza kulitumia.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Simu ya $name inaonyesha nambari mpya tu baada ya kufungua mojawapo ya jumbe zako mpya. Linganisha wakati huo; kabla ya hapo nambari zitatofautiana.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Haikuweza kusoma jinsi mazungumzo haya yanavyolindwa, kwa hivyo hayawezi kuwekwa alama ya kukaguliwa sasa. Rudi nyuma na ufungue skrini hii tena.';

  @override
  String get replyDowngraded =>
      'Jibu hili si aina iliyolindwa ambayo mwaliko wako uliomba. Huenda kuna mtu katikati. Usilitumie; tengeneza mwaliko mpya, ikiwezekana ana kwa ana.';

  @override
  String get openErrorDowngradedTitle =>
      'Si jibu lililolindwa ambalo mwaliko wako uliomba';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Huenda kuna mtu katikati. Usilitumie. Kama huna uhakika kuhusu $name, linganisheni nambari zenu, ikiwezekana ana kwa ana.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Huenda ni cha zamani mno, kimeshafunguliwa kwenye simu hii, au ni cha mtu mwingine.';

  @override
  String get historyNotSavedYet =>
      'Haikuwezekana kuiongeza kwenye historia sasa. Imehifadhiwa salama na itaongezwa utakapofungua tena.';

  @override
  String get openErrorKeptTitle => 'Bado haijafunguliwa';

  @override
  String get fileKeptInHistory =>
      'Imehifadhiwa salama. Ifungue kutoka kwenye historia na mtu huyo.';

  @override
  String get eraseFailed =>
      'Haikuwezekana kufuta kila kitu. Ili kuanza upya, futa hifadhi ya Fuzzzy Ink kwenye mipangilio ya kifaa, au ondoa programu kisha uisakinishe tena.';

  @override
  String get lockTextTooLong =>
      'Maandishi haya ni marefu mno kufungwa kama ujumbe. Yafupishe, au yahifadhi kama faili kisha ufunge faili.';

  @override
  String get openErrorTooLongLine =>
      'Maandishi haya ni marefu kuliko ujumbe uliofungwa unavyoweza kuwa. Ikiwa umenakili zaidi ya ujumbe, nakili ujumbe pekee. Ikiwa kweli ni ujumbe mmoja mrefu, mwombe aliyeutuma ahifadhi maandishi kama faili kisha afunge faili hiyo.';

  @override
  String get historyTooLargeToKeep =>
      'Ujumbe huu ulikuwa mkubwa mno kuhifadhiwa kwenye historia.';

  @override
  String dropForName(String name) {
    return 'Ili kufunga kwa ajili ya $name, au kufungua.';
  }

  @override
  String get dropUnreadable =>
      'Imeshindwa kusoma ulichodondosha. Kihifadhi kwenye kompyuta hii kwanza, kisha ukidondoshe hapa.';

  @override
  String get filesTitle => 'Faili zako';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count za kufunga',
      one: 'Faili 1 ya kufunga',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count za kufungua',
      one: 'Faili 1 ya kufungua',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Hizi haziwezi kutumika';

  @override
  String get filesNotOpened => 'Hazikufunguliwa';

  @override
  String get filesNotLocked => 'Hazikufungwa';

  @override
  String get filesAdd => 'Ongeza faili';

  @override
  String filesRemove(String file) {
    return 'Ondoa $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count tayari zilikuwa kwenye orodha.',
      one: 'Faili 1 tayari ilikuwa kwenye orodha.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Funga au fungua faili nyingine kwanza, au ziondoe.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Unaweza kufunga kwa ajili ya $name mkishaunganishwa.';
  }

  @override
  String fileFromOther(String name) {
    return 'Kutoka kwa $name, kwa hivyo inaingia kwenye historia na $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Ujumbe kutoka kwa $name';
  }

  @override
  String get fileInvite => 'Mwaliko';

  @override
  String fileReplyFor(String name) {
    return 'Ukubali wa mwaliko wako kwa $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Kuna faili mbili tofauti za ukubali wa mwaliko wako kwa $name, kwa hivyo huenda mtu mwingine ameukubali. Mwulize $name ipi ni yake kisha uondoe ile nyingine.';
  }

  @override
  String get fileIsFolder => 'Hii ni folda. Ongeza faili zilizomo ndani yake.';

  @override
  String get fileMissing => 'Haipo tena. Huenda imehamishwa au imefutwa.';

  @override
  String get fileOnlyNamedLocked =>
      'Ina jina la .fuzz, lakini Fuzzzy Ink haikuifunga.';

  @override
  String get fileStopped => 'Imesimamishwa kabla haijafunguliwa.';

  @override
  String get fileNotLocked => 'Imeshindwa kuifunga hii. Jaribu tena.';

  @override
  String get fileRead => 'Soma';

  @override
  String fileOpenNamed(String file) {
    return 'Fungua $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Hifadhi $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Faili $position kati ya $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili hizi $count ni za Fungua, si za Funga',
      one: 'Faili hii ni ya Fungua, si ya Funga',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Funga hata hivyo';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count zimefungwa kwa ajili ya $name',
      one: 'Faili 1 imefungwa kwa ajili ya $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count zimefungwa kwa nenosiri',
      one: 'Faili 1 imefungwa kwa nenosiri',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Hakuna kilichofungwa';

  @override
  String lockedOpenTogether(String name) {
    return 'Mwombe $name azifungue zote pamoja, au ile ya zamani zaidi kwanza. Anayefungua ile mpya zaidi kwanza hawezi tena kufungua ile ya zamani zaidi.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Shiriki faili $count zilizofungwa',
      one: 'Shiriki faili 1 iliyofungwa',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Tuma kama faili';

  @override
  String get shareSendFilesHint => 'Zote pamoja';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count zinahitaji nenosiri',
      one: 'Faili 1 inahitaji nenosiri lake',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Hilo limefungua baadhi. Faili $count zinahitaji nenosiri lingine.',
      one: 'Hilo limefungua zile nyingine. Faili 1 inahitaji nenosiri lingine.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Bado haijafunguliwa. Ya zamani zaidi kutoka kwa $name lazima ifunguke kwanza.';
  }

  @override
  String get openOlderTitle => 'Kitu cha zamani zaidi hakipo';

  @override
  String openOlderMissing(String name) {
    return 'Vitu vya zamani zaidi kutoka kwa $name havipo hapa. Ikiwa alikutumia vingine, vifungue kwanza: baada ya hivi, huenda visifunguke tena.';
  }

  @override
  String get openAnyway => 'Fungua hata hivyo';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Baadhi ya faili zilikuwa na jina moja, kwa hivyo $count kati ya hizo hazikufika. Chagua hizo tena, moja baada ya nyingine.',
      one:
          'Faili mbili zilikuwa na jina moja, kwa hivyo moja pekee ndiyo iliyofika. Chagua ile nyingine tena.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Programu ilifungwa kabla faili $count hazijakamilika. Zichague tena.',
      one: 'Programu ilifungwa kabla faili 1 haijakamilika. Ichague tena.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Sasa zitume.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return '$name pekee ndiye anayeweza kuzifungua, kila moja mara moja.';
  }

  @override
  String shareLineFilesForName(String name) {
    return '$name pekee ndiye anayeweza kuzifungua.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Inafunga kwa ajili ya $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Inafungua kutoka kwa $name';
  }

  @override
  String get queueLockingWithPassword => 'Inafunga kwa nenosiri';

  @override
  String get queueOpeningWithPassword => 'Inafungua kwa nenosiri';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zimebaki $count',
      one: 'imebaki 1',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Inasubiri';

  @override
  String get queueGoesOn =>
      'Unaweza kutoka kwenye ukurasa huu. Faili zitaendelea.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count zimefungwa',
      one: 'Faili 1 imefungwa',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count zimefunguliwa',
      one: 'Faili 1 imefunguliwa',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hazijakamilika',
      one: '1 haijakamilika',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Ondoa matokeo haya';

  @override
  String get queueStoppedBeforeLock => 'Imesimamishwa kabla haijafungwa.';

  @override
  String get queueTakeOffTitle => 'Ungependa kuiondoa kwenye orodha?';

  @override
  String queueTakeOffLine(String name) {
    return 'Faili zaidi kutoka kwa $name zinasubiri kufunguliwa. Baada ya hapo, hii, au nyingine ya zamani zaidi ambayo haipo hapa, huenda isifunguke tena.';
  }

  @override
  String get queueKeepOnList => 'Ibaki';

  @override
  String get queueTakeOff => 'Iondoe';
}
