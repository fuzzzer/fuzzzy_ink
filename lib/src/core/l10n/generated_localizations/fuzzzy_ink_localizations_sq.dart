// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Albanian (`sq`).
class FuzzzyInkLocalizationsSq extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsSq([String locale = 'sq']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Prapa';

  @override
  String get failedToCreateChat => 'Personi nuk u shtua. Provo sërish.';

  @override
  String get failedToReadAcceptance => 'Pranimi nuk u lexua.';

  @override
  String get deleteChat => 'Hiq personin';

  @override
  String get cancel => 'Anulo';

  @override
  String get delete => 'Fshi';

  @override
  String get copiedToTheClipboard => 'U kopjua në kujtesë.';

  @override
  String get copy => 'Kopjo';

  @override
  String get share => 'Ndaj';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Të hiqet $personName?';
  }

  @override
  String get failedToGetAcceptance => 'Pranimi nuk u mor.';

  @override
  String get errorPickingFiles => 'Gabim gjatë zgjedhjes së skedarëve.';

  @override
  String get loading => 'Po ngarkohet';

  @override
  String get failedToProcessFiles => 'Përpunimi i skedarëve dështoi';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Ke tashmë dikë me këtë emër.';

  @override
  String get open => 'Hap';

  @override
  String get dropFilesHere => 'Lëshoji skedarët këtu';

  @override
  String get basicEncryption => 'Enkriptim bazë';

  @override
  String get customKey => 'Çelës i personalizuar';

  @override
  String get enterYourSecretKey => 'Fut çelësin tënd sekret';

  @override
  String get textToEncryptDecrypt => 'Teksti për ta enkriptuar ose dekriptuar';

  @override
  String get encryptText => 'Enkripto tekstin';

  @override
  String get decryptText => 'Dekripto tekstin';

  @override
  String get result => 'Rezultati';

  @override
  String get processSelectedFiles => 'Përpuno skedarët e zgjedhur';

  @override
  String get pleaseEnterAKey => 'Fut një çelës';

  @override
  String get pleaseSelectFilesToProcess => 'Zgjidh skedarët për t\'i përpunuar';

  @override
  String get anUnknownErrorOccurred => 'Ndodhi një gabim i panjohur';

  @override
  String get textAndKeyCannotBeEmpty =>
      'Teksti dhe çelësi nuk mund të jenë bosh';

  @override
  String get encryptionFailed => 'Enkriptimi dështoi';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Teksti i enkriptuar dhe çelësi nuk mund të jenë bosh';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Dekriptimi dështoi. Kontrollo çelësin ose tekstin e enkriptuar.';

  @override
  String get next => 'Përpara';

  @override
  String get settings => 'Cilësimet';

  @override
  String get invalidLink => 'Kjo lidhje është e pavlefshme ose e dëmtuar.';

  @override
  String get alreadyConnected => 'Jeni lidhur tashmë!';

  @override
  String get cantAcceptOwnInvitation => 'Nuk mund ta pranosh ftesën tënde.';

  @override
  String get chatNotFoundForAcceptance =>
      'Ky pranim nuk përputhet me asnjë ftesë që ke dërguar.';

  @override
  String get failedToProcessAcceptance => 'Kjo lidhje pranimi nuk u lexua.';

  @override
  String get vaultUntitled => 'Pa titull';

  @override
  String get vaultSave => 'Ruaj';

  @override
  String get vaultPasswords => 'Fjalëkalime';

  @override
  String get vaultNotes => 'Shënime';

  @override
  String get vaultFiles => 'Skedarë';

  @override
  String get vaultFileLabel => 'Skedar';

  @override
  String get vaultAll => 'Të gjitha';

  @override
  String get vaultPasswordLabel => 'Fjalëkalim';

  @override
  String get vaultNoteLabel => 'Shënim';

  @override
  String get vaultIncorrectPassword => 'Fjalëkalim i pasaktë';

  @override
  String get vaultForgotPassword =>
      'Ke harruar fjalëkalimin? Të dhënat e tua janë të enkriptuara dhe nuk mund të rikuperohen.';

  @override
  String get unknownError => 'Gabim i panjohur';

  @override
  String get keyStrengthWeak => 'I dobët (shumë i shkurtër)';

  @override
  String get keyStrengthModerate => 'Mesatar (shto numra ose shkronja)';

  @override
  String get keyStrengthStrong => 'I fortë';

  @override
  String get keyStrengthGood => 'I mirë';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Po përpunohet: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Përpunimi dështoi';

  @override
  String get chatUnlockTitle => 'Shkyç Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Fjalëkalim i pasaktë';

  @override
  String get chatAuthUnlock => 'Shkyç';

  @override
  String get chatAuthResecuringKeys => 'Po i rimbrojmë çelësat e tu…';

  @override
  String get benchmarkFileEncryption =>
      'Test shpejtësie për kyçjen e skedarëve (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Kyç dhe hap një skedar testues 64 MiB dhe raporton MB/s';

  @override
  String get benchmarkResult => 'Rezultati i testit';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Enkriptim: $encrypt MB/s · Dekriptim: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (jo në MB/s)\n$device · build $buildMode';
  }

  @override
  String get close => 'Mbyll';

  @override
  String get chatAuthPasswordTooWeak =>
      'Fjalëkalimi është shumë i dobët. Përdor një më të gjatë me shkronja, numra dhe simbole.';

  @override
  String get accessPasswordFirst => 'Shkruaj më parë një fjalëkalim.';

  @override
  String get biometricNotStrongEnough =>
      'Gjurma e gishtit ose shkyçja me fytyrë në këtë pajisje nuk është mjaft e fortë për të mbrojtur fjalëkalimin tënd. Vazhdo të shkyçësh me fjalëkalim.';

  @override
  String get biometricNotTurnedOn => 'Shkyçja e shpejtë nuk u aktivizua.';

  @override
  String get vaultBiometricInvalidated =>
      'Gjurma e gishtit ose fytyra jote ndryshoi, prandaj shkyçja e shpejtë u çaktivizua. Aktivizoje sërish te Cilësimet.';

  @override
  String get invitationAlreadyUsed => 'Kjo ftesë është përdorur tashmë.';

  @override
  String get invalidInvitation =>
      'Kjo ftesë nuk është e vlefshme ose është e dëmtuar.';

  @override
  String get invalidAcceptance =>
      'Ky pranim nuk është i vlefshëm ose është i dëmtuar.';

  @override
  String get wrongChatBlob => 'Kjo i përket një personi tjetër.';

  @override
  String get corruptBlob => 'Ky nuk është mesazh i kyçur i vlefshëm.';

  @override
  String get safetyNumberTitle => 'Numri i sigurisë';

  @override
  String safetyNumberVersion(int version) {
    return 'Versioni $version. Nëse personi tjetër sheh një version tjetër, ose asnjë, përditësoni të dy aplikacionet para se të krahasoni.';
  }

  @override
  String get wrongPasswordFile =>
      'Fjalëkalim i gabuar — ky skedar nuk hapet me të.';

  @override
  String get fileStillArriving =>
      'Ky skedar ende po shkruhet — prit derisa të ketë mbërritur plotësisht, pastaj provo sërish.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Ky skedar nuk mund të hapet; kërkoji dërguesit ta dërgojë sërish.';

  @override
  String get basicsWrongPassword =>
      'Çelës i pasaktë — ky tekst nuk hapet me të.';

  @override
  String get forwardSecrecyTitle => 'Hapet një herë, në këtë pajisje';

  @override
  String get forwardSecrecyNotice =>
      'Çdo mesazh i kyçur mund të hapet një herë, vetëm në këtë pajisje. Historiku yt mbetet në aplikacion — eksporto një arkiv për ta ruajtur si kopje rezervë. Një pajisje e re nuk mund të lexojë mesazhet e vjetra.';

  @override
  String get aboutEncryptionTitle => 'Rreth enkriptimit';

  @override
  String get aboutEncryptionHistoryTitle => 'Historiku yt në këtë pajisje';

  @override
  String get aboutEncryptionBodyHistory =>
      'Çdo tekst që kyç ose hap ruhet në aplikacion, i mbyllur për secilin person me një çelës që e mban vetëm kjo pajisje. Fjalëkalimi kryesor mbron çdo çelës: pa të, ose pa çelësin e rikuperimit, asgjë që ruhet këtu nuk mund të hapet. Kasaforta ime hapet me fjalëkalimin kryesor ose me një fjalëkalim më vete; kur i jep fjalëkalimin e vet, ajo merr edhe një çelës të ri dhe një çelës të ri rikuperimi. Skedarët ruhen në të njëjtën mënyrë: aplikacioni mban vetëm skedarin e mbyllur dhe e shkyç vetëm për çastin kur e hap, e ruan ose e ndan. Një skedar që ruan ose ndan është i yti — del nga aplikacioni si skedar i zakonshëm, prandaj mbroje si çdo skedar tjetër. Aplikacioni kyçet vetë pas kohës së pasivitetit që zgjedh ti, si dhe kur ka qenë në sfond për një farë kohe. Nëse aktivizon shkyçjen me gjurmë gishti ose me fytyrë, fjalëkalimi yt ruhet në këtë pajisje që gjurma e gishtit ose fytyra jote ta lëshojë.';

  @override
  String get aboutEncryptionWindowTitle => 'Hapi sipas radhës';

  @override
  String get aboutEncryptionBodyWindow =>
      'Aplikacioni ruan çelësa për mesazhet e kapërcyera, por jo pa kufi. Një mesazh që është më shumë se 63 mesazhe pas më të riut që ke hapur tashmë nga ai person nuk mund të hapet më — aplikacioni thotë se është shumë i vjetër — dhe nuk ruhen më shumë se 40 mesazhe të kapërcyera njëherësh. As mesazhet e tua të dërguara nuk mund t\'i hapësh; prandaj aplikacioni ruan atë që dërgove.';

  @override
  String get aboutEncryptionLinksTitle => 'Lidhjet e mesazheve';

  @override
  String get aboutEncryptionBodyLinks =>
      'Një lidhje mbart vetëm mesazhin e kyçur, pas shenjës # — pjesën që shfletuesi nuk ia dërgon kurrë asnjë serveri. Një lidhje nuk hap kurrë asgjë vetvetiu: aplikacioni tregon nga kush është dhe e hap vetëm kur prek Hap. Një lidhje pranimi të lidh vetëm kur prek Lidhu.';

  @override
  String get aboutEncryptionErrorsTitle => 'Çfarë do të thonë gabimet';

  @override
  String get aboutEncryptionBodyErrors =>
      '“U hap tashmë”: ky mesazh është hapur më parë në këtë pajisje, ose çelësi i tij njëpërdorimësh nuk ekziston më — u kapërcyen më shumë se 40 mesazhe para tij, ose biseda ka ecur disa raunde përpara që atëherë — prandaj nuk mund të lexohet kurrë këtu. “Nuk është mesazh i kyçur i vlefshëm”: është i dëmtuar, i paplotë ose i përket një personi tjetër — aplikacioni nuk mund t\'i dallojë këto. “Shumë i vjetër”: është më shumë se 63 mesazhe pas më të riut që ke hapur tashmë nga ai person. “Çelës i pasaktë” / “Fjalëkalim i gabuar” (Bazat): çelësi ose fjalëkalimi nuk përputhet, ose teksti apo skedari është i dëmtuar — as këto aplikacioni nuk mund t\'i dallojë. Për skedarët, një marrje që dështon ose anulohet pasi ka nisur e ka përdorur tashmë çelësin njëpërdorimësh të skedarit: kërkoji dërguesit ta dërgojë sërish skedarin.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Çdo person me të cilin lidhesh ka katër figura sigurie dhe një numër sigurie me 60 shifra, të dyja të nxjerra nga çelësat e identitetit të dy pajisjeve. Thojini figurat njëri-tjetrit në një telefonatë, ose krahasoni numrin me zë ose ballë për ballë: nëse përputhen, askush nuk qëndronte në mes kur u lidhët. Personi që pranoi ftesën i sheh figurat pas mesazhit të parë nga personi që e dërgoi. “Kontrolluar” është shënimi yt që e ke bërë këtë — aplikacioni nuk mund ta kontrollojë për ty.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Nën kapak';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Mesazhet përdorin Olm double ratchet (vodozemac, i audituar në mënyrë të pavarur) — një çelës i ri për çdo mesazh, gjë që e bën një mesazh të kyçur njëpërdorimësh. Skedarët mbyllen me XChaCha20-Poly1305 në copëza; një skedar i dëmtuar refuzohet dhe nuk lihet asgjë në disk. Fjalëkalimet kalojnë përmes Argon2id. Çelësat e tu sekretë jetojnë në bërthamën native të aplikacionit dhe nuk dërgohen kurrë askund. Nuk ka version web: bërthama është kod native.';

  @override
  String get alreadyReceived =>
      'Ky skedar është marrë tashmë në këtë pajisje — nuk mund të hapet për herë të dytë.';

  @override
  String get fileTooOld =>
      'Ky skedar është shumë i vjetër për t\'u hapur — shumë mesazhe më të reja u hapën më parë.';

  @override
  String get fileCorrupt =>
      'Ky nuk është skedar i kyçur i vlefshëm — është i dëmtuar, i paplotë ose nga një person tjetër.';

  @override
  String get fileCancelled =>
      'Marrja u anulua — ky skedar nuk mund të hapet tani në këtë pajisje; kërkoji dërguesit ta dërgojë sërish.';

  @override
  String get exportChatArchiveFailed => 'Historiku nuk u ruajt si skedar.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Ende nuk ka historik për të ruajtur.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Shkyç fillimisht Fuzzzy Ink — historiku yt nuk mund të lexohet sa kohë është i kyçur.';

  @override
  String get couldNotOpenFile => 'Skedari nuk u hap.';

  @override
  String get privacyPolicy => 'Politika e privatësisë';

  @override
  String get termsOfUse => 'Kushtet e përdorimit';

  @override
  String get support => 'Mbështetja';

  @override
  String get dataDeletion => 'Fshirja e të dhënave';

  @override
  String get couldNotOpenLink => 'Lidhja nuk u hap.';

  @override
  String get biometricUnlockChats =>
      'Konfirmo që je ti për të shkyçur Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Konfirmo që je ti për të hapur Kasafortën time';

  @override
  String get biometricUnlockVaultTitle => 'Hap Kasafortën time';

  @override
  String get biometricSavePassword =>
      'Konfirmo që je ti për të aktivizuar shkyçjen e shpejtë';

  @override
  String get vaultMoveUnfinishedTitle => 'Kasaforta ime nuk u zhvendos';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Kasaforta ime nuk u zhvendos dot në vendin e saj të mbrojtur në aplikacion. Nuk u fshi asgjë. Mbyll dhe rihap aplikacionin për të provuar sërish.';

  @override
  String get copyRefused => 'Mund të kopjohet vetëm teksti i mbyllur.';

  @override
  String get vaultCopyPassword => 'Kopjo fjalëkalimin';

  @override
  String get saveFile => 'Ruaj';

  @override
  String get fileSaved => 'U ruajt.';

  @override
  String get couldNotSaveFile => 'Skedari nuk u ruajt.';

  @override
  String get unfuzzingFile => 'Po hapet…';

  @override
  String get fileNoPreview =>
      'Ky skedar nuk mund të shfaqet në aplikacion. Ruaje për ta hapur me një aplikacion tjetër.';

  @override
  String get basicsFuzzedFilesTitle =>
      'Skedarë të kyçur të ruajtur në aplikacion';

  @override
  String get masterPassword => 'Fjalëkalimi kryesor';

  @override
  String get masterPasswordPreviousData =>
      'Ky version përdor një fjalëkalim kryesor. Njerëzit, historiku dhe Kasaforta ime nga versioni i mëparshëm testues nuk mund të hapen me të, prandaj do të hiqen. Skedarët që ke ruajtur mbeten aty ku janë.';

  @override
  String get accessSetupInterrupted =>
      'Konfigurimi nuk përfundoi herën e kaluar. Çelësi i rikuperimit që pe atëherë nuk do të funksionojë. Do të marrësh një të ri.';

  @override
  String get masterPasswordFailed =>
      'Çelësat e tu nuk u krijuan. Provo sërish.';

  @override
  String get recoveryKeyTitle => 'Çelësi i rikuperimit';

  @override
  String get recoveryKeySaveFailed => 'Çelësi i rikuperimit nuk u ruajt.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Çelësi i rikuperimit për Fuzzzy Ink\n\n$key\n\nNëse harron fjalëkalimin kryesor, ky çelës të lejon të vendosësh një të ri. Mbaje diku të sigurt, larg pajisjes. Pa fjalëkalimin ose këtë çelës rikuperimi, askush — as ne — nuk mund t\'i rikthejë të dhënat e tua.\n';
  }

  @override
  String get recoveryKeyField => 'Çelësi i rikuperimit';

  @override
  String get recoveryKeyTypo =>
      'Ky çelës rikuperimi ka një gabim shtypi. Kontrollo çdo grup prej katër.';

  @override
  String get recoveryKeyWrong =>
      'Ky çelës rikuperimi nuk e hap këtë aplikacion.';

  @override
  String get chatUnlockErase => 'Fshi gjithçka dhe fillo nga e para';

  @override
  String get eraseTitle => 'Të fshihet gjithçka?';

  @override
  String get eraseMessage =>
      'Njerëzit, historiku, Kasaforta ime dhe cilësimet e tua largohen përgjithmonë nga kjo pajisje. Nuk ka kthim pas. Skedarët që ke ruajtur mbeten aty ku janë.';

  @override
  String get eraseConfirm => 'Fshi gjithçka';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink nuk mund të lexojë hapësirën e sigurt të çelësave të kësaj pajisjeje, prandaj mbetet i kyçur. Provo sërish; nëse vazhdon të ndodhë, rinis pajisjen.';

  @override
  String get tryAgain => 'Provo sërish';

  @override
  String get appLockNow => 'Kyç Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'Cilësimi nuk u ruajt.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Hap Kasafortën time me fjalëkalimin kryesor';

  @override
  String get vaultRecoverySubmit => 'Hap Kasafortën time';

  @override
  String get tabHome => 'Kreu';

  @override
  String get tabMySafe => 'Kasaforta ime';

  @override
  String get tabSettings => 'Cilësimet';

  @override
  String get homeLockTitle => 'Kyç';

  @override
  String get homeLockSubtitle => 'Për një person';

  @override
  String get homeOpenTitle => 'Hap';

  @override
  String get homeOpenSubtitle => 'Çfarë more';

  @override
  String get homePeople => 'Njerëzit';

  @override
  String homePeopleCount(int count) {
    return 'Njerëzit · $count';
  }

  @override
  String get homeAdd => 'Shto';

  @override
  String get homeAddPerson => 'Shto një person';

  @override
  String get homeNoOneYet => 'Askush ende';

  @override
  String get homeLoadError =>
      'Njerëzit e tu nuk u ngarkuan. Mbyll dhe hap sërish aplikacionin.';

  @override
  String get stepYouSendInvite => 'Ti dërgon një ftesë';

  @override
  String get stepTheyReply => 'Personi pranon';

  @override
  String get stepInviteSent => 'Ftesa u dërgua';

  @override
  String stepNameReplies(String name) {
    return '$name pranon';
  }

  @override
  String get stepLockForEachOther => 'Kyçni për njëri-tjetrin';

  @override
  String stepsProgress(int step, int total) {
    return 'Hapi $step nga $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Hapi $step nga $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'U krye: $step';
  }

  @override
  String stepNext(String step) {
    return 'Më pas: $step';
  }

  @override
  String get addSendInvite => 'Dërgo një ftesë';

  @override
  String get addYouStart => 'Fillon ti';

  @override
  String get addGotInvite => 'Mora një ftesë';

  @override
  String get addTheyStarted => 'E nisi tjetri';

  @override
  String get chipWaitingForReply => 'Në pritje të pranimit';

  @override
  String get chipChecked => 'Kontrolluar';

  @override
  String get chipNotChecked => 'Pa kontrolluar';

  @override
  String get personRowWaitingLine => 'Pastaj mund të kyçni për njëri-tjetrin';

  @override
  String waitNoteReply(String name) {
    return 'Pasi $name të pranojë, mund të kyçni mesazhe për njëri-tjetrin.';
  }

  @override
  String get waitNoteAnyWay =>
      'Dërgoje ftesën si të duash, edhe publikisht. Mbetet e sigurt.';

  @override
  String get linkWhy => 'Pse?';

  @override
  String get linkHow => 'Si?';

  @override
  String get linkMore => 'Më shumë';

  @override
  String get linkOpensExplanation => 'Hap një shpjegim';

  @override
  String get gotIt => 'E kuptova';

  @override
  String get infoNoResetTitle => 'Pse nuk ka rivendosje?';

  @override
  String get infoNoResetLine1 =>
      'Fjalëkalimi yt nuk largohet kurrë nga ky telefon.';

  @override
  String get infoNoResetLine2 =>
      'Ne nuk e shohim, prandaj askush nuk mund ta rivendosë.';

  @override
  String get infoNoResetLine3 => 'Çelësi i rikuperimit është e vetmja rezervë.';

  @override
  String get infoRecoveryKeyTitle => 'Çelësi yt i rikuperimit';

  @override
  String get infoRecoveryKeyLine1 => 'Rezerva jote nëse harron fjalëkalimin.';

  @override
  String get infoRecoveryKeyLine2 => 'Hap Fuzzzy Ink, si edhe Kasafortën time.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Printoje ose ruaje jashtë këtij telefoni. Kushdo që e ka atë dhe telefonin tënd mund të hapë gjithçka.';

  @override
  String get infoOpensOnceTitle => 'Pse vetëm një herë?';

  @override
  String get infoOpensOnceLine1 => 'Çdo gjë e kyçur ka çelësin e vet.';

  @override
  String get infoOpensOnceLine2 => 'Hapja e konsumon çelësin, në çdo telefon.';

  @override
  String get infoOpensOnceLine3 =>
      'Një kopje mbetet në historikun tënd, e kyçur.';

  @override
  String get infoSafeAnywhereTitle => 'E sigurt për t\'u dërguar kudo';

  @override
  String get infoSafeAnywhereLine1 => 'Një ftesë nuk mund të hapë asgjë.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Vetëm pranimi i personit tjetër ju lidh të dyve.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Pastaj kontrolloni figurat bashkë, që ta dini se është vërtet ai person.';

  @override
  String get infoCheckNumbersTitle => 'Pse të kontrollosh numrat?';

  @override
  String get infoCheckNumbersLine1 =>
      'Kushdo që pa ftesën tënde mund ta pranonte.';

  @override
  String get infoCheckNumbersLine2 =>
      'Të njëjtët numra në të dy telefonat: askush nuk u fut në mes.';

  @override
  String get infoFilesTitle => 'Ku shkojnë skedarët?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink mban vetëm kopjen e kyçur.';

  @override
  String get infoFilesLine2 => 'Hap e shfaq këtu. Nuk ruhet asgjë.';

  @override
  String get infoFilesLine3 =>
      'Ruaj të jep një kopje të zakonshme. Që atëherë është e jotja dhe e mbron ti.';

  @override
  String get infoNoCopyingTitle => 'Pse nuk kopjohet?';

  @override
  String get infoNoCopyingLine1 => 'Çfarë hap mbetet brenda Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Mund të kopjohet vetëm teksti i kyçur. Është i sigurt kudo.';

  @override
  String get infoPasswordLockingTitle => 'Kyçja me fjalëkalim';

  @override
  String get infoPasswordLockingLine1 =>
      'Kushdo që ka fjalëkalimin mund ta hapë.';

  @override
  String get infoPasswordLockingLine2 =>
      'Thuaje fjalëkalimin me zë. Mos e dërgo kurrë bashkë me gjënë e kyçur.';

  @override
  String get infoSafePasswordTitle => 'Fjalëkalimi i Kasafortës sime';

  @override
  String get infoSafePasswordLine1 =>
      'Edhe një fjalëkalim për të mbajtur mend.';

  @override
  String get infoSafePasswordLine2 =>
      'E harrove? Çelësi i rikuperimit hap edhe Kasafortën time.';

  @override
  String get tagNoCopyNoScreenshots => 'Pa kopjim · pa pamje ekrani';

  @override
  String get tagNoCopy => 'Pa kopjim';

  @override
  String get lockWhoTitle => 'Për kë është?';

  @override
  String get lockWithPassword => 'Kyç me fjalëkalim';

  @override
  String get lockNoInviteNeeded => 'Nuk duhet ftesë';

  @override
  String get lockAddPersonFirst => 'Shto fillimisht një person';

  @override
  String get orDivider => 'ose';

  @override
  String get openWhatYouGot => 'Hap çfarë more';

  @override
  String get openPasteIt => 'Ngjite';

  @override
  String get openPasteItHint => 'Tekst i kyçur, ftesë ose pranim';

  @override
  String get openLinksTip =>
      'Lidhjet dhe kodet QR vijnë këtu. Asgjë nuk hapet derisa të prekësh Hap.';

  @override
  String get openNothingToPaste =>
      'S\'ka asgjë për të ngjitur. Kopjo fillimisht tekstin e kyçur.';

  @override
  String get openLockedWithPassword => 'Kyçur me fjalëkalim';

  @override
  String get lockStepWho => 'Kush';

  @override
  String get lockStepWhat => 'Çfarë';

  @override
  String lockForName(String name) {
    return 'Kyç për $name';
  }

  @override
  String get lockKindMessage => 'Mesazh';

  @override
  String get lockKindFile => 'Skedar';

  @override
  String get lockWriteMessageHint => 'Shkruaj mesazhin…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Vetëm $name mund ta hapë, një herë.';
  }

  @override
  String get lockChooseFile => 'Zgjidh skedarë';

  @override
  String get lockDropHint => 'Ose lëshoji këtu në kompjuter';

  @override
  String get lockChangeFile => 'Ndrysho';

  @override
  String get lockPasswordLabel => 'Fjalëkalimi për këtë';

  @override
  String get lockSayPassword => 'Thuaje fjalëkalimin. Mos e dërgo.';

  @override
  String get lockAction => 'Kyç';

  @override
  String get lockWriteSomethingFirst => 'Shkruaj fillimisht diçka.';

  @override
  String get lockChooseFileFirst => 'Zgjidh fillimisht një skedar.';

  @override
  String get lockPasswordNotGood => 'Duhet të arrijë nivelin “I mirë”.';

  @override
  String get lockFailed => 'Nuk u kyç. Provo sërish.';

  @override
  String get lockStoppedNothingKept => 'U ndal. Nuk u ruajt asgjë.';

  @override
  String get workingLocking => 'Po kyçet';

  @override
  String get workingOpening => 'Po hapet';

  @override
  String get workingStarting => 'Po nis…';

  @override
  String get workingPause => 'Pauzë';

  @override
  String get workingGoOn => 'Vazhdo';

  @override
  String get workingPaused => 'Në pauzë';

  @override
  String lockedForName(String name) {
    return 'Kyçur për $name';
  }

  @override
  String get lockedWithPassword => 'Kyçur me fjalëkalim';

  @override
  String get lockedNowSendIt => 'Tani dërgoje.';

  @override
  String get lockedSentToShareMenu => 'U dërgua te menyja e ndarjes.';

  @override
  String get lockedShareAgain => 'Ndaj sërish';

  @override
  String get lockedCopyText => 'Kopjo tekstin e kyçur';

  @override
  String get lockedSaveFile => 'Ruaj skedarin e kyçur';

  @override
  String get flowDone => 'U krye';

  @override
  String get openChooseFile => 'Zgjidh skedarë';

  @override
  String get openChooseFileHint => 'Një ose më shumë skedarë .fuzz';

  @override
  String get openReading => 'Po lexohet…';

  @override
  String openLinkTitle(String name) {
    return 'Të hapet mesazhi nga $name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Të hapet skedari nga $name?';
  }

  @override
  String get openLinkLine =>
      'Hapet një herë, pastaj mbetet në historikun tënd me këtë person.';

  @override
  String get openLinkOpen => 'Hap';

  @override
  String get openLinkNotNow => 'Jo tani';

  @override
  String replyLinkTitle(String name) {
    return 'Të lidhesh me $name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Lidhu vetëm nëse $name ta dërgoi këtë pranim.';
  }

  @override
  String get replyLinkConnect => 'Lidhu';

  @override
  String get linkWaitsForSafe =>
      'Një lidhje është në pritje. Hapet kur të dalësh nga ky element i kasafortës.';

  @override
  String get fileWaitsForSafe =>
      'Një skedar është në pritje. Hapet kur të dalësh nga ky element i kasafortës.';

  @override
  String openedFromName(String name) {
    return 'Nga $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Tani · ruajtur në historikun me $name';
  }

  @override
  String get openedWithPassword => 'Hapur me fjalëkalim';

  @override
  String get openedNotKept => 'Tani · pa u ruajtur';

  @override
  String openedInHistoryNow(String name) {
    return 'Tani në historikun me $name.';
  }

  @override
  String get openedSaveTip =>
      'Ruaj të jep një kopje të zakonshme. Pastaj është e jotja.';

  @override
  String get openPasswordTitle => 'Cili është fjalëkalimi?';

  @override
  String get openPasswordLabel => 'Fjalëkalimi';

  @override
  String get openPasswordWrong =>
      'Me këtë nuk hapet. Kontrolloje dhe provo sërish.';

  @override
  String get openErrorAlreadyTitle => 'U hap tashmë';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Çdo gjë e kyçur hapet një herë. Është në historikun me $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Nuk është nga njerëzit e tu';

  @override
  String get openErrorNotYoursLine => 'Kërkoji fillimisht një ftesë.';

  @override
  String get openErrorDamagedTitle => 'Nuk mund të hapet';

  @override
  String get openErrorDamagedLine =>
      'Mund të jetë i prerë, shumë i vjetër ose për dikë tjetër. Kërkoji ta kyçë sërish.';

  @override
  String get openErrorOldTitle => 'Shumë i vjetër për t\'u hapur';

  @override
  String openErrorOldLine(String name) {
    return 'Kërkoji $name ta kyçë sërish.';
  }

  @override
  String get openErrorNewerTitle => 'Duhet një Fuzzzy Ink më i ri';

  @override
  String get openErrorNewerLine =>
      'Përditëso aplikacionin, pastaj provo sërish.';

  @override
  String get openErrorOwnTitle => 'Kjo është ftesa jote';

  @override
  String get openErrorOwnLine => 'Dërgoja personit tjetër.';

  @override
  String get openErrorConnectedTitle => 'Jeni lidhur tashmë';

  @override
  String openErrorConnectedLine(String name) {
    return 'Ti dhe $name jeni lidhur tashmë.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Kjo nuk është nga Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Hap tekst të kyçur, një ftesë ose një pranim.';

  @override
  String get openErrorArrivingTitle => 'Ende po mbërrin';

  @override
  String get openErrorArrivingLine =>
      'Prit derisa skedari të ketë mbërritur plotësisht, pastaj provo sërish.';

  @override
  String get openErrorResendTitle => 'Ky skedar nuk u hap';

  @override
  String get openErrorResendLine =>
      'Nuk mund të hapet tani në këtë telefon. Kërkoji ta dërgojë sërish.';

  @override
  String openErrorGoToName(String name) {
    return 'Shko te $name';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Nuk u hap. Provo sërish.';

  @override
  String get shareTitleInvite => 'Ndaj ftesën';

  @override
  String get shareTitleReply => 'Ndaj pranimin';

  @override
  String get shareTitleMessage => 'Ndaj mesazhin e kyçur';

  @override
  String get shareTitleFile => 'Ndaj skedarin e kyçur';

  @override
  String get shareLineInvite => 'Në çdo mënyrë. Edhe publikisht.';

  @override
  String get shareLineReply => 'Në çdo mënyrë që të duash.';

  @override
  String shareLineForName(String name) {
    return 'Vetëm $name mund ta hapë.';
  }

  @override
  String get shareLinePassword => 'Duhet ta dijë fjalëkalimin.';

  @override
  String get shareSendLink => 'Dërgo një lidhje';

  @override
  String get shareSendLinkHint => 'Hapet në aplikacion';

  @override
  String get shareShowQr => 'Shfaq një kod QR';

  @override
  String get shareShowQrHint => 'E skanon personi tjetër';

  @override
  String get shareSendFile => 'Dërgo si skedar';

  @override
  String get shareSendFileHint => 'Një skedar i vogël';

  @override
  String get shareCopyText => 'Kopjo si tekst';

  @override
  String get shareCopyTextHint => 'Mbetet i kyçur kudo';

  @override
  String get shareCopiedStaysLocked => 'U kopjua. Mbetet i kyçur.';

  @override
  String get qrLabelInvite => 'Ftesa jote';

  @override
  String get qrLabelReply => 'Pranimi yt';

  @override
  String get qrLabelMessage => 'Mesazh i kyçur';

  @override
  String qrLetNameScan(String name) {
    return 'Lëre $name ta skanojë këtë.';
  }

  @override
  String get qrLetThemScan => 'Lëre personin tjetër ta skanojë.';

  @override
  String get qrSafeToShowAnyone =>
      'E sigurt për t\'ia treguar kujtdo. Vetëm pranimi i personit tjetër ju lidh.';

  @override
  String get qrOnlyRightPerson => 'Tregoja vetëm personit të duhur.';

  @override
  String get historyYouLockedMessage => 'Kyçe një mesazh';

  @override
  String get historyYouOpenedMessage => 'Hape një mesazh';

  @override
  String historyYouLockedFile(String file) {
    return 'Kyçe $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Hape $file';
  }

  @override
  String get historyTapToRead => 'prek për ta lexuar';

  @override
  String get historyTapToSee => 'prek për ta parë';

  @override
  String get fileCardLocked => 'Kyçur';

  @override
  String get fileCardKeptInSafe => 'Ruajtur i kyçur në Kasafortën time';

  @override
  String get lockedPreviewLabel =>
      'Versioni i kyçur · i sigurt për t\'u dërguar';

  @override
  String get confirmCopied => 'U kopjua';

  @override
  String get confirmHandedOver => 'U dorëzua';

  @override
  String get safetyGridLabel => 'Numrat e sigurisë';

  @override
  String lockoutWaitLeft(String time) {
    return 'Prit $time';
  }

  @override
  String get settingsLookAndLanguage => 'Pamja dhe gjuha';

  @override
  String get settingsLook => 'Pamja';

  @override
  String get settingsLanguage => 'Gjuha';

  @override
  String get lookLikeMyPhone => 'Si telefoni im';

  @override
  String get lookLight => 'E çelët';

  @override
  String get lookDark => 'E errët';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Personazhe të vegjël ruajnë kasafortën dhe kyçjet e tua. Thjesht për qejf.';

  @override
  String get fuzzzyCastOn =>
      'Fuzzzy Cast është aktiv. Rojet e tua janë në detyrë.';

  @override
  String get softSounds => 'Tinguj të butë';

  @override
  String get safeLockedTitle => 'Kasaforta ime është e kyçur';

  @override
  String get safeLockButton => 'Kyç Kasafortën time';

  @override
  String get safeOpensWithMaster => 'Hapet me fjalëkalimin kryesor.';

  @override
  String get safeOpensWithOwn => 'Hapet me fjalëkalimin e kasafortës.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Hap me Face ID',
        'touchId': 'Hap me Touch ID',
        'fingerprint': 'Hap me gjurmën e gishtit',
        'face': 'Hap me shkyçjen me fytyrë',
        'other': 'Hap me gjurmë gishti ose fytyrë',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Përdor fjalëkalimin kryesor';

  @override
  String get safeUseSafePassword => 'Përdor fjalëkalimin e kasafortës';

  @override
  String get safePasswordField => 'Fjalëkalimi i kasafortës';

  @override
  String get safeOpenButton => 'Hap Kasafortën time';

  @override
  String get safeUseRecoveryKey => 'Përdor çelësin e rikuperimit';

  @override
  String get safeWrongPassword => 'Nuk është i saktë. Provo sërish.';

  @override
  String get safeTooManyTries => 'Shumë përpjekje.';

  @override
  String get safeCouldNotOpen => 'Kasaforta ime nuk u hap. Provo sërish.';

  @override
  String get safeRecoveryTitle => 'Shkruaj çelësin e rikuperimit';

  @override
  String get safeRecoveryLine =>
      'Hapësirat dhe shkronjat e mëdha nuk kanë rëndësi.';

  @override
  String get safeRecoveryNoKey =>
      'Nuk ke çelës? Atëherë asgjë nuk mund ta hapë.';

  @override
  String get safeRecoveryNewPassword => 'Fjalëkalimi i ri i kasafortës';

  @override
  String get safeSearch => 'Kërko';

  @override
  String get safeAllGroups => 'Të gjitha grupet';

  @override
  String get safeNewGroup => 'Grup i ri';

  @override
  String get safeEmptyTitle => 'Ende s\'ka asgjë këtu';

  @override
  String get safeEmptyLine => 'Prek Shto.';

  @override
  String get safeNothingFound => 'Nuk u gjet asgjë';

  @override
  String get safeTryAnotherWord => 'Provo një fjalë tjetër.';

  @override
  String get safeLoadError =>
      'Kasaforta ime nuk u ngarkua. Kyçe dhe hape sërish.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Kyçet vetë pas $minutes minutash larg';
  }

  @override
  String get safeAdd => 'Shto';

  @override
  String get safeAddTitle => 'Shto te Kasaforta ime';

  @override
  String get safeUsername => 'Emri i përdoruesit ose email-i';

  @override
  String get safeWebsite => 'Uebsajti';

  @override
  String get safeNotes => 'Shënime';

  @override
  String get safeShowPassword => 'Shfaq fjalëkalimin';

  @override
  String get safeHidePassword => 'Fshih fjalëkalimin';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'U kopjua · pastrohet pas $seconds s';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Fjalëkalimet e kopjuara pastrohen pas $seconds sekondash.';
  }

  @override
  String get safeCleared => 'U pastrua.';

  @override
  String get safeCopyOff => 'Kopjimi është çaktivizuar te Cilësimet.';

  @override
  String get safeGroup => 'Grupi';

  @override
  String get safeNoGroup => 'Pa grup';

  @override
  String get safeMove => 'Zhvendos';

  @override
  String get safeEdit => 'Modifiko';

  @override
  String safeMoreFor(String title) {
    return 'Më shumë për $title';
  }

  @override
  String get safeSaveTip =>
      'Ruaj të jep një kopje të zakonshme. Pastaj është e jotja.';

  @override
  String get safeMoveToGroup => 'Zhvendos në një grup';

  @override
  String safeDeleteTitle(String title) {
    return 'Të fshihet $title?';
  }

  @override
  String get safeDeleteLine =>
      'Largohet përgjithmonë nga Kasaforta ime. Nuk ka kthim pas.';

  @override
  String get safeDeleted => 'U fshi nga Kasaforta ime.';

  @override
  String safeMovedTo(String group) {
    return 'U zhvendos te $group.';
  }

  @override
  String get safeMovedOut => 'U hoq nga grupi i vet.';

  @override
  String get safeSaved => 'U ruajt në Kasafortën time.';

  @override
  String get safeItemLoadFailed => 'Nuk u hap. Provo sërish.';

  @override
  String get safeSaveFailed => 'Nuk u ruajt. Provo sërish.';

  @override
  String get safeGroupName => 'Emri i grupit';

  @override
  String get safeGroupHint => 'p.sh. Familja';

  @override
  String get safeAddGroup => 'Shto grup';

  @override
  String get safeNewPasswordTitle => 'Fjalëkalim i ri';

  @override
  String get safeNewNoteTitle => 'Shënim i ri';

  @override
  String get safeNewFileTitle => 'Skedar i ri';

  @override
  String get safeTitle => 'Titulli';

  @override
  String get safeTitleHintPassword => 'p.sh. Aplikacioni i bankës';

  @override
  String get safeTitleHintNote => 'p.sh. Numri i pasaportës';

  @override
  String get safeTitleHintFile => 'p.sh. Sigurimi i shtëpisë';

  @override
  String get safeOptional => 'opsionale';

  @override
  String get safeNoteHint => 'Çdo gjë që do ta ruash të sigurt';

  @override
  String get safeChooseFile => 'Zgjidh një skedar';

  @override
  String get safeOriginalStays => 'Origjinali yt mbetet aty ku është.';

  @override
  String get safeChangeFile => 'Ndrysho';

  @override
  String get safeChooseFileFirst => 'Zgjidh fillimisht një skedar.';

  @override
  String get accessWelcomeLine => 'Kyçe. Vetëm ai person mund ta hapë.';

  @override
  String get accessWelcomeTag => 'Pa llogari · asgjë nuk del në internet';

  @override
  String get accessStart => 'Fillo';

  @override
  String get accessHowItWorks => 'Si funksionon';

  @override
  String get accessHowAddPerson => 'Shto një person';

  @override
  String get accessHowLockForThem => 'Kyç për të';

  @override
  String get accessHowTheyOpenOnce => 'Ai person e hap, një herë';

  @override
  String get accessWhyOnce => 'Pse një herë?';

  @override
  String get accessHowTip =>
      'Një fjalëkalim kryesor i mbron të gjitha. E krijon në hapin tjetër.';

  @override
  String get accessContinue => 'Vazhdo';

  @override
  String get accessStepPassword => 'Fjalëkalimi';

  @override
  String get accessMakeMasterPassword => 'Krijo një fjalëkalim kryesor';

  @override
  String get accessTypeItAgain => 'Shkruaje sërish';

  @override
  String get accessNoResetBold => 'Pa rivendosje.';

  @override
  String get accessNoResetLine =>
      'Nëse e humb atë dhe çelësin e rikuperimit, gjithçka zhduket.';

  @override
  String get accessUnderstandNoAccess =>
      'E kuptoj: pa fjalëkalim dhe pa çelës, nuk ka qasje.';

  @override
  String get accessPasswordsDontMatch => 'Ende nuk përputhen.';

  @override
  String get accessStrengthWeak => 'I dobët';

  @override
  String get accessStrengthFair => 'Mesatar';

  @override
  String get accessStrengthGood => 'I mirë';

  @override
  String get accessStrengthStrong => 'I fortë';

  @override
  String get accessStrengthHintEmpty => 'Këshillë: disa fjalë të rastësishme.';

  @override
  String get accessStrengthHintWeak => 'Bëje më të gjatë.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'I lehtë për t\'u gjetur. Disa fjalë të rastësishme janë më të forta. Mund ta përdorësh gjithsesi.';

  @override
  String get accessStrengthHintFair => 'Shto edhe disa fjalë.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Mund të jetë më i fortë. Shto edhe disa fjalë. Mund ta përdorësh gjithsesi.';

  @override
  String get accessStrengthHintGood => 'I vështirë për t\'u gjetur.';

  @override
  String get accessStrengthHintStrong => 'Shumë i vështirë për t\'u gjetur.';

  @override
  String accessStrengthLabel(String level) {
    return 'Forca e fjalëkalimit: $level';
  }

  @override
  String get accessShowPassword => 'Shfaq fjalëkalimin';

  @override
  String get accessHidePassword => 'Fshih fjalëkalimin';

  @override
  String get accessYourRecoveryKey => 'Çelësi yt i rikuperimit';

  @override
  String get accessRecoverySpare => 'Rezerva jote, nëse harron fjalëkalimin.';

  @override
  String get accessPrint => 'Printo';

  @override
  String get accessSaveAsFile => 'Ruaje si skedar';

  @override
  String get accessSaved => 'U ruajt';

  @override
  String get accessKeepOffPhone =>
      'Mbaje jashtë këtij telefoni. Kushdo që e ka mund të hapë gjithçka.';

  @override
  String get accessKeptItSafe => 'E kam ruajtur të sigurt';

  @override
  String get accessSkipForNow => 'Kapërce tani për tani';

  @override
  String get accessSkipKeyTitle => 'Të kapërcehet çelësi i rikuperimit?';

  @override
  String get accessSkipKeyMessage =>
      'Nëse harron fjalëkalimin pa të, gjithçka humbet. Mund ta krijosh më vonë te Cilësimet.';

  @override
  String get accessSkipKeyKeep => 'Ruaje tani';

  @override
  String get accessSkipKeyAnyway => 'Kapërce gjithsesi';

  @override
  String get accessPrintPreview => 'Pamja paraprake e printimit';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · çelësi i rikuperimit';

  @override
  String get accessPrintLine1 =>
      'Hap Fuzzzy Ink dhe Kasafortën time nëse harron fjalëkalimin.';

  @override
  String get accessPrintLine2 =>
      'Kushdo që ka këtë çelës dhe telefonin tënd mund të hapë gjithçka. Mbaje larg telefonit.';

  @override
  String get accessPrintLine3 =>
      'Nëse humb fjalëkalimin dhe këtë çelës, asgjë nuk mund të rikuperohet.';

  @override
  String accessPrintMade(String date) {
    return 'Krijuar më $date. Një çelës i ri nga Cilësimet e bën këtë të pavlefshëm.';
  }

  @override
  String get accessPrintHint =>
      'Hapet menyja e ndarjes e telefonit. Zgjidh Printo atje, jo Ruaj te Fotot ose një aplikacion reje.';

  @override
  String get accessPrintHintIos =>
      'Zgjidh një printer. Çelësi shkon drejt te printeri, pa u ruajtur asnjë kopje.';

  @override
  String get accessPrintHintMac =>
      'Hapet dritarja e printimit. Zgjidh printerin, jo Ruaj si PDF.';

  @override
  String get accessPrintFailed =>
      'Fleta e printimit nuk u krijua. Provo Ruaje si skedar.';

  @override
  String get accessStepQuickUnlock => 'Shkyçja e shpejtë';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Të shkyçet me Face ID?',
        'touchId': 'Të shkyçet me Touch ID?',
        'fingerprint': 'Të shkyçet me gjurmën e gishtit?',
        'face': 'Të shkyçet me fytyrën tënde?',
        'other': 'Të shkyçet me gjurmën e gishtit ose fytyrën?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Edhe fjalëkalimi yt funksionon gjithmonë.';

  @override
  String get accessBioTip => 'Kyçet vetë pas 5 minutash larg';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Përdor Face ID',
        'touchId': 'Përdor Touch ID',
        'fingerprint': 'Përdor gjurmën e gishtit',
        'face': 'Përdor shkyçjen me fytyrë',
        'other': 'Përdor gjurmën e gishtit ose fytyrën',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Jo tani';

  @override
  String get accessReadyTitle => 'Je gati';

  @override
  String get accessAddFirstPerson => 'Shto personin e parë';

  @override
  String get accessLookAround => 'Shiko fillimisht përreth';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink është i kyçur';

  @override
  String get accessWrongPassword => 'Nuk është i saktë. Provo sërish.';

  @override
  String get accessTooManyTries => 'Shumë përpjekje.';

  @override
  String get accessForgotPassword => 'Ke harruar fjalëkalimin?';

  @override
  String get accessLinkWaiting =>
      'Një lidhje është në pritje. Shkyç për ta hapur.';

  @override
  String get accessFileWaiting =>
      'Një skedar është në pritje. Shkyç për ta hapur.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID ndryshoi, prandaj shkyçja e shpejtë është çaktivizuar. Aktivizoje sërish te Cilësimet.',
        'touchId':
            'Touch ID ndryshoi, prandaj shkyçja e shpejtë është çaktivizuar. Aktivizoje sërish te Cilësimet.',
        'fingerprint':
            'Gjurmët e gishtave ndryshuan, prandaj shkyçja e shpejtë është çaktivizuar. Aktivizoje sërish te Cilësimet.',
        'face':
            'Shkyçja me fytyrë ndryshoi, prandaj shkyçja e shpejtë është çaktivizuar. Aktivizoje sërish te Cilësimet.',
        'other':
            'Gjurma e gishtit ose fytyra jote ndryshoi, prandaj shkyçja e shpejtë është çaktivizuar. Aktivizoje sërish te Cilësimet.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Një përditësim e çaktivizoi shkyçjen e shpejtë për ta bërë më të sigurt. Aktivizoje sërish te Cilësimet.';

  @override
  String get accessRecoveryKeyHeader => 'Çelësi i rikuperimit';

  @override
  String get accessTypeRecoveryKey => 'Shkruaj çelësin e rikuperimit';

  @override
  String get accessSpacesDontMatter =>
      'Hapësirat dhe shkronjat e mëdha nuk kanë rëndësi.';

  @override
  String get accessNoKeyNothing =>
      'Nuk ke çelës? Atëherë asgjë nuk mund ta hapë.';

  @override
  String get accessKeyTooShort => 'Një çelës rikuperimi ka 8 grupe me nga 4.';

  @override
  String get accessKeyDoesntMatch =>
      'Ky çelës nuk përputhet. Kontrollo çdo grup.';

  @override
  String get accessNewMasterPassword => 'Fjalëkalimi i ri kryesor';

  @override
  String get accessKeyAccepted => 'Çelësi u pranua.';

  @override
  String get accessSaveNewPassword => 'Ruaj fjalëkalimin e ri';

  @override
  String get accessNewPasswordSaved => 'Fjalëkalimi i ri kryesor u ruajt.';

  @override
  String get accessSettingsKeepingSafe => 'Mbrojtja';

  @override
  String get accessChangeIt => 'Ndryshoje';

  @override
  String get accessMakeNewOne => 'Krijo një të ri';

  @override
  String get accessNoKeyYet => 'Ende asnjë';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Gjurma e gishtit',
        'face': 'Shkyçja me fytyrë',
        'other': 'Gjurmë gishti ose fytyrë',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Jo në këtë pajisje';

  @override
  String get accessLockTheApp => 'Kyç aplikacionin';

  @override
  String accessLockAfter(String time) {
    return 'Pas $time';
  }

  @override
  String get accessLockNow => 'Kyç tani';

  @override
  String get accessLockAfterTitle => 'Kyç aplikacionin pas';

  @override
  String get accessRightAway => 'Menjëherë';

  @override
  String get accessOneMinute => '1 minutë';

  @override
  String get accessFiveMinutes => '5 minuta';

  @override
  String get accessFifteenMinutes => '15 minuta';

  @override
  String get accessOneHour => '1 orë';

  @override
  String get accessRecommended => 'rekomandohet';

  @override
  String get accessOpensWith => 'Hapet me';

  @override
  String get accessItsOwnPassword => 'Fjalëkalim më vete';

  @override
  String get accessCopyPasswords => 'Kopjimi i fjalëkalimeve';

  @override
  String get accessClearsAfter30 => 'Pastrohet pas 30 sekondash';

  @override
  String get accessOff => 'Joaktiv';

  @override
  String get accessSoftSoundsSoon => 'Vjen me një përditësim';

  @override
  String get accessHelp => 'Ndihmë';

  @override
  String get accessHowFuzzzyInkWorks => 'Si funksionon Fuzzzy Ink';

  @override
  String get accessPrivacyTermsSupport => 'Privatësia, kushtet dhe mbështetja';

  @override
  String get accessOpensYourBrowser => 'Hap shfletuesin';

  @override
  String get accessBrowserTip =>
      'Hap shfletuesin. Vetë aplikacioni nuk del kurrë në internet.';

  @override
  String get accessDeveloper => 'Zhvilluesi';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · versioni $version (build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Aktivizo Face ID',
        'touchId': 'Aktivizo Touch ID',
        'fingerprint': 'Aktivizo gjurmën e gishtit',
        'face': 'Aktivizo shkyçjen me fytyrë',
        'other': 'Aktivizo gjurmën e gishtit ose fytyrën',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Shkruaj një herë fjalëkalimin kryesor.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID për Kasafortën time',
        'touchId': 'Touch ID për Kasafortën time',
        'fingerprint': 'Gjurma e gishtit për Kasafortën time',
        'face': 'Shkyçja me fytyrë për Kasafortën time',
        'other': 'Gjurmë gishti ose fytyrë për Kasafortën time',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Shkruaj një herë fjalëkalimin e Kasafortës sime.';

  @override
  String get accessTurnOn => 'Aktivizo';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID është aktiv.',
        'touchId': 'Touch ID është aktiv.',
        'fingerprint': 'Gjurma e gishtit është aktive.',
        'face': 'Shkyçja me fytyrë është aktive.',
        'other': 'Gjurma e gishtit ose fytyra është aktive.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Fjalëkalimi i Kasafortës sime';

  @override
  String get accessChangeMasterPassword => 'Ndrysho fjalëkalimin kryesor';

  @override
  String get accessCurrentPassword => 'Fjalëkalimi aktual';

  @override
  String get accessNewPassword => 'Fjalëkalimi i ri';

  @override
  String get accessRecoveryKeepsWorking =>
      'Çelësi i rikuperimit vazhdon të funksionojë.';

  @override
  String get accessChangePassword => 'Ndrysho fjalëkalimin';

  @override
  String get accessMasterPasswordChanged => 'Fjalëkalimi kryesor u ndryshua.';

  @override
  String get accessMakeNewKey => 'Krijo një çelës të ri';

  @override
  String get accessOldKeyStops => 'Çelësi i vjetër nuk funksionon më.';

  @override
  String get accessSafePasswordToo =>
      'Kasaforta ime ka fjalëkalimin e vet. Shkruaje edhe atë, që çelësi i ri të hapë Kasafortën time.';

  @override
  String get accessYourNewKey => 'Çelësi yt i ri';

  @override
  String get accessNoPasswordNoKey =>
      'Pa fjalëkalim dhe pa çelës, nuk ka qasje.';

  @override
  String get accessNewKeyKept => 'Çelësi i ri i rikuperimit u vendos.';

  @override
  String get accessSafeOpensWith => 'Kasaforta ime hapet me';

  @override
  String get accessSimplestRecommended => 'Më e thjeshta. Rekomandohet.';

  @override
  String get accessOneMoreToRemember => 'Edhe një për të mbajtur mend';

  @override
  String get accessSafePassword => 'Fjalëkalimi i kasafortës';

  @override
  String get accessSaveSafePassword => 'Ruaj fjalëkalimin e kasafortës';

  @override
  String get accessSafeHasOwnPassword =>
      'Kasaforta ime tani ka fjalëkalimin e vet.';

  @override
  String get accessSafeGetsNewKey =>
      'Më pas merr një çelës të ri rikuperimi. Ai hap Kasafortën time, dhe çelësi i vjetër nuk funksionon më.';

  @override
  String get accessUseMasterPassword => 'Përdor fjalëkalimin kryesor';

  @override
  String get accessSafeUsesMaster =>
      'Kasaforta ime hapet sërish me fjalëkalimin kryesor.';

  @override
  String get accessSafeNotMadeYet =>
      'Kasaforta ime nuk është krijuar ende. Hape një herë nga skeda e saj.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Fjalëkalimi kryesor, për konfirmim';

  @override
  String get accessHowOnceTitle => 'Çdo gjë hapet një herë';

  @override
  String get accessHowOnceBody =>
      'Hapja e konsumon çelësin. Një kopje mbetet në historikun tënd.';

  @override
  String get accessHowHistoryTitle => 'Historiku mbetet në këtë telefon';

  @override
  String get accessHowHistoryBody =>
      'I kyçur me fjalëkalimin kryesor. Një telefon i ri nuk mund ta lexojë. Ruaje historikun e një personi si skedar për të mbajtur një kopje.';

  @override
  String get accessHowOrderTitle => 'Hapi gjërat sipas radhës';

  @override
  String get accessHowOrderBody =>
      'Një mesazh shumë i vjetër mund të jetë tepër i vjetër për t\'u hapur. Atëherë kërkoji ta kyçë sërish.';

  @override
  String get accessHowCheckTitle => 'Kontrolli i një personi';

  @override
  String get accessHowCheckBody =>
      'Të njëjtat figura në të dy telefonat: askush nuk u fut në mes. \"Kontrolluar\" është shënimi yt.';

  @override
  String get accessHowLinksTitle => 'Lidhjet';

  @override
  String get accessHowLinksBody =>
      'Çfarë vjen pas shenjës # nuk arrin kurrë në uebsajtin tonë.';

  @override
  String get accessHowFilesTitle => 'Skedarët që ruan';

  @override
  String get accessHowFilesBody =>
      'Aplikacioni mban vetëm skedarë të kyçur. Një kopje e ruajtur është e jotja dhe e mbron ti.';

  @override
  String get accessHowHoodTitle => 'Nën kapak';

  @override
  String get accessHowHoodBody =>
      'Mesazhet përdorin Olm double ratchet (vodozemac, i audituar në mënyrë të pavarur): një çelës i ri për çdo mesazh. Skedarët mbyllen me XChaCha20-Poly1305 në copëza. Fjalëkalimet kalojnë përmes Argon2id. Çelësat jetojnë në bërthamën native të aplikacionit dhe nuk dërgohen kurrë askund.';

  @override
  String get accessMoreAboutEncryption => 'Më shumë për enkriptimin';

  @override
  String personMoreFor(String name) {
    return 'Më shumë për $name';
  }

  @override
  String get personNotCheckedLead => 'Ende pa kontrolluar.';

  @override
  String get personNotCheckedAction => 'Kontrollo figurat.';

  @override
  String get historyFilterAll => 'Të gjitha';

  @override
  String get historyFilterLocked => 'Të kyçura';

  @override
  String get historyFilterOpened => 'Të hapura';

  @override
  String get historyToday => 'Sot';

  @override
  String get historyYesterday => 'Dje';

  @override
  String get historyEmpty => 'Ende s\'ka asgjë këtu.';

  @override
  String get historyEmptyLocked => 'Ende s\'ke kyçur asgjë.';

  @override
  String get historyEmptyOpened => 'Ende s\'ke hapur asgjë.';

  @override
  String get historyStaysLocked => 'Historiku mbetet i kyçur në këtë telefon.';

  @override
  String get historyLoadError => 'Historiku nuk u ngarkua.';

  @override
  String waitingCardTitle(String name) {
    return 'Në pritje të pranimit nga $name';
  }

  @override
  String get waitingShareInviteAgain => 'Ndaj ftesën sërish';

  @override
  String get waitingGotReply => 'E mora pranimin';

  @override
  String get personMenuCheckNumbers => 'Kontrollo figurat';

  @override
  String get personMenuNotCheckedYet => 'Ende pa kontrolluar';

  @override
  String get personMenuSendReplyAgain => 'Dërgo sërish pranimin tim';

  @override
  String get personMenuSaveHistory => 'Ruaj historikun si skedar';

  @override
  String get personMenuSaveHistoryHint => 'Kyçur me fjalëkalim';

  @override
  String personMenuRemove(String name) {
    return 'Hiq $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Të hiqet $name?';
  }

  @override
  String get removePersonBody =>
      'Historiku dhe skedarët me këtë person largohen nga ky telefon. Nuk ka kthim pas.';

  @override
  String get removePersonConfirm => 'Hiq';

  @override
  String removePersonDone(String name) {
    return '$name u hoq.';
  }

  @override
  String removePersonFailed(String name) {
    return '$name nuk u hoq. Provo sërish.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Ruaj historikun me $name';
  }

  @override
  String get exportHistoryLine => 'Një skedar, i kyçur me këtë fjalëkalim.';

  @override
  String get exportHistoryPassword => 'Fjalëkalimi për skedarin';

  @override
  String get exportHistorySave => 'Ruaj skedarin';

  @override
  String get exportHistorySaved => 'Historiku u ruajt si skedar.';

  @override
  String itemForName(String name) {
    return 'Për $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'E kyçe ti · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Hapur $day · $time';
  }

  @override
  String get itemShareAgain => 'Ndaj sërish';

  @override
  String get itemCopyLocked => 'Kopjo të kyçurin';

  @override
  String get itemOnlyLockedKept => 'Ruhet vetëm kopja e kyçur.';

  @override
  String get itemSave => 'Ruaj';

  @override
  String get itemUnreadable => 'Ky mesazh nuk mund të lexohet në këtë telefon.';

  @override
  String get itemDone => 'U krye';

  @override
  String get inviteStepName => 'Emri';

  @override
  String get inviteStepSend => 'Dërgo';

  @override
  String get inviteWhoFor => 'Për kë është?';

  @override
  String get inviteTheirName => 'Emri i personit';

  @override
  String get inviteNameHint => 'p.sh. Arta';

  @override
  String get inviteOnlyYouSee => 'E sheh vetëm ti.';

  @override
  String get inviteMake => 'Krijo ftesën';

  @override
  String get inviteNameTaken => 'Ke tashmë dikë me këtë emër.';

  @override
  String get inviteMakeFailed => 'Ftesa nuk u krijua. Provo sërish.';

  @override
  String inviteSendTo(String name) {
    return 'Dërgoje te $name';
  }

  @override
  String get inviteDoneForNow => 'Mjaft për tani';

  @override
  String inviteGotNameReply(String name) {
    return 'E mora pranimin nga $name';
  }

  @override
  String get inviteSharedLine => 'U dërgua te menyja e ndarjes.';

  @override
  String get inviteConnecting => 'Po lidhet…';

  @override
  String get inviteLoadFailed => 'Ftesa nuk u lexua. Mbylle dhe hape sërish.';

  @override
  String get replyOpenTitle => 'Hap pranimin';

  @override
  String get pasteItHint => 'Tekst ose lidhje e kopjuar';

  @override
  String get chooseFile => 'Zgjidh një skedar';

  @override
  String get chooseFileHint => 'Skedari që të dërgoi';

  @override
  String get replyNothingToPaste =>
      'S\'ka asgjë për të ngjitur. Kopjo fillimisht pranimin.';

  @override
  String get inviteNothingToPaste =>
      'S\'ka asgjë për të ngjitur. Kopjo fillimisht ftesën.';

  @override
  String get notAReply => 'Ky nuk është pranim. Kontrollo çfarë ngjite.';

  @override
  String get couldNotReadFile => 'Ai skedar nuk u lexua.';

  @override
  String get replyNotConnected => 'Ai pranim nuk ju lidhi. Kërkoje sërish.';

  @override
  String get gotStepOpen => 'Hape';

  @override
  String get gotStepReply => 'Pranimi';

  @override
  String get gotOpenTitle => 'Hap ftesën';

  @override
  String get gotInviteGood => 'Ftesa është në rregull.';

  @override
  String get gotInviteOlderApp =>
      'Kjo ftesë është nga një Fuzzzy Ink më i vjetër. Këtë person mund ta kontrollosh vetëm me numrin e plotë.';

  @override
  String get gotWhoSent => 'Kush e dërgoi?';

  @override
  String get gotAccept => 'Prano';

  @override
  String get gotOwnInviteTitle => 'Kjo është ftesa jote';

  @override
  String get gotOwnInviteLine => 'Dërgoja personit tjetër.';

  @override
  String get gotAlreadyTitle => 'Jeni lidhur tashmë';

  @override
  String get gotAlreadyLine =>
      'Kjo ftesë është tashmë e hapur në këtë telefon.';

  @override
  String get gotDamagedTitle => 'Nuk mund të hapet';

  @override
  String get gotDamagedLine =>
      'Mund të jetë e prerë ose për dikë tjetër. Kërkoji ta dërgojë sërish.';

  @override
  String get gotAcceptFailed => 'Ftesa nuk u pranua. Provo sërish.';

  @override
  String replySendTo(String name) {
    return 'Dërgo pranimin te $name';
  }

  @override
  String get replySameWay => 'Në të njëjtën mënyrë si erdhi ftesa.';

  @override
  String get replyCheckTip => 'Pastaj kontrolloni figurat bashkë.';

  @override
  String get stepInviteOpened => 'Ftesa u hap';

  @override
  String get stepYouReply => 'Ti pranon';

  @override
  String connectedWith(String name) {
    return 'U lidhe me $name';
  }

  @override
  String isItReally(String name) {
    return 'A është vërtet $name?';
  }

  @override
  String get checkTogether => 'Kontrolloni figurat bashkë.';

  @override
  String get checkNow => 'Kontrollo tani';

  @override
  String get checkLater => 'Më vonë';

  @override
  String get twiceTitle => 'Mund ta ketë pranuar dikush tjetër';

  @override
  String twiceLine(String name) {
    return 'Ftesa jote për $name u pranua dy herë.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Mos kyç ende asgjë për $name.';
  }

  @override
  String get twiceNoteRest => 'Kontrollo fillimisht figurat.';

  @override
  String twiceRemove(String name) {
    return 'Hiq $name, fto sërish';
  }

  @override
  String get safetyCompare => 'Krahasoni në telefonatë, ose krah për krah.';

  @override
  String get safetySame => 'Të njëjtët numra';

  @override
  String get safetyDifferent => 'Numra të ndryshëm';

  @override
  String get safetyMarkNotChecked => 'Shëno si pa kontrolluar';

  @override
  String safetyCheckedBefore(String name) {
    return 'E ke kontrolluar $name më parë.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return '$name tani është Pa kontrolluar.';
  }

  @override
  String get safetyLoadFailed => 'Numrat nuk u lexuan. Mbylli dhe hapi sërish.';

  @override
  String get safetySaveFailed => 'Nuk u ruajt. Provo sërish.';

  @override
  String get infoCheckPicturesTitle => 'Pse të kontrollosh figurat?';

  @override
  String get infoCheckPicturesLine2 =>
      'Të njëjtat figura në të dy telefonat: askush nuk u fut në mes.';

  @override
  String get picturesCompare =>
      'Në telefonatë, thojini njëri-tjetrit katër figurat.';

  @override
  String get picturesSame => 'Të njëjtat figura';

  @override
  String get picturesDifferent => 'Figura të ndryshme';

  @override
  String picturesWaiting(String name) {
    return 'Figurat shfaqen pas mesazhit të parë nga $name.';
  }

  @override
  String get picturesBothPhones =>
      'Të njëjta vetëm nëse të dy telefonat shfaqin katër figura.';

  @override
  String picturesWaitingSent(String name) {
    return '$name ka dërguar tashmë një mesazh?';
  }

  @override
  String get picturesHeldBackLead => 'Atëherë figurat duhet të ishin këtu.';

  @override
  String get picturesHeldBackRest =>
      'Dikush mund të jetë në mes. Krahasoni numrin e plotë.';

  @override
  String get picturesFullNumberLink =>
      'Shumë privat? Krahasoni numrin e plotë.';

  @override
  String get picturesFullNumber => 'Krahaso numrin e plotë';

  @override
  String get picturesGridLabel => 'Figurat e sigurisë';

  @override
  String pictureLabel(int number, String name) {
    return 'Figura $number: $name';
  }

  @override
  String get picturesNone => 'Nuk ka figura për këtë lidhje. Krahasoni numrat.';

  @override
  String get picturesMismatchTitle => 'Dikush mund të jetë në mes';

  @override
  String picturesMismatchLine(String name) {
    return 'Mesazhet nga $name nuk përputhen me ftesën që pranove.';
  }

  @override
  String get picturesCompareAgain => 'Krahaso sërish';

  @override
  String get picturesLoadFailed =>
      'Figurat nuk u ngarkuan. Mbylli dhe hapi sërish.';

  @override
  String mismatchLead(String name) {
    return 'Mos i dërgo asgjë $name.';
  }

  @override
  String get mismatchRest =>
      'Dikush mund të jetë në mes. Hiqe dhe shtoje sërish, mundësisht ballë për ballë.';

  @override
  String checkedTitle(String name) {
    return 'Është vërtet $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Ai skedar nuk u lexua. Hape sërish nga vendi ku ndodhet.';

  @override
  String get protectionFromStart =>
      'I mbrojtur kuantikisht që nga mesazhi i parë.';

  @override
  String get protectionOnLead => 'I mbrojtur kuantikisht.';

  @override
  String get protectionOnRest => 'Mesazhet e mëparshme mbeten siç ishin.';

  @override
  String get protectionSendingLead =>
      'Mesazhet e tua janë të mbrojtura kuantikisht.';

  @override
  String protectionSendingRest(String name) {
    return 'Edhe ato të $name do të jenë, sapo të hapë një nga të tutë.';
  }

  @override
  String get protectionUpgradingLead => 'Mbrojtja kuantike po aktivizohet.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Aktivizohet sapo të dërgosh një mesazh dhe $name të përgjigjet.';
  }

  @override
  String get protectionNotYetLead => 'Ende jo i mbrojtur kuantikisht.';

  @override
  String protectionNotYetRest(String name) {
    return 'Gjithçka funksionon si më parë. Aktivizohet vetë sapo $name të ketë Fuzzzy Ink më të ri dhe secili prej jush të dërgojë një mesazh.';
  }

  @override
  String get quantumCheckOfferLead => 'Mbrojtja kuantike është aktive.';

  @override
  String get quantumCheckOfferAction =>
      'Krahaso numrin e ri për ta konfirmuar.';

  @override
  String get quantumCheckOfferDismiss => 'Jo tani';

  @override
  String get safetyNumberV1 =>
      'Versioni 1. Nëse telefoni tjetër shfaq versionin 3, dërgoni secili një mesazh, pastaj krahasoni sërish. Nëse nuk shfaq asnjë version, përditësoni më parë të dy aplikacionet.';

  @override
  String get safetyNumberV3FromStart =>
      'Versioni 3. Edhe telefoni tjetër duhet të shfaqë versionin 3. Nëse shfaq versionin 1, mos e shëno si të kontrolluar: dikush mund të jetë në mes. Hiqe dhe shtoje sërish.';

  @override
  String get safetyNumberV3Upgraded =>
      'Versioni 3. Nëse telefoni tjetër shfaq ende versionin 1, dërgoni secili një mesazh, pastaj krahasoni sërish. Shënoje si të kontrolluar vetëm kur të dy shfaqin versionin 3 dhe të njëjtët numra.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'E ke kontrolluar $name para se të aktivizohej mbrojtja kuantike. Krahasoji edhe një herë këta numra për ta konfirmuar.';
  }

  @override
  String picturesVersion(int version) {
    return 'Versioni $version. Të dy telefonat duhet të shfaqin të njëjtin version.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'E ke kontrolluar $name para se të aktivizohej mbrojtja kuantike. Krahaso numrin e plotë për ta konfirmuar.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Jo i mbrojtur kuantikisht';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Mesazhet me $name tani janë të mbrojtura kuantikisht, prandaj ky nuk u hap. Kërkoji $name ta kyçë sërish.';
  }

  @override
  String get fileUnprotected =>
      'Ky skedar nuk është i mbrojtur kuantikisht, prandaj nuk u hap. Kërkoji ta kyçë sërish.';

  @override
  String get gotInviteNotProtected =>
      'Kjo ftesë është nga një Fuzzzy Ink më i vjetër. Filloni pa mbrojtje kuantike; ajo aktivizohet vetë sapo ta përditësojnë.';

  @override
  String get itemNotQuantumProtected => 'Jo i mbrojtur kuantikisht';

  @override
  String get accessKeysMissing =>
      'Çelësat e Fuzzzy Ink mungojnë në hapësirën e sigurt të çelësave të kësaj pajisjeje, por bisedat ose kasaforta jote janë ende këtu. Asgjë nuk u fshi. Provo sërish ose rinis pajisjen. Nëse çelësat vazhdojnë të mungojnë, asgjë këtu nuk mund të hapet dhe mund të zgjedhësh t\'i fshish të gjitha e të fillosh nga e para.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Përdor të paktën $count karaktere. Disa fjalë të rastësishme funksionojnë mirë.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Më i fortë me $count ose më shumë karaktere. Disa fjalë të rastësishme funksionojnë mirë. Mund ta përdorësh gjithsesi.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Telefoni i $name e tregon numrin e ri vetëm pasi të hapë një nga mesazhet e tua të reja. Krahasoji atëherë; deri atëherë numrat do të ndryshojnë.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Nuk u lexua dot si mbrohet kjo bisedë, prandaj tani nuk mund të shënohet si e kontrolluar. Kthehu dhe hape sërish këtë ekran.';

  @override
  String get replyDowngraded =>
      'Kjo përgjigje nuk është lloji i mbrojtur që kërkonte ftesa jote. Mund të jetë dikush në mes. Mos e përdor; bëj një ftesë të re, mundësisht ballë për ballë.';

  @override
  String get openErrorDowngradedTitle =>
      'Nuk është përgjigjja e mbrojtur që kërkonte ftesa jote';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Mund të jetë dikush në mes. Mos e përdor. Nëse nuk je i sigurt për $name, krahasoni numrat, mundësisht ballë për ballë.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Mund të jetë shumë i vjetër, i hapur tashmë në këtë telefon ose për dikë tjetër.';

  @override
  String get historyNotSavedYet =>
      'Nuk u shtua dot në historik tani. Ruhet i sigurt dhe do të shtohet herën tjetër që shkyç.';

  @override
  String get openErrorKeptTitle => 'Ende i pahapur';

  @override
  String get fileKeptInHistory =>
      'Ruhet i sigurt. Hape nga historiku me atë person.';

  @override
  String get eraseFailed =>
      'Nuk u fshi gjithçka. Për të filluar nga e para, pastro hapësirën e Fuzzzy Ink te cilësimet e pajisjes, ose fshije aplikacionin dhe instaloje sërish.';

  @override
  String get lockTextTooLong =>
      'Ky tekst është shumë i gjatë për t\'u kyçur si mesazh. Shkurtoje, ose ruaje si skedar dhe kyçe skedarin.';

  @override
  String get openErrorTooLongLine =>
      'Ky tekst është më i gjatë se sa mund të jetë një mesazh i kyçur. Nëse ke kopjuar më shumë se mesazhin, kopjo vetëm mesazhin. Nëse është vërtet një mesazh i gjatë, kërkoji dërguesit ta ruajë tekstin si skedar dhe ta kyçë atë skedar.';

  @override
  String get historyTooLargeToKeep =>
      'Ky mesazh ishte shumë i madh për t\'u mbajtur në historik.';

  @override
  String dropForName(String name) {
    return 'Për t\'i kyçur për $name, ose për t\'i hapur.';
  }

  @override
  String get dropUnreadable =>
      'Nuk u lexua ajo që lëshove. Ruaje fillimisht në këtë kompjuter, pastaj lëshoje këtu.';

  @override
  String get filesTitle => 'Skedarët e tu';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skedarë për t\'u kyçur',
      one: '1 skedar për t\'u kyçur',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skedarë për t\'u hapur',
      one: '1 skedar për t\'u hapur',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Nuk mund të përdoren';

  @override
  String get filesNotOpened => 'Të pahapura';

  @override
  String get filesNotLocked => 'Të pakyçura';

  @override
  String get filesAdd => 'Shto skedarë';

  @override
  String filesRemove(String file) {
    return 'Hiq $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skedarë ishin tashmë në listë.',
      one: '1 skedar ishte tashmë në listë.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Kyç ose hap fillimisht skedarët e tjerë, ose hiqi.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Mund të kyçësh për $name pasi të lidheni.';
  }

  @override
  String fileFromOther(String name) {
    return 'Nga $name, prandaj shkon në historikun me $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Një mesazh nga $name';
  }

  @override
  String get fileInvite => 'Një ftesë';

  @override
  String fileReplyFor(String name) {
    return 'Një pranim i ftesës sate për $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Ka dy pranime të ndryshme të ftesës sate për $name, prandaj mund ta ketë pranuar dikush tjetër. Pyet $name cili i përket dhe hiq tjetrin.';
  }

  @override
  String get fileIsFolder =>
      'Kjo është një dosje. Shto skedarët që janë brenda.';

  @override
  String get fileMissing =>
      'Nuk është më aty. Mund të jetë zhvendosur ose fshirë.';

  @override
  String get fileOnlyNamedLocked =>
      'Ka .fuzz në emër, por Fuzzzy Ink nuk e ka kyçur.';

  @override
  String get fileStopped => 'U ndal para se të hapej.';

  @override
  String get fileNotLocked => 'Ky nuk u kyç. Provoje sërish.';

  @override
  String get fileRead => 'Lexo';

  @override
  String fileOpenNamed(String file) {
    return 'Hap $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Ruaj $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Skedari $position nga $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Këta $count skedarë janë për t\'u hapur, jo për t\'u kyçur',
      one: 'Ky skedar është për t\'u hapur, jo për t\'u kyçur',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Kyç gjithsesi';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skedarë të kyçur për $name',
      one: '1 skedar i kyçur për $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skedarë të kyçur me fjalëkalim',
      one: '1 skedar i kyçur me fjalëkalim',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Nuk u kyç asgjë';

  @override
  String lockedOpenTogether(String name) {
    return 'Kërkoji $name t\'i hapë të gjithë bashkë, ose më të vjetrit të parët. Kush hap më të rinjtë të parët, më të vjetrit nuk mund t\'i hapë më.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ndaj $count skedarë të kyçur',
      one: 'Ndaj 1 skedar të kyçur',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Dërgo si skedarë';

  @override
  String get shareSendFilesHint => 'Të gjithë bashkë';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skedarë kërkojnë fjalëkalim',
      one: '1 skedar kërkon fjalëkalimin e tij',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Me këtë u hapën disa. $count skedarë kërkojnë një fjalëkalim tjetër.',
      one: 'Me këtë u hapën të tjerët. 1 skedar kërkon një fjalëkalim tjetër.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Ende i pahapur. Duhet të hapet fillimisht një më i vjetër nga $name.';
  }

  @override
  String get openOlderTitle => 'Mungon diçka më e vjetër';

  @override
  String openOlderMissing(String name) {
    return 'Gjërat më të vjetra nga $name nuk janë këtu. Nëse të ka dërguar edhe gjë tjetër, hape fillimisht: pas këtyre, mund të mos hapet më.';
  }

  @override
  String get openAnyway => 'Hap gjithsesi';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Disa skedarë kishin të njëjtin emër, prandaj $count prej tyre nuk erdhën. Zgjidhi ata sërish, një nga një.',
      one:
          'Dy skedarë kishin të njëjtin emër, prandaj erdhi vetëm njëri. Zgjidhe sërish tjetrin.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Aplikacioni u kyç para se $count skedarë të ishin gati. Zgjidhi sërish.',
      one: 'Aplikacioni u kyç para se 1 skedar të ishte gati. Zgjidhe sërish.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Tani dërgoji.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Vetëm $name mund t\'i hapë, secilin nga një herë.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Vetëm $name mund t\'i hapë.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Duke kyçur për $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Duke hapur nga $name';
  }

  @override
  String get queueLockingWithPassword => 'Duke kyçur me fjalëkalim';

  @override
  String get queueOpeningWithPassword => 'Duke hapur me fjalëkalim';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count të mbetur',
      one: '1 i mbetur',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Në pritje';

  @override
  String get queueGoesOn =>
      'Mund të dalësh nga kjo faqe. Puna me skedarët vazhdon.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skedarë të kyçur',
      one: '1 skedar i kyçur',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skedarë të hapur',
      one: '1 skedar i hapur',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pa u kryer',
      one: '1 pa u kryer',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Pastro këto rezultate';

  @override
  String get queueStoppedBeforeLock => 'U ndal para se të kyçej.';

  @override
  String get queueTakeOffTitle => 'Të hiqet nga lista?';

  @override
  String queueTakeOffLine(String name) {
    return 'Ka edhe të tjera nga $name në pritje për t\'u hapur. Pasi të hapen, kjo, ose një më e vjetër që nuk është këtu, mund të mos hapet më.';
  }

  @override
  String get queueKeepOnList => 'Mbaje';

  @override
  String get queueTakeOff => 'Hiqe';
}
