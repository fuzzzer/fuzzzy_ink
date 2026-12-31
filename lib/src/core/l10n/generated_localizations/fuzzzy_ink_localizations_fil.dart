// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Filipino Pilipino (`fil`).
class FuzzzyInkLocalizationsFil extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsFil([String locale = 'fil']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Bumalik';

  @override
  String get failedToCreateChat => 'Hindi naidagdag ang tao. Subukan ulit.';

  @override
  String get failedToReadAcceptance => 'Hindi nabasa ang pagtanggap.';

  @override
  String get deleteChat => 'Alisin ang tao';

  @override
  String get cancel => 'Kanselahin';

  @override
  String get delete => 'I-delete';

  @override
  String get copiedToTheClipboard => 'Nakopya sa clipboard.';

  @override
  String get copy => 'Kopyahin';

  @override
  String get share => 'Ibahagi';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Alisin si $personName?';
  }

  @override
  String get failedToGetAcceptance => 'Hindi nakuha ang pagtanggap.';

  @override
  String get errorPickingFiles => 'Nagka-error sa pagpili ng mga file.';

  @override
  String get loading => 'Naglo-load';

  @override
  String get failedToProcessFiles => 'Hindi naproseso ang mga file';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'May tao ka nang ganitong pangalan.';

  @override
  String get open => 'Buksan';

  @override
  String get dropFilesHere => 'I-drop dito ang mga file';

  @override
  String get basicEncryption => 'Basic na Encryption';

  @override
  String get customKey => 'Sariling Key';

  @override
  String get enterYourSecretKey => 'Ilagay ang iyong lihim na key';

  @override
  String get textToEncryptDecrypt => 'Text na ie-encrypt o ide-decrypt';

  @override
  String get encryptText => 'I-encrypt ang Text';

  @override
  String get decryptText => 'I-decrypt ang Text';

  @override
  String get result => 'Resulta';

  @override
  String get processSelectedFiles => 'Iproseso ang Mga Napiling File';

  @override
  String get pleaseEnterAKey => 'Maglagay ng key';

  @override
  String get pleaseSelectFilesToProcess => 'Pumili ng mga file na ipoproseso';

  @override
  String get anUnknownErrorOccurred => 'Nagkaroon ng hindi kilalang error';

  @override
  String get textAndKeyCannotBeEmpty =>
      'Hindi puwedeng walang laman ang text at key';

  @override
  String get encryptionFailed => 'Hindi na-encrypt';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Hindi puwedeng walang laman ang na-encrypt na text at key';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Hindi na-decrypt. Tingnan ang iyong key o ang na-encrypt na text.';

  @override
  String get next => 'Susunod';

  @override
  String get settings => 'Mga Setting';

  @override
  String get invalidLink => 'Hindi valid o sira ang link na ito.';

  @override
  String get alreadyConnected => 'Konektado na kayo!';

  @override
  String get cantAcceptOwnInvitation =>
      'Hindi mo puwedeng tanggapin ang sarili mong imbitasyon.';

  @override
  String get chatNotFoundForAcceptance =>
      'Hindi tugma ang pagtanggap na ito sa anumang imbitasyong ipinadala mo.';

  @override
  String get failedToProcessAcceptance =>
      'Hindi nabasa ang link ng pagtanggap na ito.';

  @override
  String get vaultUntitled => 'Walang pamagat';

  @override
  String get vaultSave => 'I-save';

  @override
  String get vaultPasswords => 'Mga Password';

  @override
  String get vaultNotes => 'Mga Tala';

  @override
  String get vaultFiles => 'Mga File';

  @override
  String get vaultFileLabel => 'File';

  @override
  String get vaultAll => 'Lahat';

  @override
  String get vaultPasswordLabel => 'Password';

  @override
  String get vaultNoteLabel => 'Tala';

  @override
  String get vaultIncorrectPassword => 'Mali ang password';

  @override
  String get vaultForgotPassword =>
      'Nakalimutan ang password? Naka-encrypt ang iyong data at hindi na ito mababawi.';

  @override
  String get unknownError => 'Hindi kilalang error';

  @override
  String get keyStrengthWeak => 'Mahina (Masyadong maikli)';

  @override
  String get keyStrengthModerate =>
      'Katamtaman (Subukang magdagdag ng numero o letra)';

  @override
  String get keyStrengthStrong => 'Malakas';

  @override
  String get keyStrengthGood => 'Mabuti';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Pinoproseso: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Hindi Naproseso';

  @override
  String get chatUnlockTitle => 'I-unlock ang Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Mali ang password';

  @override
  String get chatAuthUnlock => 'I-unlock';

  @override
  String get chatAuthResecuringKeys => 'Muling sinisiguro ang iyong mga key…';

  @override
  String get benchmarkFileEncryption =>
      'Benchmark sa pag-lock ng mga file (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Nila-lock at binubuksan ang 64 MiB na test file at iniuulat ang MB/s';

  @override
  String get benchmarkResult => 'Resulta ng benchmark';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Encrypt: $encrypt MB/s · Decrypt: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (hindi kasama sa MB/s)\n$device · $buildMode build';
  }

  @override
  String get close => 'Isara';

  @override
  String get chatAuthPasswordTooWeak =>
      'Masyadong mahina ang password. Gumamit ng mas mahaba na may mga letra, numero at simbolo.';

  @override
  String get accessPasswordFirst => 'Mag-type muna ng password.';

  @override
  String get biometricNotStrongEnough =>
      'Hindi sapat ang lakas ng fingerprint o Face Unlock sa device na ito para protektahan ang iyong password. Patuloy na mag-unlock gamit ang password.';

  @override
  String get biometricNotTurnedOn => 'Hindi na-on ang mabilis na pag-unlock.';

  @override
  String get vaultBiometricInvalidated =>
      'Nagbago ang iyong fingerprint o mukha, kaya na-off ang mabilis na pag-unlock. I-on ito ulit sa Mga Setting.';

  @override
  String get invitationAlreadyUsed => 'Nagamit na ang imbitasyong ito.';

  @override
  String get invalidInvitation => 'Hindi valid o sira ang imbitasyong ito.';

  @override
  String get invalidAcceptance => 'Hindi valid o sira ang pagtanggap na ito.';

  @override
  String get wrongChatBlob => 'Para ito sa ibang tao.';

  @override
  String get corruptBlob => 'Hindi ito valid na naka-lock na mensahe.';

  @override
  String get safetyNumberTitle => 'Safety number';

  @override
  String safetyNumberVersion(int version) {
    return 'Bersyon $version. Kung ibang bersyon ang nakikita ng kausap mo, o wala, i-update ang dalawang app bago magkumpara.';
  }

  @override
  String get wrongPasswordFile =>
      'Maling password — hindi nabubuksan ang file na ito gamit iyon.';

  @override
  String get fileStillArriving =>
      'Isinusulat pa ang file na ito — hintaying dumating ito nang buo, saka subukan ulit.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Hindi mabuksan ang file na ito; hilingin sa nagpadala na ipadala ito ulit.';

  @override
  String get basicsWrongPassword =>
      'Maling key — hindi nabubuksan ang text na ito gamit iyon.';

  @override
  String get forwardSecrecyTitle => 'Isang beses na binuksan, sa device na ito';

  @override
  String get forwardSecrecyNotice =>
      'Ang bawat naka-lock na mensahe ay mabubuksan nang isang beses, sa device na ito lang. Nananatili sa app ang iyong kasaysayan — mag-export ng archive para may backup. Hindi mababasa ng bagong device ang mga lumang mensahe.';

  @override
  String get aboutEncryptionTitle => 'Tungkol sa encryption';

  @override
  String get aboutEncryptionHistoryTitle =>
      'Ang iyong kasaysayan sa device na ito';

  @override
  String get aboutEncryptionBodyHistory =>
      'Bawat text na nila-lock o binubuksan mo ay itinatago sa app, selyado para sa bawat tao gamit ang key na device na ito lang ang may hawak. Pinoprotektahan ng master password mo ang bawat key: kung wala ito, o ang recovery key mo, walang anumang nakatago rito ang mabubuksan. Nabubuksan ang Aking Safe gamit ang master password o gamit ang sarili nitong password; kapag binigyan mo ito ng sariling password, bibigyan din ito ng bagong key at bagong recovery key. Ganoon din itinatago ang mga file: selyadong file lang ang itinatago ng app at ina-unlock lang ito sa sandaling buksan, i-save o ibahagi mo ito. Sa iyo na ang file na sine-save o ibinabahagi mo — lumalabas ito sa app bilang karaniwang file, kaya protektahan ito gaya ng ibang file. Kusang nagla-lock ang app pagkalipas ng idle time na pinili mo, at kapag matagal na itong nasa background. Kung i-on mo ang fingerprint o Face Unlock, itatago ang password mo sa device na ito para mailabas ito ng iyong fingerprint o mukha.';

  @override
  String get aboutEncryptionWindowTitle => 'Buksan nang sunod-sunod';

  @override
  String get aboutEncryptionBodyWindow =>
      'Nagtatago ang app ng mga key para sa mga nalaktawang mensahe, pero may hangganan. Ang mensaheng higit 63 ang layo sa pinakabagong nabuksan mo mula sa taong iyon ay hindi na mabubuksan — sasabihin ng app na masyado na itong luma — at hindi hihigit sa 40 nalaktawang mensahe ang itinatago nang sabay. Hindi mo rin mabubuksan ang sarili mong mga naipadalang mensahe; kaya itinatago ng app ang mga ipinadala mo.';

  @override
  String get aboutEncryptionLinksTitle => 'Mga link ng mensahe';

  @override
  String get aboutEncryptionBodyLinks =>
      'Ang naka-lock na mensahe lang ang dala ng link, pagkatapos ng # — ang bahaging hindi kailanman ipinapadala ng browser sa anumang server. Hindi kailanman nagbubukas ng kahit ano ang link nang kusa: ipinapakita ng app kung kanino ito galing at binubuksan lang ito kapag tinap mo ang Buksan. Ikinokonekta ka lang ng link ng pagtanggap kapag tinap mo ang Kumonekta.';

  @override
  String get aboutEncryptionErrorsTitle => 'Ano ang ibig sabihin ng mga error';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Nabuksan na”: nabuksan na ang mensaheng ito sa device na ito, o wala na ang one-time key nito — higit 40 mensahe bago ito ang nalaktawan, o ilang ulit nang umusad ang usapan mula noon — kaya hindi na ito kailanman mababasa rito. “Hindi valid na naka-lock na mensahe”: sira ito, kulang, o para sa ibang tao — hindi ito matukoy ng app. “Masyadong luma”: higit 63 mensahe na ang layo nito sa pinakabagong nabuksan mo mula sa taong iyon. “Maling key” / “Maling password” (Basics): hindi tugma ang key o password, o sira ang text o file — hindi rin ito matukoy ng app. Sa mga file, ang pagtanggap na pumalya o kinansela pagkatapos magsimula ay nakagamit na ng one-time key ng file: hilingin sa nagpadala na ipadala ulit ang file.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Bawat taong kinokonekta mo ay may apat na larawang pangkaligtasan at 60-digit na safety number, na parehong kinuwenta mula sa mga identity key ng dalawang device. Sabihin ninyo sa isa\'t isa ang mga larawan sa tawag, o ikumpara ang numero sa boses o nang harapan: kung tugma, walang nakapagitna noong kumonekta kayo. Makikita ng tumanggap ng imbitasyon ang mga larawan pagkatapos ng unang mensahe mula sa nagpadala nito. Ang “Nasuri” ay sarili mong tala na ginawa mo ito — hindi ito kayang suriin ng app para sa iyo.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Sa loob ng app';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Gumagamit ang mga mensahe ng Olm double ratchet (vodozemac, independiyenteng na-audit) — bagong key sa bawat mensahe, kaya isang beses lang magagamit ang naka-lock na mensahe. Sinisilyuhan ang mga file gamit ang XChaCha20-Poly1305 nang paisa-isang bahagi; tinatanggihan ang sirang file at walang naiiwan sa disk. Dumaraan sa Argon2id ang mga password. Nasa native core ng app ang iyong mga lihim na key at hindi kailanman ipinapadala kahit saan. Walang web version: native code ang core.';

  @override
  String get alreadyReceived =>
      'Natanggap na ang file na ito sa device na ito — hindi na ito mabubuksan sa ikalawang pagkakataon.';

  @override
  String get fileTooOld =>
      'Masyado nang luma ang file na ito para mabuksan — maraming mas bagong mensahe ang nabuksan muna.';

  @override
  String get fileCorrupt =>
      'Hindi ito valid na naka-lock na file — sira ito, kulang, o galing sa ibang tao.';

  @override
  String get fileCancelled =>
      'Kinansela ang pagtanggap — hindi na mabubuksan ang file na ito sa device na ito; hilingin sa nagpadala na ipadala ito ulit.';

  @override
  String get exportChatArchiveFailed =>
      'Hindi na-save bilang file ang kasaysayan.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Wala pang kasaysayang mase-save.';

  @override
  String get exportChatArchiveStoreLocked =>
      'I-unlock muna ang Fuzzzy Ink — hindi mababasa ang iyong kasaysayan habang naka-lock ito.';

  @override
  String get couldNotOpenFile => 'Hindi mabuksan ang file.';

  @override
  String get privacyPolicy => 'Patakaran sa privacy';

  @override
  String get termsOfUse => 'Mga tuntunin ng paggamit';

  @override
  String get support => 'Suporta';

  @override
  String get dataDeletion => 'Pag-delete ng iyong data';

  @override
  String get couldNotOpenLink => 'Hindi mabuksan ang link.';

  @override
  String get biometricUnlockChats =>
      'Kumpirmahing ikaw ito para i-unlock ang Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Kumpirmahing ikaw ito para buksan ang Aking Safe';

  @override
  String get biometricUnlockVaultTitle => 'Buksan ang Aking Safe';

  @override
  String get biometricSavePassword =>
      'Kumpirmahing ikaw ito para i-on ang mabilis na pag-unlock';

  @override
  String get vaultMoveUnfinishedTitle => 'Hindi nailipat ang Aking Safe';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Hindi nailipat ang Aking Safe sa protektadong lugar nito sa app. Walang na-delete. Isara at buksan ulit ang app para subukan ulit.';

  @override
  String get copyRefused => 'Selyadong text lang ang puwedeng kopyahin.';

  @override
  String get vaultCopyPassword => 'Kopyahin ang password';

  @override
  String get saveFile => 'I-save';

  @override
  String get fileSaved => 'Na-save.';

  @override
  String get couldNotSaveFile => 'Hindi ma-save ang file.';

  @override
  String get unfuzzingFile => 'Binubuksan…';

  @override
  String get fileNoPreview =>
      'Hindi maipapakita ang file na ito sa app. I-save ito para mabuksan sa ibang app.';

  @override
  String get basicsFuzzedFilesTitle => 'Mga naka-lock na file na nasa app';

  @override
  String get masterPassword => 'Master password';

  @override
  String get masterPasswordPreviousData =>
      'Gumagamit ng master password ang bersyong ito. Hindi ito makakabukas sa mga tao, kasaysayan at Aking Safe mula sa naunang test version, kaya aalisin ang mga iyon. Mananatili kung nasaan sila ang mga file na na-save mo.';

  @override
  String get accessSetupInterrupted =>
      'Hindi natapos ang setup noong huli. Hindi gagana ang recovery key na nakita mo noon. Bibigyan ka ng bago.';

  @override
  String get masterPasswordFailed =>
      'Hindi nagawa ang iyong mga key. Subukan ulit.';

  @override
  String get recoveryKeyTitle => 'Recovery key';

  @override
  String get recoveryKeySaveFailed => 'Hindi na-save ang recovery key.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Recovery key ng Fuzzzy Ink\n\n$key\n\nKung makalimutan mo ang iyong master password, magagamit mo ang key na ito para gumawa ng bago. Itago ito sa ligtas na lugar, malayo sa device. Kung wala ang password mo o ang recovery key na ito, walang sinuman — kahit kami — ang makakabawi ng iyong data.\n';
  }

  @override
  String get recoveryKeyField => 'Recovery key';

  @override
  String get recoveryKeyTypo =>
      'May typo ang recovery key na ito. Tingnan ang bawat grupo ng apat.';

  @override
  String get recoveryKeyWrong =>
      'Hindi nabubuksan ng recovery key na ito ang app na ito.';

  @override
  String get chatUnlockErase => 'Burahin lahat at magsimula ulit';

  @override
  String get eraseTitle => 'Burahin lahat?';

  @override
  String get eraseMessage =>
      'Tuluyang mawawala sa device na ito ang iyong mga tao, kasaysayan, Aking Safe at mga setting. Wala nang undo. Mananatili kung nasaan sila ang mga file na na-save mo.';

  @override
  String get eraseConfirm => 'Burahin lahat';

  @override
  String get storageUnavailable =>
      'Hindi mabasa ng Fuzzzy Ink ang secure key storage ng device na ito, kaya mananatili itong naka-lock. Subukan ulit; kung patuloy itong mangyari, i-restart ang device.';

  @override
  String get tryAgain => 'Subukan ulit';

  @override
  String get appLockNow => 'I-lock ang Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'Hindi na-save ang setting.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Buksan ang Aking Safe gamit ang master password ko';

  @override
  String get vaultRecoverySubmit => 'Buksan ang Aking Safe';

  @override
  String get tabHome => 'Home';

  @override
  String get tabMySafe => 'Aking Safe';

  @override
  String get tabSettings => 'Mga Setting';

  @override
  String get homeLockTitle => 'I-lock';

  @override
  String get homeLockSubtitle => 'Para sa isang tao';

  @override
  String get homeOpenTitle => 'Buksan';

  @override
  String get homeOpenSubtitle => 'Ang natanggap mo';

  @override
  String get homePeople => 'Mga tao';

  @override
  String homePeopleCount(int count) {
    return 'Mga tao · $count';
  }

  @override
  String get homeAdd => 'Magdagdag';

  @override
  String get homeAddPerson => 'Magdagdag ng tao';

  @override
  String get homeNoOneYet => 'Wala pang tao';

  @override
  String get homeLoadError =>
      'Hindi na-load ang iyong mga tao. Isara at buksan ulit ang app.';

  @override
  String get stepYouSendInvite => 'Magpapadala ka ng imbitasyon';

  @override
  String get stepTheyReply => 'Tatanggapin nila';

  @override
  String get stepInviteSent => 'Naipadala ang imbitasyon';

  @override
  String stepNameReplies(String name) {
    return 'Tatanggapin ni $name';
  }

  @override
  String get stepLockForEachOther => 'Mag-lock para sa isa\'t isa';

  @override
  String stepsProgress(int step, int total) {
    return 'Hakbang $step sa $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Hakbang $step sa $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Tapos: $step';
  }

  @override
  String stepNext(String step) {
    return 'Susunod: $step';
  }

  @override
  String get addSendInvite => 'Magpadala ng imbitasyon';

  @override
  String get addYouStart => 'Ikaw ang magsisimula';

  @override
  String get addGotInvite => 'May natanggap akong imbitasyon';

  @override
  String get addTheyStarted => 'Sila ang nagsimula';

  @override
  String get chipWaitingForReply => 'Hinihintay ang pagtanggap';

  @override
  String get chipChecked => 'Nasuri';

  @override
  String get chipNotChecked => 'Hindi nasuri';

  @override
  String get personRowWaitingLine =>
      'Saka kayo makakapag-lock para sa isa\'t isa';

  @override
  String waitNoteReply(String name) {
    return 'Kapag tinanggap na ni $name, makakapag-lock na kayo ng mensahe para sa isa\'t isa.';
  }

  @override
  String get waitNoteAnyWay =>
      'Ipadala ang imbitasyon sa kahit anong paraan, kahit sa publiko. Ligtas pa rin ito.';

  @override
  String get linkWhy => 'Bakit?';

  @override
  String get linkHow => 'Paano?';

  @override
  String get linkMore => 'Higit pa';

  @override
  String get linkOpensExplanation => 'Nagbubukas ng paliwanag';

  @override
  String get gotIt => 'Sige';

  @override
  String get infoNoResetTitle => 'Bakit walang reset?';

  @override
  String get infoNoResetLine1 =>
      'Hindi kailanman umaalis sa phone na ito ang iyong password.';

  @override
  String get infoNoResetLine2 =>
      'Hindi namin ito nakikita, kaya walang makakapag-reset nito.';

  @override
  String get infoNoResetLine3 => 'Ang recovery key mo ang tanging reserba.';

  @override
  String get infoRecoveryKeyTitle => 'Ang iyong recovery key';

  @override
  String get infoRecoveryKeyLine1 =>
      'Ang reserba mo kung makalimutan mo ang password.';

  @override
  String get infoRecoveryKeyLine2 =>
      'Binubuksan nito ang Fuzzzy Ink, pati ang Aking Safe.';

  @override
  String get infoRecoveryKeyLine3 =>
      'I-print ito o i-save sa labas ng phone na ito. Kahit sino na may hawak nito at ng phone mo ay makakabukas ng lahat.';

  @override
  String get infoOpensOnceTitle => 'Bakit isang beses lang?';

  @override
  String get infoOpensOnceLine1 =>
      'May sariling key ang bawat naka-lock na bagay.';

  @override
  String get infoOpensOnceLine2 =>
      'Kapag binuksan, nauubos ang key, sa kahit anong phone.';

  @override
  String get infoOpensOnceLine3 =>
      'May kopyang naiiwan sa iyong kasaysayan, naka-lock.';

  @override
  String get infoSafeAnywhereTitle => 'Ligtas ipadala kahit saan';

  @override
  String get infoSafeAnywhereLine1 => 'Walang mabubuksan ang imbitasyon.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Ang pagtanggap lang nila ang magkokonekta sa inyong dalawa.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Pagkatapos, sabay ninyong susuriin ang mga larawan, para malaman mong sila talaga iyon.';

  @override
  String get infoCheckNumbersTitle => 'Bakit susuriin ang mga numero?';

  @override
  String get infoCheckNumbersLine1 =>
      'Puwedeng tanggapin ito ng kahit sinong nakakita ng imbitasyon mo.';

  @override
  String get infoCheckNumbersLine2 =>
      'Parehong numero sa dalawang phone: walang nakapagitna.';

  @override
  String get infoFilesTitle => 'Saan napupunta ang mga file?';

  @override
  String get infoFilesLine1 =>
      'Ang naka-lock na kopya lang ang itinatago ng Fuzzzy Ink.';

  @override
  String get infoFilesLine2 =>
      'Ipinapakita ito rito ng Buksan. Walang nase-save.';

  @override
  String get infoFilesLine3 =>
      'Bibigyan ka ng I-save ng karaniwang kopya. Mula noon, ikaw na ang magpoprotekta rito.';

  @override
  String get infoNoCopyingTitle => 'Bakit bawal kumopya?';

  @override
  String get infoNoCopyingLine1 =>
      'Nananatili sa loob ng Fuzzzy Ink ang binuksan mo.';

  @override
  String get infoNoCopyingLine2 =>
      'Naka-lock na text lang ang puwedeng kopyahin. Ligtas ito kahit saan.';

  @override
  String get infoPasswordLockingTitle => 'Pag-lock gamit ang password';

  @override
  String get infoPasswordLockingLine1 =>
      'Kahit sino na may password ay makakabukas nito.';

  @override
  String get infoPasswordLockingLine2 =>
      'Sabihin ang password. Huwag itong ipadala kasama ng naka-lock na bagay.';

  @override
  String get infoSafePasswordTitle => 'Sariling password ng Aking Safe';

  @override
  String get infoSafePasswordLine1 => 'Isa pang password na tatandaan.';

  @override
  String get infoSafePasswordLine2 =>
      'Nakalimutan mo? Nabubuksan din ng recovery key mo ang Aking Safe.';

  @override
  String get tagNoCopyNoScreenshots => 'Bawal kopya · bawal screenshot';

  @override
  String get tagNoCopy => 'Bawal kopya';

  @override
  String get lockWhoTitle => 'Para kanino ito?';

  @override
  String get lockWithPassword => 'I-lock gamit ang password';

  @override
  String get lockNoInviteNeeded => 'Hindi kailangan ng imbitasyon';

  @override
  String get lockAddPersonFirst => 'Magdagdag muna ng tao';

  @override
  String get orDivider => 'o';

  @override
  String get openWhatYouGot => 'Buksan ang natanggap mo';

  @override
  String get openPasteIt => 'I-paste ito';

  @override
  String get openPasteItHint => 'Naka-lock na text, imbitasyon o pagtanggap';

  @override
  String get openLinksTip =>
      'Dito napupunta ang mga link at QR code. Walang nabubuksan hangga\'t hindi mo tina-tap ang Buksan.';

  @override
  String get openNothingToPaste =>
      'Walang mai-paste. Kopyahin muna ang naka-lock na text.';

  @override
  String get openLockedWithPassword => 'Naka-lock gamit ang password';

  @override
  String get lockStepWho => 'Sino';

  @override
  String get lockStepWhat => 'Ano';

  @override
  String lockForName(String name) {
    return 'I-lock para kay $name';
  }

  @override
  String get lockKindMessage => 'Mensahe';

  @override
  String get lockKindFile => 'File';

  @override
  String get lockWriteMessageHint => 'Isulat ang iyong mensahe…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Si $name lang ang makakabukas nito, nang isang beses.';
  }

  @override
  String get lockChooseFile => 'Pumili ng mga file';

  @override
  String get lockDropHint => 'O i-drop ang mga ito rito sa computer';

  @override
  String get lockChangeFile => 'Palitan';

  @override
  String get lockPasswordLabel => 'Password para rito';

  @override
  String get lockSayPassword => 'Sabihin ang password. Huwag itong ipadala.';

  @override
  String get lockAction => 'I-lock';

  @override
  String get lockWriteSomethingFirst => 'Magsulat muna ng kahit ano.';

  @override
  String get lockChooseFileFirst => 'Pumili muna ng file.';

  @override
  String get lockPasswordNotGood => 'Kailangan itong umabot sa Mabuti.';

  @override
  String get lockFailed => 'Hindi na-lock. Subukan ulit.';

  @override
  String get lockStoppedNothingKept => 'Itinigil. Walang naitago.';

  @override
  String get workingLocking => 'Nila-lock';

  @override
  String get workingOpening => 'Binubuksan';

  @override
  String get workingStarting => 'Nagsisimula…';

  @override
  String get workingPause => 'I-pause';

  @override
  String get workingGoOn => 'Ituloy';

  @override
  String get workingPaused => 'Naka-pause';

  @override
  String lockedForName(String name) {
    return 'Naka-lock para kay $name';
  }

  @override
  String get lockedWithPassword => 'Naka-lock gamit ang password';

  @override
  String get lockedNowSendIt => 'Ipadala na ito.';

  @override
  String get lockedSentToShareMenu => 'Ipinasa sa iyong share menu.';

  @override
  String get lockedShareAgain => 'Ibahagi ulit';

  @override
  String get lockedCopyText => 'Kopyahin ang naka-lock na text';

  @override
  String get lockedSaveFile => 'I-save ang naka-lock na file';

  @override
  String get flowDone => 'Tapos na';

  @override
  String get openChooseFile => 'Pumili ng mga file';

  @override
  String get openChooseFileHint => 'Isa o higit pang .fuzz file';

  @override
  String get openReading => 'Binabasa…';

  @override
  String openLinkTitle(String name) {
    return 'Buksan ang mensahe mula kay $name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Buksan ang file mula kay $name?';
  }

  @override
  String get openLinkLine =>
      'Isang beses itong mabubuksan, saka mananatili sa kasaysayan ninyo.';

  @override
  String get openLinkOpen => 'Buksan';

  @override
  String get openLinkNotNow => 'Hindi muna';

  @override
  String replyLinkTitle(String name) {
    return 'Kumonekta kay $name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Kumonekta lang kung si $name ang nagpadala sa iyo ng pagtanggap na ito.';
  }

  @override
  String get replyLinkConnect => 'Kumonekta';

  @override
  String get linkWaitsForSafe =>
      'May naghihintay na link. Bubukas ito kapag umalis ka sa item na ito ng safe.';

  @override
  String get fileWaitsForSafe =>
      'May naghihintay na file. Bubukas ito kapag umalis ka sa item na ito ng safe.';

  @override
  String openedFromName(String name) {
    return 'Mula kay $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Ngayon lang · nasa kasaysayan ninyo ni $name';
  }

  @override
  String get openedWithPassword => 'Binuksan gamit ang password';

  @override
  String get openedNotKept => 'Ngayon lang · hindi itinago';

  @override
  String openedInHistoryNow(String name) {
    return 'Nasa kasaysayan na ninyo ni $name.';
  }

  @override
  String get openedSaveTip =>
      'Bibigyan ka ng I-save ng karaniwang kopya. Sa iyo na iyon.';

  @override
  String get openPasswordTitle => 'Ano ang password?';

  @override
  String get openPasswordLabel => 'Password';

  @override
  String get openPasswordWrong =>
      'Hindi iyan ang nakakabukas. Tingnan ito at subukan ulit.';

  @override
  String get openErrorAlreadyTitle => 'Nabuksan na';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Isang beses lang nabubuksan ang bawat naka-lock na bagay. Nasa kasaysayan ninyo ni $name ito.';
  }

  @override
  String get openErrorNotYoursTitle => 'Hindi galing sa iyong mga tao';

  @override
  String get openErrorNotYoursLine => 'Humingi muna sa kanila ng imbitasyon.';

  @override
  String get openErrorDamagedTitle => 'Hindi ito mabuksan';

  @override
  String get openErrorDamagedLine =>
      'Baka putol ito, masyadong luma, o para sa ibang tao. Hilingin sa kanila na i-lock ito ulit.';

  @override
  String get openErrorOldTitle => 'Masyadong luma para buksan';

  @override
  String openErrorOldLine(String name) {
    return 'Hilingin kay $name na i-lock ito ulit.';
  }

  @override
  String get openErrorNewerTitle => 'Kailangan ng mas bagong Fuzzzy Ink';

  @override
  String get openErrorNewerLine => 'I-update ang app, saka subukan ulit.';

  @override
  String get openErrorOwnTitle => 'Sarili mong imbitasyon iyan';

  @override
  String get openErrorOwnLine => 'Ipadala ito sa kausap mo.';

  @override
  String get openErrorConnectedTitle => 'Konektado na';

  @override
  String openErrorConnectedLine(String name) {
    return 'Konektado na kayo ni $name.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Hindi ito galing sa Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Magbukas ng naka-lock na text, imbitasyon o pagtanggap.';

  @override
  String get openErrorArrivingTitle => 'Dumarating pa';

  @override
  String get openErrorArrivingLine =>
      'Hintaying dumating nang buo ang file, saka subukan ulit.';

  @override
  String get openErrorResendTitle => 'Hindi nabuksan ang file na ito';

  @override
  String get openErrorResendLine =>
      'Hindi na ito mabubuksan sa phone na ito. Hilingin sa kanila na ipadala ito ulit.';

  @override
  String openErrorGoToName(String name) {
    return 'Pumunta kay $name';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Hindi nabuksan. Subukan ulit.';

  @override
  String get shareTitleInvite => 'Ibahagi ang imbitasyon';

  @override
  String get shareTitleReply => 'Ibahagi ang pagtanggap';

  @override
  String get shareTitleMessage => 'Ibahagi ang naka-lock na mensahe';

  @override
  String get shareTitleFile => 'Ibahagi ang naka-lock na file';

  @override
  String get shareLineInvite => 'Kahit anong paraan. Kahit sa publiko.';

  @override
  String get shareLineReply => 'Kahit anong paraang gusto mo.';

  @override
  String shareLineForName(String name) {
    return 'Si $name lang ang makakabukas nito.';
  }

  @override
  String get shareLinePassword => 'Kailangan nila ang password.';

  @override
  String get shareSendLink => 'Magpadala ng link';

  @override
  String get shareSendLinkHint => 'Bubukas sa app';

  @override
  String get shareShowQr => 'Ipakita ang QR code';

  @override
  String get shareShowQrHint => 'Ii-scan nila ito';

  @override
  String get shareSendFile => 'Ipadala bilang file';

  @override
  String get shareSendFileHint => 'Maliit na file';

  @override
  String get shareCopyText => 'Kopyahin bilang text';

  @override
  String get shareCopyTextHint => 'Naka-lock saanman';

  @override
  String get shareCopiedStaysLocked => 'Nakopya. Mananatili itong naka-lock.';

  @override
  String get qrLabelInvite => 'Ang iyong imbitasyon';

  @override
  String get qrLabelReply => 'Ang iyong pagtanggap';

  @override
  String get qrLabelMessage => 'Naka-lock na mensahe';

  @override
  String qrLetNameScan(String name) {
    return 'Ipa-scan ito kay $name.';
  }

  @override
  String get qrLetThemScan => 'Ipa-scan ito sa kanila.';

  @override
  String get qrSafeToShowAnyone =>
      'Ligtas ipakita kahit kanino. Ang pagtanggap lang nila ang magkokonekta sa inyo.';

  @override
  String get qrOnlyRightPerson => 'Ipakita lang ito sa tamang tao.';

  @override
  String get historyYouLockedMessage => 'Nag-lock ka ng mensahe';

  @override
  String get historyYouOpenedMessage => 'Nagbukas ka ng mensahe';

  @override
  String historyYouLockedFile(String file) {
    return 'Ni-lock mo ang $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Binuksan mo ang $file';
  }

  @override
  String get historyTapToRead => 'i-tap para basahin';

  @override
  String get historyTapToSee => 'i-tap para makita';

  @override
  String get fileCardLocked => 'Naka-lock';

  @override
  String get fileCardKeptInSafe => 'Naka-lock na nakatago sa Aking Safe';

  @override
  String get lockedPreviewLabel => 'Naka-lock na bersyon · ligtas ipadala';

  @override
  String get confirmCopied => 'Nakopya';

  @override
  String get confirmHandedOver => 'Naipasa na';

  @override
  String get safetyGridLabel => 'Mga safety number';

  @override
  String lockoutWaitLeft(String time) {
    return 'Maghintay ng $time';
  }

  @override
  String get settingsLookAndLanguage => 'Itsura at wika';

  @override
  String get settingsLook => 'Itsura';

  @override
  String get settingsLanguage => 'Wika';

  @override
  String get lookLikeMyPhone => 'Gaya ng phone ko';

  @override
  String get lookLight => 'Maliwanag';

  @override
  String get lookDark => 'Madilim';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'May maliliit na karakter na nagbabantay sa iyong safe at mga lock. Para lang sa saya.';

  @override
  String get fuzzzyCastOn =>
      'Naka-on ang Fuzzzy Cast. Nagbabantay na ang iyong mga guwardiya.';

  @override
  String get softSounds => 'Mahihinang tunog';

  @override
  String get safeLockedTitle => 'Naka-lock ang Aking Safe';

  @override
  String get safeLockButton => 'I-lock ang Aking Safe';

  @override
  String get safeOpensWithMaster => 'Bubukas gamit ang iyong master password.';

  @override
  String get safeOpensWithOwn => 'Bubukas gamit ang password ng iyong safe.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Buksan gamit ang Face ID',
        'touchId': 'Buksan gamit ang Touch ID',
        'fingerprint': 'Buksan gamit ang fingerprint',
        'face': 'Buksan gamit ang Face Unlock',
        'other': 'Buksan gamit ang fingerprint o mukha',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Gamitin ang master password';

  @override
  String get safeUseSafePassword => 'Gamitin ang password ng safe';

  @override
  String get safePasswordField => 'Password ng safe';

  @override
  String get safeOpenButton => 'Buksan ang Aking Safe';

  @override
  String get safeUseRecoveryKey => 'Gamitin ang recovery key';

  @override
  String get safeWrongPassword => 'Mali. Subukan ulit.';

  @override
  String get safeTooManyTries => 'Masyadong maraming subok.';

  @override
  String get safeCouldNotOpen => 'Hindi nabuksan ang Aking Safe. Subukan ulit.';

  @override
  String get safeRecoveryTitle => 'I-type ang iyong recovery key';

  @override
  String get safeRecoveryLine =>
      'Hindi mahalaga ang mga space at malalaking titik.';

  @override
  String get safeRecoveryNoKey =>
      'Walang key? Kung gayon, walang makakabukas nito.';

  @override
  String get safeRecoveryNewPassword => 'Bagong password ng safe';

  @override
  String get safeSearch => 'Maghanap';

  @override
  String get safeAllGroups => 'Lahat ng grupo';

  @override
  String get safeNewGroup => 'Bagong grupo';

  @override
  String get safeEmptyTitle => 'Wala pang laman dito';

  @override
  String get safeEmptyLine => 'I-tap ang Magdagdag.';

  @override
  String get safeNothingFound => 'Walang nakita';

  @override
  String get safeTryAnotherWord => 'Sumubok ng ibang salita.';

  @override
  String get safeLoadError =>
      'Hindi na-load ang Aking Safe. I-lock ito at buksan ulit.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Kusang nagla-lock pagkalipas ng $minutes minutong wala ka';
  }

  @override
  String get safeAdd => 'Magdagdag';

  @override
  String get safeAddTitle => 'Idagdag sa Aking Safe';

  @override
  String get safeUsername => 'Username o email';

  @override
  String get safeWebsite => 'Website';

  @override
  String get safeNotes => 'Mga Tala';

  @override
  String get safeShowPassword => 'Ipakita ang password';

  @override
  String get safeHidePassword => 'Itago ang password';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Nakopya · mabubura sa loob ng $seconds s';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Nabubura ang mga nakopyang password pagkalipas ng $seconds segundo.';
  }

  @override
  String get safeCleared => 'Nabura na.';

  @override
  String get safeCopyOff => 'Naka-off ang pagkopya sa Mga Setting.';

  @override
  String get safeGroup => 'Grupo';

  @override
  String get safeNoGroup => 'Walang grupo';

  @override
  String get safeMove => 'Ilipat';

  @override
  String get safeEdit => 'I-edit';

  @override
  String safeMoreFor(String title) {
    return 'Higit pa para sa $title';
  }

  @override
  String get safeSaveTip =>
      'Bibigyan ka ng I-save ng karaniwang kopya. Sa iyo na iyon.';

  @override
  String get safeMoveToGroup => 'Ilipat sa isang grupo';

  @override
  String safeDeleteTitle(String title) {
    return 'I-delete ang $title?';
  }

  @override
  String get safeDeleteLine =>
      'Tuluyan itong aalis sa Aking Safe. Walang undo.';

  @override
  String get safeDeleted => 'Na-delete sa Aking Safe.';

  @override
  String safeMovedTo(String group) {
    return 'Inilipat sa $group.';
  }

  @override
  String get safeMovedOut => 'Inalis sa grupo nito.';

  @override
  String get safeSaved => 'Na-save sa Aking Safe.';

  @override
  String get safeItemLoadFailed => 'Hindi ito mabuksan. Subukan ulit.';

  @override
  String get safeSaveFailed => 'Hindi na-save. Subukan ulit.';

  @override
  String get safeGroupName => 'Pangalan ng grupo';

  @override
  String get safeGroupHint => 'hal. Pamilya';

  @override
  String get safeAddGroup => 'Magdagdag ng grupo';

  @override
  String get safeNewPasswordTitle => 'Bagong password';

  @override
  String get safeNewNoteTitle => 'Bagong tala';

  @override
  String get safeNewFileTitle => 'Bagong file';

  @override
  String get safeTitle => 'Pamagat';

  @override
  String get safeTitleHintPassword => 'hal. App ng bangko';

  @override
  String get safeTitleHintNote => 'hal. Numero ng pasaporte';

  @override
  String get safeTitleHintFile => 'hal. Insurance ng bahay';

  @override
  String get safeOptional => 'opsyonal';

  @override
  String get safeNoteHint => 'Kahit anong gusto mong ingatan';

  @override
  String get safeChooseFile => 'Pumili ng file';

  @override
  String get safeOriginalStays => 'Mananatili kung nasaan ito ang orihinal mo.';

  @override
  String get safeChangeFile => 'Palitan';

  @override
  String get safeChooseFileFirst => 'Pumili muna ng file.';

  @override
  String get accessWelcomeLine => 'I-lock ito. Sila lang ang makakabukas.';

  @override
  String get accessWelcomeTag => 'Walang account · walang napupunta online';

  @override
  String get accessStart => 'Magsimula';

  @override
  String get accessHowItWorks => 'Paano ito gumagana';

  @override
  String get accessHowAddPerson => 'Magdagdag ng tao';

  @override
  String get accessHowLockForThem => 'Mag-lock para sa kanila';

  @override
  String get accessHowTheyOpenOnce => 'Bubuksan nila ito, nang isang beses';

  @override
  String get accessWhyOnce => 'Bakit isang beses?';

  @override
  String get accessHowTip =>
      'Isang master password ang nagbabantay sa lahat. Gagawin mo ito sa susunod.';

  @override
  String get accessContinue => 'Magpatuloy';

  @override
  String get accessStepPassword => 'Password';

  @override
  String get accessMakeMasterPassword => 'Gumawa ng master password';

  @override
  String get accessTypeItAgain => 'I-type ulit';

  @override
  String get accessNoResetBold => 'Walang reset.';

  @override
  String get accessNoResetLine =>
      'Kapag nawala ito at ang recovery key mo, mawawala ang lahat.';

  @override
  String get accessUnderstandNoAccess =>
      'Naiintindihan ko: kapag walang password at walang key, walang access.';

  @override
  String get accessPasswordsDontMatch => 'Hindi pa sila tugma.';

  @override
  String get accessStrengthWeak => 'Mahina';

  @override
  String get accessStrengthFair => 'Katamtaman';

  @override
  String get accessStrengthGood => 'Mabuti';

  @override
  String get accessStrengthStrong => 'Malakas';

  @override
  String get accessStrengthHintEmpty => 'Tip: ilang random na salita.';

  @override
  String get accessStrengthHintWeak => 'Habaan pa.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Madaling hulaan. Mas malakas ang ilang random na salita. Magagamit mo pa rin ito.';

  @override
  String get accessStrengthHintFair => 'Magdagdag ng ilan pang salita.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Puwede pa itong palakasin. Magdagdag ng ilan pang salita. Magagamit mo pa rin ito.';

  @override
  String get accessStrengthHintGood => 'Mahirap hulaan.';

  @override
  String get accessStrengthHintStrong => 'Napakahirap hulaan.';

  @override
  String accessStrengthLabel(String level) {
    return 'Lakas ng password: $level';
  }

  @override
  String get accessShowPassword => 'Ipakita ang password';

  @override
  String get accessHidePassword => 'Itago ang password';

  @override
  String get accessYourRecoveryKey => 'Ang iyong recovery key';

  @override
  String get accessRecoverySpare =>
      'Ang reserba mo, kung makalimutan mo ang password.';

  @override
  String get accessPrint => 'I-print';

  @override
  String get accessSaveAsFile => 'I-save bilang file';

  @override
  String get accessSaved => 'Na-save';

  @override
  String get accessKeepOffPhone =>
      'Itago ito sa labas ng phone na ito. Kahit sino na may hawak nito ay makakabukas ng lahat.';

  @override
  String get accessKeptItSafe => 'Naitago ko na ito nang ligtas';

  @override
  String get accessSkipForNow => 'Laktawan muna';

  @override
  String get accessSkipKeyTitle => 'Laktawan ang recovery key?';

  @override
  String get accessSkipKeyMessage =>
      'Kung makalimutan mo ang password nang wala ito, mawawala ang lahat. Puwede kang gumawa nito mamaya sa Mga Setting.';

  @override
  String get accessSkipKeyKeep => 'Itago na ito ngayon';

  @override
  String get accessSkipKeyAnyway => 'Laktawan pa rin';

  @override
  String get accessPrintPreview => 'Preview ng pag-print';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · recovery key';

  @override
  String get accessPrintLine1 =>
      'Binubuksan ang Fuzzzy Ink at Aking Safe kung makalimutan mo ang password.';

  @override
  String get accessPrintLine2 =>
      'Kahit sino na may hawak ng key na ito at ng phone mo ay makakabukas ng lahat. Ilayo ito sa phone mo.';

  @override
  String get accessPrintLine3 =>
      'Kapag nawala ang password mo at ang key na ito, wala nang mababawi.';

  @override
  String accessPrintMade(String date) {
    return 'Ginawa noong $date. Hihinto ang key na ito kapag gumawa ng bago sa Mga Setting.';
  }

  @override
  String get accessPrintHint =>
      'Bubukas ang share menu ng phone mo. Piliin doon ang Print, hindi ang Save to Photos o isang cloud app.';

  @override
  String get accessPrintHintIos =>
      'Pumili ng printer. Diretsong mapupunta roon ang key, walang kopyang nase-save.';

  @override
  String get accessPrintHintMac =>
      'Bubukas ang print window. Piliin ang iyong printer, hindi ang Save as PDF.';

  @override
  String get accessPrintFailed =>
      'Hindi nagawa ang print sheet. Subukan ang I-save bilang file.';

  @override
  String get accessStepQuickUnlock => 'Mabilis na pag-unlock';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'I-unlock gamit ang Face ID?',
        'touchId': 'I-unlock gamit ang Touch ID?',
        'fingerprint': 'I-unlock gamit ang fingerprint mo?',
        'face': 'I-unlock gamit ang mukha mo?',
        'other': 'I-unlock gamit ang fingerprint o mukha mo?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Gagana pa rin palagi ang password mo.';

  @override
  String get accessBioTip =>
      'Kusang nagla-lock pagkalipas ng 5 minutong wala ka';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Gamitin ang Face ID',
        'touchId': 'Gamitin ang Touch ID',
        'fingerprint': 'Gamitin ang fingerprint',
        'face': 'Gamitin ang Face Unlock',
        'other': 'Gamitin ang fingerprint o mukha',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Hindi muna';

  @override
  String get accessReadyTitle => 'Handa ka na';

  @override
  String get accessAddFirstPerson => 'Idagdag ang una mong tao';

  @override
  String get accessLookAround => 'Tumingin-tingin muna';

  @override
  String get accessLockedTitle => 'Naka-lock ang Fuzzzy Ink';

  @override
  String get accessWrongPassword => 'Mali. Subukan ulit.';

  @override
  String get accessTooManyTries => 'Masyadong maraming subok.';

  @override
  String get accessForgotPassword => 'Nakalimutan ang password?';

  @override
  String get accessLinkWaiting =>
      'May naghihintay na link. Mag-unlock para buksan ito.';

  @override
  String get accessFileWaiting =>
      'May naghihintay na file. Mag-unlock para buksan ito.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Nagbago ang Face ID, kaya naka-off ang mabilis na pag-unlock. I-on ito ulit sa Mga Setting.',
        'touchId':
            'Nagbago ang Touch ID, kaya naka-off ang mabilis na pag-unlock. I-on ito ulit sa Mga Setting.',
        'fingerprint':
            'Nagbago ang mga fingerprint mo, kaya naka-off ang mabilis na pag-unlock. I-on ito ulit sa Mga Setting.',
        'face':
            'Nagbago ang Face Unlock mo, kaya naka-off ang mabilis na pag-unlock. I-on ito ulit sa Mga Setting.',
        'other':
            'Nagbago ang fingerprint o mukha mo, kaya naka-off ang mabilis na pag-unlock. I-on ito ulit sa Mga Setting.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Na-off ng isang update ang mabilis na pag-unlock para maging mas ligtas. I-on ito ulit sa Mga Setting.';

  @override
  String get accessRecoveryKeyHeader => 'Recovery key';

  @override
  String get accessTypeRecoveryKey => 'I-type ang iyong recovery key';

  @override
  String get accessSpacesDontMatter =>
      'Hindi mahalaga ang mga space at malalaking titik.';

  @override
  String get accessNoKeyNothing =>
      'Walang key? Kung gayon, walang makakabukas nito.';

  @override
  String get accessKeyTooShort => 'May 8 grupo ng 4 ang recovery key.';

  @override
  String get accessKeyDoesntMatch =>
      'Hindi tugma ang key na iyan. Tingnan ang bawat grupo.';

  @override
  String get accessNewMasterPassword => 'Bagong master password';

  @override
  String get accessKeyAccepted => 'Tinanggap ang key.';

  @override
  String get accessSaveNewPassword => 'I-save ang bagong password';

  @override
  String get accessNewPasswordSaved => 'Na-save ang bagong master password.';

  @override
  String get accessSettingsKeepingSafe => 'Pag-iingat dito';

  @override
  String get accessChangeIt => 'Palitan ito';

  @override
  String get accessMakeNewOne => 'Gumawa ng bago';

  @override
  String get accessNoKeyYet => 'Wala pa';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Fingerprint',
        'face': 'Face Unlock',
        'other': 'Fingerprint o mukha',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Wala sa device na ito';

  @override
  String get accessLockTheApp => 'I-lock ang app';

  @override
  String accessLockAfter(String time) {
    return 'Pagkalipas ng $time';
  }

  @override
  String get accessLockNow => 'I-lock ngayon';

  @override
  String get accessLockAfterTitle => 'I-lock ang app pagkalipas ng';

  @override
  String get accessRightAway => 'Agad-agad';

  @override
  String get accessOneMinute => '1 minuto';

  @override
  String get accessFiveMinutes => '5 minuto';

  @override
  String get accessFifteenMinutes => '15 minuto';

  @override
  String get accessOneHour => '1 oras';

  @override
  String get accessRecommended => 'inirerekomenda';

  @override
  String get accessOpensWith => 'Bubukas gamit ang';

  @override
  String get accessItsOwnPassword => 'Sariling password nito';

  @override
  String get accessCopyPasswords => 'Kopyahin ang mga password';

  @override
  String get accessClearsAfter30 => 'Nabubura pagkalipas ng 30 segundo';

  @override
  String get accessOff => 'Naka-off';

  @override
  String get accessSoftSoundsSoon => 'Darating sa isang update';

  @override
  String get accessHelp => 'Tulong';

  @override
  String get accessHowFuzzzyInkWorks => 'Paano gumagana ang Fuzzzy Ink';

  @override
  String get accessPrivacyTermsSupport => 'Privacy, mga tuntunin at suporta';

  @override
  String get accessOpensYourBrowser => 'Bubuksan ang iyong browser';

  @override
  String get accessBrowserTip =>
      'Bubuksan ang iyong browser. Ang app mismo ay hindi kailanman nag-o-online.';

  @override
  String get accessDeveloper => 'Developer';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · bersyon $version (build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'I-on ang Face ID',
        'touchId': 'I-on ang Touch ID',
        'fingerprint': 'I-on ang fingerprint',
        'face': 'I-on ang Face Unlock',
        'other': 'I-on ang fingerprint o mukha',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine =>
      'I-type nang isang beses ang iyong master password.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID para sa Aking Safe',
        'touchId': 'Touch ID para sa Aking Safe',
        'fingerprint': 'Fingerprint para sa Aking Safe',
        'face': 'Face Unlock para sa Aking Safe',
        'other': 'Fingerprint o mukha para sa Aking Safe',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'I-type nang isang beses ang sariling password ng Aking Safe.';

  @override
  String get accessTurnOn => 'I-on';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Naka-on ang Face ID.',
        'touchId': 'Naka-on ang Touch ID.',
        'fingerprint': 'Naka-on ang fingerprint.',
        'face': 'Naka-on ang Face Unlock.',
        'other': 'Naka-on ang fingerprint o mukha.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Password ng Aking Safe';

  @override
  String get accessChangeMasterPassword => 'Palitan ang master password';

  @override
  String get accessCurrentPassword => 'Kasalukuyang password';

  @override
  String get accessNewPassword => 'Bagong password';

  @override
  String get accessRecoveryKeepsWorking =>
      'Patuloy na gagana ang iyong recovery key.';

  @override
  String get accessChangePassword => 'Palitan ang password';

  @override
  String get accessMasterPasswordChanged => 'Napalitan ang master password.';

  @override
  String get accessMakeNewKey => 'Gumawa ng bagong key';

  @override
  String get accessOldKeyStops => 'Hihinto sa paggana ang lumang key.';

  @override
  String get accessSafePasswordToo =>
      'May sariling password ang Aking Safe. I-type din ito, para mabuksan ng bagong key ang Aking Safe.';

  @override
  String get accessYourNewKey => 'Ang iyong bagong key';

  @override
  String get accessNoPasswordNoKey =>
      'Kapag walang password at walang key, walang access.';

  @override
  String get accessNewKeyKept => 'Naitakda na ang iyong bagong recovery key.';

  @override
  String get accessSafeOpensWith => 'Bubukas ang Aking Safe gamit ang';

  @override
  String get accessSimplestRecommended => 'Pinakasimple. Inirerekomenda.';

  @override
  String get accessOneMoreToRemember => 'Isa pang tatandaan';

  @override
  String get accessSafePassword => 'Password ng safe';

  @override
  String get accessSaveSafePassword => 'I-save ang password ng safe';

  @override
  String get accessSafeHasOwnPassword =>
      'May sariling password na ang Aking Safe.';

  @override
  String get accessSafeGetsNewKey =>
      'Susunod, bibigyan ka ng bagong recovery key. Bubuksan nito ang Aking Safe, at hihinto sa paggana ang lumang key.';

  @override
  String get accessUseMasterPassword => 'Gamitin ang master password';

  @override
  String get accessSafeUsesMaster =>
      'Bubukas ulit ang Aking Safe gamit ang iyong master password.';

  @override
  String get accessSafeNotMadeYet =>
      'Hindi pa nagagawa ang Aking Safe. Buksan ito nang isang beses mula sa tab nito.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Ang master password mo, para kumpirmahin';

  @override
  String get accessHowOnceTitle => 'Isang beses nabubuksan ang bawat bagay';

  @override
  String get accessHowOnceBody =>
      'Kapag binuksan, nauubos ang key nito. May kopyang naiiwan sa iyong kasaysayan.';

  @override
  String get accessHowHistoryTitle =>
      'Nananatili sa phone na ito ang kasaysayan';

  @override
  String get accessHowHistoryBody =>
      'Naka-lock gamit ang master password mo. Hindi ito mababasa ng bagong phone. I-save bilang file ang kasaysayan ng isang tao para may kopya ka.';

  @override
  String get accessHowOrderTitle => 'Buksan nang sunod-sunod';

  @override
  String get accessHowOrderBody =>
      'Ang napakalumang mensahe ay baka masyado nang luma para mabuksan. Kung gayon, hilingin sa kanila na i-lock ito ulit.';

  @override
  String get accessHowCheckTitle => 'Pagsuri sa isang tao';

  @override
  String get accessHowCheckBody =>
      'Parehong larawan sa dalawang phone: walang nakapagitna. Ang \"Nasuri\" ay sarili mong tala.';

  @override
  String get accessHowLinksTitle => 'Mga link';

  @override
  String get accessHowLinksBody =>
      'Ang nasa likod ng # ay hindi kailanman umaabot sa aming website.';

  @override
  String get accessHowFilesTitle => 'Mga file na sine-save mo';

  @override
  String get accessHowFilesBody =>
      'Naka-lock na file lang ang itinatago ng app. Ikaw na ang magpoprotekta sa naka-save na kopya.';

  @override
  String get accessHowHoodTitle => 'Sa loob ng app';

  @override
  String get accessHowHoodBody =>
      'Gumagamit ang mga mensahe ng Olm double ratchet (vodozemac, independiyenteng na-audit): bagong key sa bawat mensahe. Sinisilyuhan ang mga file gamit ang XChaCha20-Poly1305 nang paisa-isang bahagi. Dumaraan sa Argon2id ang mga password. Nasa native core ng app ang mga key at hindi kailanman ipinapadala kahit saan.';

  @override
  String get accessMoreAboutEncryption => 'Higit pa tungkol sa encryption';

  @override
  String personMoreFor(String name) {
    return 'Higit pa para kay $name';
  }

  @override
  String get personNotCheckedLead => 'Hindi pa nasusuri.';

  @override
  String get personNotCheckedAction => 'Suriin ang mga larawan.';

  @override
  String get historyFilterAll => 'Lahat';

  @override
  String get historyFilterLocked => 'Naka-lock';

  @override
  String get historyFilterOpened => 'Nabuksan';

  @override
  String get historyToday => 'Ngayong araw';

  @override
  String get historyYesterday => 'Kahapon';

  @override
  String get historyEmpty => 'Wala pang laman dito.';

  @override
  String get historyEmptyLocked => 'Wala pang naka-lock.';

  @override
  String get historyEmptyOpened => 'Wala pang nabuksan.';

  @override
  String get historyStaysLocked =>
      'Nananatiling naka-lock sa phone na ito ang kasaysayan.';

  @override
  String get historyLoadError => 'Hindi na-load ang kasaysayan.';

  @override
  String waitingCardTitle(String name) {
    return 'Hinihintay ang pagtanggap ni $name';
  }

  @override
  String get waitingShareInviteAgain => 'Ibahagi ulit ang imbitasyon';

  @override
  String get waitingGotReply => 'Natanggap ko ang pagtanggap';

  @override
  String get personMenuCheckNumbers => 'Suriin ang mga larawan';

  @override
  String get personMenuNotCheckedYet => 'Hindi pa nasusuri';

  @override
  String get personMenuSendReplyAgain => 'Ipadala ulit ang pagtanggap ko';

  @override
  String get personMenuSaveHistory => 'I-save bilang file ang kasaysayan';

  @override
  String get personMenuSaveHistoryHint => 'Naka-lock gamit ang password';

  @override
  String personMenuRemove(String name) {
    return 'Alisin si $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Alisin si $name?';
  }

  @override
  String get removePersonBody =>
      'Aalis sa phone na ito ang kanilang kasaysayan at mga file. Walang undo.';

  @override
  String get removePersonConfirm => 'Alisin';

  @override
  String removePersonDone(String name) {
    return 'Inalis si $name.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Hindi naalis si $name. Subukan ulit.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'I-save ang kasaysayan ninyo ni $name';
  }

  @override
  String get exportHistoryLine =>
      'Isang file, naka-lock gamit ang password na ito.';

  @override
  String get exportHistoryPassword => 'Password para sa file';

  @override
  String get exportHistorySave => 'I-save ang file';

  @override
  String get exportHistorySaved => 'Na-save bilang file ang kasaysayan.';

  @override
  String itemForName(String name) {
    return 'Para kay $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Ni-lock mo ito · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Binuksan $day · $time';
  }

  @override
  String get itemShareAgain => 'Ibahagi ulit';

  @override
  String get itemCopyLocked => 'Kopyahin ang naka-lock';

  @override
  String get itemOnlyLockedKept => 'Ang naka-lock na kopya lang ang itinatago.';

  @override
  String get itemSave => 'I-save';

  @override
  String get itemUnreadable =>
      'Hindi mababasa ang mensaheng ito sa phone na ito.';

  @override
  String get itemDone => 'Tapos na';

  @override
  String get inviteStepName => 'Pangalan';

  @override
  String get inviteStepSend => 'Ipadala';

  @override
  String get inviteWhoFor => 'Para kanino ito?';

  @override
  String get inviteTheirName => 'Pangalan nila';

  @override
  String get inviteNameHint => 'hal. Tamar';

  @override
  String get inviteOnlyYouSee => 'Ikaw lang ang nakakakita nito.';

  @override
  String get inviteMake => 'Gawin ang imbitasyon';

  @override
  String get inviteNameTaken => 'May tao ka nang ganitong pangalan.';

  @override
  String get inviteMakeFailed => 'Hindi nagawa ang imbitasyon. Subukan ulit.';

  @override
  String inviteSendTo(String name) {
    return 'Ipadala ito kay $name';
  }

  @override
  String get inviteDoneForNow => 'Tapos na muna';

  @override
  String inviteGotNameReply(String name) {
    return 'Natanggap ko ang pagtanggap ni $name';
  }

  @override
  String get inviteSharedLine => 'Ipinasa sa iyong share menu.';

  @override
  String get inviteConnecting => 'Kumokonekta…';

  @override
  String get inviteLoadFailed =>
      'Hindi nabasa ang imbitasyon. Isara at buksan ito ulit.';

  @override
  String get replyOpenTitle => 'Buksan ang pagtanggap';

  @override
  String get pasteItHint => 'Kinopyang text o link';

  @override
  String get chooseFile => 'Pumili ng file';

  @override
  String get chooseFileHint => 'Ang file na ipinadala nila';

  @override
  String get replyNothingToPaste =>
      'Walang mai-paste. Kopyahin muna ang pagtanggap.';

  @override
  String get inviteNothingToPaste =>
      'Walang mai-paste. Kopyahin muna ang imbitasyon.';

  @override
  String get notAReply => 'Hindi iyan pagtanggap. Tingnan ang na-paste mo.';

  @override
  String get couldNotReadFile => 'Hindi nabasa ang file na iyan.';

  @override
  String get replyNotConnected =>
      'Hindi kayo naikonekta ng pagtanggap na iyan. Hingin ito ulit.';

  @override
  String get gotStepOpen => 'Buksan ito';

  @override
  String get gotStepReply => 'Pagtanggap';

  @override
  String get gotOpenTitle => 'Buksan ang imbitasyon';

  @override
  String get gotInviteGood => 'Ayos ang imbitasyon.';

  @override
  String get gotInviteOlderApp =>
      'Galing sa mas lumang Fuzzzy Ink ang imbitasyong ito. Masusuri mo lang ang taong ito gamit ang buong numero.';

  @override
  String get gotWhoSent => 'Sino ang nagpadala?';

  @override
  String get gotAccept => 'Tanggapin';

  @override
  String get gotOwnInviteTitle => 'Sarili mong imbitasyon iyan';

  @override
  String get gotOwnInviteLine => 'Ipadala ito sa kausap mo.';

  @override
  String get gotAlreadyTitle => 'Konektado na kayo';

  @override
  String get gotAlreadyLine => 'Bukas na ang imbitasyong ito sa phone na ito.';

  @override
  String get gotDamagedTitle => 'Hindi ito mabuksan';

  @override
  String get gotDamagedLine =>
      'Baka putol ito o para sa ibang tao. Hilingin sa kanila na ipadala ito ulit.';

  @override
  String get gotAcceptFailed => 'Hindi natanggap ang imbitasyon. Subukan ulit.';

  @override
  String replySendTo(String name) {
    return 'Ipadala ang iyong pagtanggap kay $name';
  }

  @override
  String get replySameWay =>
      'Sa parehong paraan kung paano dumating ang imbitasyon.';

  @override
  String get replyCheckTip =>
      'Pagkatapos, sabay ninyong suriin ang mga larawan.';

  @override
  String get stepInviteOpened => 'Nabuksan ang imbitasyon';

  @override
  String get stepYouReply => 'Tatanggapin mo';

  @override
  String connectedWith(String name) {
    return 'Konektado kay $name';
  }

  @override
  String isItReally(String name) {
    return 'Si $name ba talaga ito?';
  }

  @override
  String get checkTogether => 'Sabay ninyong suriin ang mga larawan.';

  @override
  String get checkNow => 'Suriin ngayon';

  @override
  String get checkLater => 'Mamaya';

  @override
  String get twiceTitle => 'Baka may ibang tumanggap';

  @override
  String twiceLine(String name) {
    return 'Dalawang beses natanggap ang imbitasyon mo kay $name.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Huwag munang mag-lock ng kahit ano para kay $name.';
  }

  @override
  String get twiceNoteRest => 'Suriin muna ang mga larawan.';

  @override
  String twiceRemove(String name) {
    return 'Alisin si $name, mag-imbita ulit';
  }

  @override
  String get safetyCompare => 'Ikumpara sa tawag, o magkatabi.';

  @override
  String get safetySame => 'Parehong numero';

  @override
  String get safetyDifferent => 'Magkaibang numero';

  @override
  String get safetyMarkNotChecked => 'Markahang hindi nasuri';

  @override
  String safetyCheckedBefore(String name) {
    return 'Nasuri mo na si $name dati.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return 'Hindi nasuri na ngayon si $name.';
  }

  @override
  String get safetyLoadFailed =>
      'Hindi nabasa ang mga numero. Isara at buksan ulit.';

  @override
  String get safetySaveFailed => 'Hindi iyon na-save. Subukan ulit.';

  @override
  String get infoCheckPicturesTitle => 'Bakit susuriin ang mga larawan?';

  @override
  String get infoCheckPicturesLine2 =>
      'Parehong larawan sa dalawang phone: walang nakapagitna.';

  @override
  String get picturesCompare =>
      'Sa tawag, sabihin ninyo sa isa\'t isa ang apat na larawan.';

  @override
  String get picturesSame => 'Parehong larawan';

  @override
  String get picturesDifferent => 'Magkaibang larawan';

  @override
  String picturesWaiting(String name) {
    return 'Lalabas ang mga larawan pagkatapos ng unang mensahe ni $name.';
  }

  @override
  String get picturesBothPhones =>
      'Pareho lang kung apat na larawan ang ipinapakita ng dalawang phone.';

  @override
  String picturesWaitingSent(String name) {
    return 'Nagpadala na ba ng mensahe si $name?';
  }

  @override
  String get picturesHeldBackLead =>
      'Kung gayon, dapat nandito na ang mga larawan.';

  @override
  String get picturesHeldBackRest =>
      'Baka may nakapagitna. Ikumpara ang buong numero.';

  @override
  String get picturesFullNumberLink =>
      'Napakapribado? Ikumpara ang buong numero.';

  @override
  String get picturesFullNumber => 'Ikumpara ang buong numero';

  @override
  String get picturesGridLabel => 'Mga larawang pangkaligtasan';

  @override
  String pictureLabel(int number, String name) {
    return 'Larawan $number: $name';
  }

  @override
  String get picturesNone =>
      'Walang larawan para sa koneksyong ito. Ikumpara na lang ang mga numero.';

  @override
  String get picturesMismatchTitle => 'Baka may nakapagitna';

  @override
  String picturesMismatchLine(String name) {
    return 'Hindi tugma ang mga mensahe ni $name sa imbitasyong tinanggap mo.';
  }

  @override
  String get picturesCompareAgain => 'Ikumpara ulit';

  @override
  String get picturesLoadFailed =>
      'Hindi na-load ang mga larawan. Isara at buksan ulit.';

  @override
  String mismatchLead(String name) {
    return 'Huwag magpadala ng kahit ano kay $name.';
  }

  @override
  String get mismatchRest =>
      'Baka may nakapagitna. Alisin at idagdag sila ulit, mas mabuti kung nang harapan.';

  @override
  String checkedTitle(String name) {
    return 'Si $name talaga ito';
  }

  @override
  String get incomingFileUnreadable =>
      'Hindi nabasa ang file na iyan. Buksan ito ulit mula sa kinaroroonan nito.';

  @override
  String get protectionFromStart => 'Quantum-protected mula sa unang mensahe.';

  @override
  String get protectionOnLead => 'Quantum-protected.';

  @override
  String get protectionOnRest =>
      'Mananatili ang mga naunang mensahe gaya ng dati.';

  @override
  String get protectionSendingLead => 'Quantum-protected ang mga mensahe mo.';

  @override
  String protectionSendingRest(String name) {
    return 'Magiging protektado rin ang kay $name kapag nabuksan nila ang isa sa mga mensahe mo.';
  }

  @override
  String get protectionUpgradingLead => 'Binubuksan ang quantum protection.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Bukas na ito kapag nagpadala ka ng mensahe at sumagot si $name.';
  }

  @override
  String get protectionNotYetLead => 'Hindi pa quantum-protected.';

  @override
  String protectionNotYetRest(String name) {
    return 'Gumagana pa rin ang lahat. Kusa itong bubukas kapag nasa pinakabagong Fuzzzy Ink na si $name at nakapagpadala na kayo ng tig-isang mensahe.';
  }

  @override
  String get quantumCheckOfferLead => 'Bukas na ang quantum protection.';

  @override
  String get quantumCheckOfferAction =>
      'Ikumpara ang bagong numero para makumpirma ito.';

  @override
  String get quantumCheckOfferDismiss => 'Hindi muna';

  @override
  String get safetyNumberV1 =>
      'Bersyon 1. Kung bersyon 3 ang nasa kabilang phone, magpadala kayo ng tig-isang mensahe, saka magkumpara ulit. Kung walang bersyon, i-update muna ang dalawang app.';

  @override
  String get safetyNumberV3FromStart =>
      'Bersyon 3. Dapat bersyon 3 din ang nasa kabilang phone. Kung bersyon 1 ito, huwag itong markahang nasuri: baka may nakapagitna. Alisin at idagdag sila ulit.';

  @override
  String get safetyNumberV3Upgraded =>
      'Bersyon 3. Kung bersyon 1 pa rin ang nasa kabilang phone, magpadala kayo ng tig-isang mensahe, saka magkumpara ulit. Markahan lang itong nasuri kapag bersyon 3 at parehong numero ang nasa dalawa.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Nasuri mo si $name bago bumukas ang quantum protection. Ikumpara ulit ang mga numerong ito para makumpirma ito.';
  }

  @override
  String picturesVersion(int version) {
    return 'Bersyon $version. Dapat parehong bersyon ang nasa dalawang phone.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Nasuri mo si $name bago bumukas ang quantum protection. Ikumpara ang buong numero para makumpirma ito.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Hindi quantum-protected';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Quantum-protected na ang mga mensahe ninyo ni $name, kaya hindi ito binuksan. Hilingin kay $name na i-lock ito ulit.';
  }

  @override
  String get fileUnprotected =>
      'Hindi quantum-protected ang file na ito, kaya hindi ito binuksan. Hilingin sa kanila na i-lock ito ulit.';

  @override
  String get gotInviteNotProtected =>
      'Galing sa mas lumang Fuzzzy Ink ang imbitasyong ito. Magsisimula kayo nang walang quantum protection; kusa itong bubukas kapag nag-update sila.';

  @override
  String get itemNotQuantumProtected => 'Hindi quantum-protected';

  @override
  String get accessKeysMissing =>
      'Nawawala ang mga susi ng Fuzzzy Ink sa secure key storage ng device na ito, pero nandito pa ang mga chat o safe mo. Walang binura. Subukan ulit, o i-restart ang device. Kung wala pa rin ang mga susi, walang mabubuksan dito, at puwede mong piliing burahin ang lahat at magsimula ulit.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Gumamit ng hindi bababa sa $count character. Mainam ang ilang random na salita.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Mas malakas kung $count o higit pang character. Mainam ang ilang random na salita. Magagamit mo pa rin ito.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Lalabas ang bagong numero sa phone ni $name pagkatapos lang nitong buksan ang isa sa mga bago mong mensahe. Saka ikumpara; bago noon, magkaiba ang mga numero.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Hindi mabasa kung paano protektado ang chat na ito, kaya hindi ito mamarkahang nasuri ngayon. Bumalik at buksan ulit ang screen na ito.';

  @override
  String get replyDowngraded =>
      'Hindi ito ang protektadong uri ng sagot na hiningi ng imbitasyon mo. Baka may nasa gitna ninyo. Huwag itong gamitin; gumawa ng bagong imbitasyon, mas mabuti kung personal.';

  @override
  String get openErrorDowngradedTitle =>
      'Hindi ang protektadong sagot na hiningi ng imbitasyon mo';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Baka may nasa gitna ninyo. Huwag itong gamitin. Kung hindi ka sigurado kay $name, ikumpara ang mga numero ninyo, mas mabuti kung personal.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Baka masyado na itong luma, nabuksan na sa phone na ito, o para sa ibang tao.';

  @override
  String get historyNotSavedYet =>
      'Hindi ito naidagdag sa kasaysayan ngayon. Ligtas itong nakatago at idadagdag sa susunod na pag-unlock mo.';

  @override
  String get openErrorKeptTitle => 'Hindi pa nabubuksan';

  @override
  String get fileKeptInHistory =>
      'Ligtas itong nakatago. Buksan ito mula sa kasaysayan ninyo ng taong iyon.';

  @override
  String get eraseFailed =>
      'Hindi nabura ang lahat. Para magsimula ulit, i-clear ang storage ng Fuzzzy Ink sa settings ng device, o i-delete ang app at i-install ulit.';

  @override
  String get lockTextTooLong =>
      'Masyadong mahaba ang text na ito para i-lock bilang mensahe. Paikliin ito, o i-save bilang file at i-lock ang file.';

  @override
  String get openErrorTooLongLine =>
      'Mas mahaba ang text na ito kaysa sa kayang haba ng naka-lock na mensahe. Kung higit pa sa mensahe ang nakopya mo, ang mensahe lang ang kopyahin. Kung talagang isang mahabang mensahe ito, hilingin sa nagpadala na i-save ang text bilang file at i-lock ang file na iyon.';

  @override
  String get historyTooLargeToKeep =>
      'Masyadong malaki ang mensaheng ito para itago sa kasaysayan.';

  @override
  String dropForName(String name) {
    return 'Para i-lock para kay $name, o buksan.';
  }

  @override
  String get dropUnreadable =>
      'Hindi nabasa ang ini-drop mo. I-save muna ito sa computer na ito, saka i-drop dito.';

  @override
  String get filesTitle => 'Mga file mo';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file na ila-lock',
      one: '$count file na ila-lock',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file na bubuksan',
      one: '$count file na bubuksan',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Hindi magagamit ang mga ito';

  @override
  String get filesNotOpened => 'Hindi nabuksan';

  @override
  String get filesNotLocked => 'Hindi na-lock';

  @override
  String get filesAdd => 'Magdagdag ng mga file';

  @override
  String filesRemove(String file) {
    return 'Alisin ang $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nasa listahan na ang $count file.',
      one: 'Nasa listahan na ang $count file.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'I-lock o buksan muna ang ibang mga file, o alisin ang mga ito.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Makakapag-lock ka para kay $name kapag konektado na kayo.';
  }

  @override
  String fileFromOther(String name) {
    return 'Mula kay $name, kaya mapupunta ito sa kasaysayan ninyo ni $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Mensahe mula kay $name';
  }

  @override
  String get fileInvite => 'Imbitasyon';

  @override
  String fileReplyFor(String name) {
    return 'Pagtanggap sa imbitasyon mo kay $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'May dalawang magkaibang pagtanggap sa imbitasyon mo kay $name, kaya baka may ibang tumanggap nito. Tanungin si $name kung alin ang sa kaniya at alisin ang isa.';
  }

  @override
  String get fileIsFolder =>
      'Folder ito. Idagdag ang mga file na nasa loob nito.';

  @override
  String get fileMissing => 'Wala na ito roon. Baka nailipat o nabura na ito.';

  @override
  String get fileOnlyNamedLocked =>
      'May pangalang .fuzz, pero hindi ito ni-lock ng Fuzzzy Ink.';

  @override
  String get fileStopped => 'Itinigil bago ito mabuksan.';

  @override
  String get fileNotLocked => 'Hindi ito na-lock. Subukan ito ulit.';

  @override
  String get fileRead => 'Basahin';

  @override
  String fileOpenNamed(String file) {
    return 'Buksan ang $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'I-save ang $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'File $position sa $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Para sa Buksan ang $count file na ito, hindi para sa I-lock',
      one: 'Para sa Buksan ang $count file na ito, hindi para sa I-lock',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'I-lock pa rin';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file ang na-lock para kay $name',
      one: '$count file ang na-lock para kay $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file ang na-lock gamit ang password',
      one: '$count file ang na-lock gamit ang password',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Walang na-lock';

  @override
  String lockedOpenTogether(String name) {
    return 'Hilingin kay $name na buksan ang lahat nang sabay-sabay, o ang pinakaluma muna. Kapag binuksan muna ang pinakabago, hindi na mabubuksan ang pinakaluma.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibahagi ang $count naka-lock na file',
      one: 'Ibahagi ang $count naka-lock na file',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Ipadala bilang mga file';

  @override
  String get shareSendFilesHint => 'Lahat nang sabay-sabay';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kailangan ng password para sa $count file',
      one: 'Kailangan ng password para sa $count file',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nabuksan niyan ang iba. Kailangan ng ibang password para sa $count file.',
      one:
          'Nabuksan niyan ang iba. Kailangan ng ibang password para sa $count file.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Hindi pa nabubuksan. Kailangang mabuksan muna ang mas luma mula kay $name.';
  }

  @override
  String get openOlderTitle => 'May kulang na mas luma';

  @override
  String openOlderMissing(String name) {
    return 'Wala rito ang mas lumang mga bagay mula kay $name. Kung may iba pa siyang ipinadala sa iyo, buksan muna iyon: pagkatapos ng mga ito, baka hindi na iyon mabuksan.';
  }

  @override
  String get openAnyway => 'Buksan pa rin';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'May mga file na magkapareho ang pangalan, kaya $count sa mga ito ang hindi nakarating. Piliin ulit nang paisa-isa.',
      one:
          'May mga file na magkapareho ang pangalan, kaya $count sa mga ito ang hindi nakarating. Piliin ulit nang paisa-isa.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nag-lock ang app bago matapos ang $count file. Pumili ulit.',
      one: 'Nag-lock ang app bago matapos ang $count file. Pumili ulit.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Ipadala na ang mga ito.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Si $name lang ang makakabukas ng mga ito, nang isang beses bawat isa.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Si $name lang ang makakabukas ng mga ito.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Nila-lock para kay $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Binubuksan ang mula kay $name';
  }

  @override
  String get queueLockingWithPassword => 'Nila-lock gamit ang password';

  @override
  String get queueOpeningWithPassword => 'Binubuksan gamit ang password';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ang natitira',
      one: '$count ang natitira',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Naghihintay';

  @override
  String get queueGoesOn =>
      'Puwede kang umalis sa page na ito. Magpapatuloy ang mga file.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file ang na-lock',
      one: '$count file ang na-lock',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file ang nabuksan',
      one: '$count file ang nabuksan',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ang hindi natapos',
      one: '$count ang hindi natapos',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'I-clear ang mga resultang ito';

  @override
  String get queueStoppedBeforeLock => 'Itinigil bago ito ma-lock.';

  @override
  String get queueTakeOffTitle => 'Alisin ito sa listahan?';

  @override
  String queueTakeOffLine(String name) {
    return 'May iba pa mula kay $name na naghihintay mabuksan. Pagkatapos noon, baka hindi na mabuksan ito o ang isang mas luma na wala rito.';
  }

  @override
  String get queueKeepOnList => 'Panatilihin';

  @override
  String get queueTakeOff => 'Alisin';
}
