// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Afrikaans (`af`).
class FuzzzyInkLocalizationsAf extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsAf([String locale = 'af']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Terug';

  @override
  String get failedToCreateChat =>
      'Kon nie die persoon byvoeg nie. Probeer weer.';

  @override
  String get failedToReadAcceptance => 'Kon nie die aanvaarding lees nie.';

  @override
  String get deleteChat => 'Verwyder persoon';

  @override
  String get cancel => 'Kanselleer';

  @override
  String get delete => 'Skrap';

  @override
  String get copiedToTheClipboard => 'Na die knipbord gekopieer.';

  @override
  String get copy => 'Kopieer';

  @override
  String get share => 'Deel';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Verwyder $personName?';
  }

  @override
  String get failedToGetAcceptance => 'Kon nie die aanvaarding kry nie.';

  @override
  String get errorPickingFiles => 'Fout met die kies van lêers.';

  @override
  String get loading => 'Laai tans';

  @override
  String get failedToProcessFiles => 'Kon nie lêers verwerk nie';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Jy het reeds iemand met hierdie naam.';

  @override
  String get open => 'Maak oop';

  @override
  String get dropFilesHere => 'Los lêers hier';

  @override
  String get basicEncryption => 'Basiese enkripsie';

  @override
  String get customKey => 'Eie sleutel';

  @override
  String get enterYourSecretKey => 'Voer jou geheime sleutel in';

  @override
  String get textToEncryptDecrypt => 'Teks om te enkripteer of te dekripteer';

  @override
  String get encryptText => 'Enkripteer teks';

  @override
  String get decryptText => 'Dekripteer teks';

  @override
  String get result => 'Resultaat';

  @override
  String get processSelectedFiles => 'Verwerk gekose lêers';

  @override
  String get pleaseEnterAKey => 'Voer asseblief \'n sleutel in';

  @override
  String get pleaseSelectFilesToProcess => 'Kies asseblief lêers om te verwerk';

  @override
  String get anUnknownErrorOccurred => '\'n Onbekende fout het voorgekom';

  @override
  String get textAndKeyCannotBeEmpty => 'Teks en sleutel mag nie leeg wees nie';

  @override
  String get encryptionFailed => 'Enkripsie het misluk';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Geënkripteerde teks en sleutel mag nie leeg wees nie';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Dekripsie het misluk. Kyk na jou sleutel of die geënkripteerde teks.';

  @override
  String get next => 'Volgende';

  @override
  String get settings => 'Instellings';

  @override
  String get invalidLink => 'Hierdie skakel is ongeldig of beskadig.';

  @override
  String get alreadyConnected => 'Reeds gekoppel!';

  @override
  String get cantAcceptOwnInvitation =>
      'Jy kan nie jou eie uitnodiging aanvaar nie.';

  @override
  String get chatNotFoundForAcceptance =>
      'Hierdie aanvaarding pas by geen uitnodiging wat jy gestuur het nie.';

  @override
  String get failedToProcessAcceptance =>
      'Kon nie hierdie aanvaardingskakel lees nie.';

  @override
  String get vaultUntitled => 'Sonder titel';

  @override
  String get vaultSave => 'Stoor';

  @override
  String get vaultPasswords => 'Wagwoorde';

  @override
  String get vaultNotes => 'Notas';

  @override
  String get vaultFiles => 'Lêers';

  @override
  String get vaultFileLabel => 'Lêer';

  @override
  String get vaultAll => 'Alles';

  @override
  String get vaultPasswordLabel => 'Wagwoord';

  @override
  String get vaultNoteLabel => 'Nota';

  @override
  String get vaultIncorrectPassword => 'Verkeerde wagwoord';

  @override
  String get vaultForgotPassword =>
      'Wagwoord vergeet? Jou data is geënkripteer en kan nie herwin word nie.';

  @override
  String get unknownError => 'Onbekende fout';

  @override
  String get keyStrengthWeak => 'Swak (te kort)';

  @override
  String get keyStrengthModerate => 'Matig (voeg dalk syfers of letters by)';

  @override
  String get keyStrengthStrong => 'Sterk';

  @override
  String get keyStrengthGood => 'Goed';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Verwerk tans: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Verwerking het misluk';

  @override
  String get chatUnlockTitle => 'Ontsluit Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Verkeerde wagwoord';

  @override
  String get chatAuthUnlock => 'Ontsluit';

  @override
  String get chatAuthResecuringKeys => 'Beveilig jou sleutels opnuut…';

  @override
  String get benchmarkFileEncryption => 'Maatstaf: sluit lêers (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Sluit en open \'n toetslêer van 64 MiB en meld die MB/s';

  @override
  String get benchmarkResult => 'Maatstafresultaat';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Enkripteer: $encrypt MB/s · Dekripteer: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (nie in die MB/s nie)\n$device · bou: $buildMode';
  }

  @override
  String get close => 'Maak toe';

  @override
  String get chatAuthPasswordTooWeak =>
      'Wagwoord is te swak. Gebruik \'n langer een met letters, syfers en simbole.';

  @override
  String get accessPasswordFirst => 'Tik eers \'n wagwoord in.';

  @override
  String get biometricNotStrongEnough =>
      'Vingerafdruk- of gesigontsluiting op hierdie toestel is nie sterk genoeg om jou wagwoord te beskerm nie. Ontsluit steeds met jou wagwoord.';

  @override
  String get biometricNotTurnedOn =>
      'Vinnige ontsluiting is nie aangeskakel nie.';

  @override
  String get vaultBiometricInvalidated =>
      'Jou vingerafdruk of gesig het verander, so vinnige ontsluiting is afgeskakel. Skakel dit weer in Instellings aan.';

  @override
  String get invitationAlreadyUsed => 'Hierdie uitnodiging is reeds gebruik.';

  @override
  String get invalidInvitation =>
      'Hierdie uitnodiging is ongeldig of beskadig.';

  @override
  String get invalidAcceptance =>
      'Hierdie aanvaarding is ongeldig of beskadig.';

  @override
  String get wrongChatBlob => 'Dit behoort aan \'n ander persoon.';

  @override
  String get corruptBlob => 'Dit is nie \'n geldige gesluite boodskap nie.';

  @override
  String get safetyNumberTitle => 'Veiligheidsnommer';

  @override
  String safetyNumberVersion(int version) {
    return 'Weergawe $version. As die ander persoon \'n ander weergawe sien, of geen, werk albei apps by voordat julle vergelyk.';
  }

  @override
  String get wrongPasswordFile =>
      'Verkeerde wagwoord — hierdie lêer gaan nie daarmee oop nie.';

  @override
  String get fileStillArriving =>
      'Hierdie lêer word nog geskryf — wag totdat dit heeltemal aangekom het, en probeer dan weer.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Hierdie lêer kan nie oopgemaak word nie; vra die sender om dit weer te stuur.';

  @override
  String get basicsWrongPassword =>
      'Verkeerde sleutel — hierdie teks gaan nie daarmee oop nie.';

  @override
  String get forwardSecrecyTitle => 'Een keer oopgemaak, op hierdie toestel';

  @override
  String get forwardSecrecyNotice =>
      'Elke gesluite boodskap kan net een keer oopgemaak word, net op hierdie toestel. Jou geskiedenis bly in die app — voer \'n argief uit om dit te rugsteun. \'n Nuwe toestel kan nie ou boodskappe lees nie.';

  @override
  String get aboutEncryptionTitle => 'Oor enkripsie';

  @override
  String get aboutEncryptionHistoryTitle =>
      'Jou geskiedenis op hierdie toestel';

  @override
  String get aboutEncryptionBodyHistory =>
      'Elke teks wat jy sluit of oopmaak, word in die app gehou, per persoon verseël onder \'n sleutel wat net hierdie toestel het. Jou meesterwagwoord beskerm elke sleutel: sonder dit, of jou herstelsleutel, kan niks wat hier gehou word, oopgemaak word nie. My kluis gaan oop met die meesterwagwoord of met sy eie wagwoord; as jy dit sy eie wagwoord gee, kry dit ook \'n nuwe sleutel en \'n nuwe herstelsleutel. Lêers word op dieselfde manier gehou: die app hou net die verseëlde lêer en ontsluit dit net vir die oomblik wat jy dit oopmaak, stoor of deel. \'n Lêer wat jy stoor of deel, is joune — dit verlaat die app as \'n gewone lêer, so beskerm dit soos enige ander lêer. Die app sluit homself ná die onaktiewe tyd wat jy kies, en wanneer dit \'n ruk lank in die agtergrond was. As jy vingerafdruk- of gesigontsluiting aanskakel, word jou wagwoord op hierdie toestel gestoor sodat jou vingerafdruk of gesig dit kan vrystel.';

  @override
  String get aboutEncryptionWindowTitle => 'Maak in volgorde oop';

  @override
  String get aboutEncryptionBodyWindow =>
      'Die app hou sleutels vir oorgeslane boodskappe, maar nie onbeperk nie. \'n Boodskap wat meer as 63 agter die nuutste een is wat jy reeds van daardie persoon oopgemaak het, kan nie meer oopgemaak word nie — die app sê dit is te oud — en hoogstens 40 oorgeslane boodskappe word op \'n slag gehou. Jy kan ook nie jou eie gestuurde boodskappe oopmaak nie; daarom hou die app wat jy gestuur het.';

  @override
  String get aboutEncryptionLinksTitle => 'Boodskapskakels';

  @override
  String get aboutEncryptionBodyLinks =>
      '\'n Skakel dra net die gesluite boodskap, ná die # — die deel wat \'n blaaier nooit na enige bediener stuur nie. \'n Skakel maak nooit self iets oop nie: die app wys van wie dit is en maak dit eers oop wanneer jy op Maak oop tik. \'n Aanvaardingskakel koppel jou eers wanneer jy op Koppel tik.';

  @override
  String get aboutEncryptionErrorsTitle => 'Wat die foute beteken';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Reeds oopgemaak”: hierdie boodskap is al voorheen op hierdie toestel oopgemaak, of sy eenmalige sleutel is weg — meer as 40 boodskappe voor dit is oorgeslaan, of die gesprek het sedertdien \'n paar rondes aanbeweeg — so dit kan nooit hier gelees word nie. “Nie \'n geldige gesluite boodskap nie”: dit is beskadig, onvolledig of behoort aan \'n ander persoon — die app kan dit nie van mekaar onderskei nie. “Te oud”: dit is meer as 63 boodskappe agter die nuutste een wat jy reeds van daardie persoon oopgemaak het. “Verkeerde sleutel” / “Verkeerde wagwoord” (Basies): die sleutel of wagwoord pas nie, of die teks of lêer is beskadig — die app kan dit ook nie van mekaar onderskei nie. By lêers het \'n ontvangs wat misluk of gekanselleer word nadat dit begin het, reeds die lêer se eenmalige sleutel opgebruik: vra die sender om die lêer weer te stuur.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Elke persoon met wie jy koppel, het vier veiligheidsprente en \'n veiligheidsnommer van 60 syfers, albei bereken uit die twee toestelle se identiteitsleutels. Sê die prente vir mekaar tydens \'n oproep, of vergelyk die nommer mondeling of persoonlik: as hulle ooreenstem, het niemand in die middel gesit toe julle gekoppel het nie. Die persoon wat die uitnodiging aanvaar het, sien die prente ná die eerste boodskap van die persoon wat dit gestuur het. “Nagegaan” is jou eie aantekening dat jy dit gedoen het — die app kan dit nie vir jou nagaan nie.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Onder die enjinkap';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Boodskappe gebruik die Olm double ratchet (vodozemac, onafhanklik geoudit) — \'n vars sleutel per boodskap, en dit is wat \'n gesluite boodskap eenmalig maak. Lêers word in stukke met XChaCha20-Poly1305 verseël; \'n beskadigde lêer word geweier en niks bly op die skyf agter nie. Wagwoorde gaan deur Argon2id. Jou geheime sleutels woon in die app se inheemse kern en word nooit iewers heen gestuur nie. Daar is geen webweergawe nie: die kern is inheemse kode.';

  @override
  String get alreadyReceived =>
      'Hierdie lêer is reeds op hierdie toestel ontvang — dit kan nie \'n tweede keer oopgemaak word nie.';

  @override
  String get fileTooOld =>
      'Hierdie lêer is te oud om oop te maak — baie nuwer boodskappe is eerste oopgemaak.';

  @override
  String get fileCorrupt =>
      'Dit is nie \'n geldige gesluite lêer nie — dit is beskadig, onvolledig of van \'n ander persoon.';

  @override
  String get fileCancelled =>
      'Ontvangs is gekanselleer — hierdie lêer kan nou nie op hierdie toestel oopgemaak word nie; vra die sender om dit weer te stuur.';

  @override
  String get exportChatArchiveFailed =>
      'Kon nie die geskiedenis as \'n lêer stoor nie.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Daar is nog geen geskiedenis om te stoor nie.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Ontsluit eers Fuzzzy Ink — jou geskiedenis kan nie gelees word terwyl dit gesluit is nie.';

  @override
  String get couldNotOpenFile => 'Kon nie die lêer oopmaak nie.';

  @override
  String get privacyPolicy => 'Privaatheidsbeleid';

  @override
  String get termsOfUse => 'Gebruiksvoorwaardes';

  @override
  String get support => 'Ondersteuning';

  @override
  String get dataDeletion => 'Skrap jou data';

  @override
  String get couldNotOpenLink => 'Kon nie die skakel oopmaak nie.';

  @override
  String get biometricUnlockChats =>
      'Bevestig dat dit jy is om Fuzzzy Ink te ontsluit';

  @override
  String get biometricUnlockVault =>
      'Bevestig dat dit jy is om My kluis oop te maak';

  @override
  String get biometricUnlockVaultTitle => 'Maak My kluis oop';

  @override
  String get biometricSavePassword =>
      'Bevestig dat dit jy is om vinnige ontsluiting aan te skakel';

  @override
  String get vaultMoveUnfinishedTitle => 'My kluis is nie geskuif nie';

  @override
  String get vaultMoveUnfinishedMessage =>
      'My kluis kon nie na sy beskermde plek in die app geskuif word nie. Niks is geskrap nie. Maak die app toe en weer oop om weer te probeer.';

  @override
  String get copyRefused => 'Net verseëlde teks kan gekopieer word.';

  @override
  String get vaultCopyPassword => 'Kopieer wagwoord';

  @override
  String get saveFile => 'Stoor';

  @override
  String get fileSaved => 'Gestoor.';

  @override
  String get couldNotSaveFile => 'Kon nie die lêer stoor nie.';

  @override
  String get unfuzzingFile => 'Maak tans oop…';

  @override
  String get fileNoPreview =>
      'Hierdie lêer kan nie in die app gewys word nie. Stoor dit om dit met \'n ander app oop te maak.';

  @override
  String get basicsFuzzedFilesTitle => 'Gesluite lêers in die app';

  @override
  String get masterPassword => 'Meesterwagwoord';

  @override
  String get masterPasswordPreviousData =>
      'Hierdie weergawe gebruik \'n meesterwagwoord. Mense, geskiedenis en My kluis van die vroeëre toetsweergawe kan nie daarmee oopgemaak word nie, so hulle sal verwyder word. Lêers wat jy gestoor het, bly waar hulle is.';

  @override
  String get accessSetupInterrupted =>
      'Opstelling is laas nie voltooi nie. \'n Herstelsleutel wat jy toe gesien het, sal nie werk nie. Jy sal \'n nuwe een kry.';

  @override
  String get masterPasswordFailed =>
      'Jou sleutels kon nie geskep word nie. Probeer weer.';

  @override
  String get recoveryKeyTitle => 'Herstelsleutel';

  @override
  String get recoveryKeySaveFailed => 'Die herstelsleutel is nie gestoor nie.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Fuzzzy Ink-herstelsleutel\n\n$key\n\nAs jy jou meesterwagwoord vergeet, kan jy met hierdie sleutel \'n nuwe een stel. Hou dit op \'n veilige plek, weg van die toestel. Sonder jou wagwoord of hierdie herstelsleutel kan niemand — nie eens ons nie — jou data terugkry nie.\n';
  }

  @override
  String get recoveryKeyField => 'Herstelsleutel';

  @override
  String get recoveryKeyTypo =>
      'Hierdie herstelsleutel het \'n tikfout. Kyk na elke groep van vier.';

  @override
  String get recoveryKeyWrong =>
      'Hierdie herstelsleutel maak nie hierdie app oop nie.';

  @override
  String get chatUnlockErase => 'Vee alles uit en begin oor';

  @override
  String get eraseTitle => 'Vee alles uit?';

  @override
  String get eraseMessage =>
      'Jou mense, geskiedenis, My kluis en instellings verlaat hierdie toestel vir altyd. Dit kan nie ontdoen word nie. Lêers wat jy gestoor het, bly waar hulle is.';

  @override
  String get eraseConfirm => 'Vee alles uit';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink kan nie hierdie toestel se veilige sleutelberging lees nie, so dit bly gesluit. Probeer weer; as dit aanhou gebeur, herbegin die toestel.';

  @override
  String get tryAgain => 'Probeer weer';

  @override
  String get appLockNow => 'Sluit Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'Die instelling is nie gestoor nie.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Maak My kluis met my meesterwagwoord oop';

  @override
  String get vaultRecoverySubmit => 'Maak My kluis oop';

  @override
  String get tabHome => 'Tuis';

  @override
  String get tabMySafe => 'My kluis';

  @override
  String get tabSettings => 'Instellings';

  @override
  String get homeLockTitle => 'Sluit';

  @override
  String get homeLockSubtitle => 'Vir een persoon';

  @override
  String get homeOpenTitle => 'Maak oop';

  @override
  String get homeOpenSubtitle => 'Wat jy gekry het';

  @override
  String get homePeople => 'Mense';

  @override
  String homePeopleCount(int count) {
    return 'Mense · $count';
  }

  @override
  String get homeAdd => 'Voeg by';

  @override
  String get homeAddPerson => 'Voeg \'n persoon by';

  @override
  String get homeNoOneYet => 'Nog niemand nie';

  @override
  String get homeLoadError =>
      'Kon nie jou mense laai nie. Maak die app toe en weer oop.';

  @override
  String get stepYouSendInvite => 'Jy stuur \'n uitnodiging';

  @override
  String get stepTheyReply => 'Hulle aanvaar';

  @override
  String get stepInviteSent => 'Uitnodiging gestuur';

  @override
  String stepNameReplies(String name) {
    return '$name aanvaar';
  }

  @override
  String get stepLockForEachOther => 'Sluit vir mekaar';

  @override
  String stepsProgress(int step, int total) {
    return 'Stap $step van $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Stap $step van $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Klaar: $step';
  }

  @override
  String stepNext(String step) {
    return 'Volgende: $step';
  }

  @override
  String get addSendInvite => 'Stuur \'n uitnodiging';

  @override
  String get addYouStart => 'Jy begin';

  @override
  String get addGotInvite => 'Ek het \'n uitnodiging gekry';

  @override
  String get addTheyStarted => 'Hulle het begin';

  @override
  String get chipWaitingForReply => 'Wag vir aanvaarding';

  @override
  String get chipChecked => 'Nagegaan';

  @override
  String get chipNotChecked => 'Nie nagegaan nie';

  @override
  String get personRowWaitingLine => 'Dan kan julle vir mekaar sluit';

  @override
  String waitNoteReply(String name) {
    return 'Sodra $name aanvaar, kan julle boodskappe vir mekaar sluit.';
  }

  @override
  String get waitNoteAnyWay =>
      'Stuur die uitnodiging op enige manier, selfs in die openbaar. Dit bly veilig.';

  @override
  String get linkWhy => 'Hoekom?';

  @override
  String get linkHow => 'Hoe?';

  @override
  String get linkMore => 'Meer';

  @override
  String get linkOpensExplanation => 'Maak \'n verduideliking oop';

  @override
  String get gotIt => 'Reg so';

  @override
  String get infoNoResetTitle => 'Hoekom geen terugstelling nie?';

  @override
  String get infoNoResetLine1 => 'Jou wagwoord verlaat nooit hierdie foon nie.';

  @override
  String get infoNoResetLine2 =>
      'Ons kan dit nie sien nie, so niemand kan dit terugstel nie.';

  @override
  String get infoNoResetLine3 => 'Jou herstelsleutel is die enigste reserwe.';

  @override
  String get infoRecoveryKeyTitle => 'Jou herstelsleutel';

  @override
  String get infoRecoveryKeyLine1 => 'Jou reserwe as jy die wagwoord vergeet.';

  @override
  String get infoRecoveryKeyLine2 =>
      'Dit maak Fuzzzy Ink oop, en My kluis ook.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Druk dit of stoor dit weg van hierdie foon af. Enigiemand met dit en jou foon kan alles oopmaak.';

  @override
  String get infoOpensOnceTitle => 'Hoekom net een keer?';

  @override
  String get infoOpensOnceLine1 => 'Elke gesluite ding het sy eie sleutel.';

  @override
  String get infoOpensOnceLine2 =>
      'Om dit oop te maak, gebruik die sleutel op, op enige foon.';

  @override
  String get infoOpensOnceLine3 => '\'n Kopie bly in jou geskiedenis, gesluit.';

  @override
  String get infoSafeAnywhereTitle => 'Veilig om oral heen te stuur';

  @override
  String get infoSafeAnywhereLine1 => '\'n Uitnodiging kan niks oopmaak nie.';

  @override
  String get infoSafeAnywhereLine2 => 'Net hul aanvaarding koppel julle twee.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Dan gaan julle saam prente na, sodat jy weet dis hulle.';

  @override
  String get infoCheckNumbersTitle => 'Hoekom nommers nagaan?';

  @override
  String get infoCheckNumbersLine1 =>
      'Enigiemand wat jou uitnodiging gesien het, kon dit aanvaar.';

  @override
  String get infoCheckNumbersLine2 =>
      'Dieselfde nommers op albei fone: niemand het tussenin gekom nie.';

  @override
  String get infoFilesTitle => 'Waarheen gaan lêers?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink hou net die gesluite kopie.';

  @override
  String get infoFilesLine2 => 'Maak oop wys dit hier. Niks word gestoor nie.';

  @override
  String get infoFilesLine3 =>
      'Stoor gee jou \'n gewone kopie. Van dan af is dit joune om te beskerm.';

  @override
  String get infoNoCopyingTitle => 'Hoekom geen kopiëring nie?';

  @override
  String get infoNoCopyingLine1 => 'Wat jy oopmaak, bly binne Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Net gesluite teks kan gekopieer word. Dit is oral veilig.';

  @override
  String get infoPasswordLockingTitle => 'Sluit met \'n wagwoord';

  @override
  String get infoPasswordLockingLine1 =>
      'Enigiemand met die wagwoord kan dit oopmaak.';

  @override
  String get infoPasswordLockingLine2 =>
      'Sê die wagwoord. Stuur dit nooit saam met die gesluite ding nie.';

  @override
  String get infoSafePasswordTitle => 'My kluis se eie wagwoord';

  @override
  String get infoSafePasswordLine1 => 'Nog een wagwoord om te onthou.';

  @override
  String get infoSafePasswordLine2 =>
      'Vergeet? Jou herstelsleutel maak My kluis ook oop.';

  @override
  String get tagNoCopyNoScreenshots => 'Geen kopie · geen skermkiekies';

  @override
  String get tagNoCopy => 'Geen kopie';

  @override
  String get lockWhoTitle => 'Vir wie is dit?';

  @override
  String get lockWithPassword => 'Sluit met \'n wagwoord';

  @override
  String get lockNoInviteNeeded => 'Geen uitnodiging nodig nie';

  @override
  String get lockAddPersonFirst => 'Voeg eers \'n persoon by';

  @override
  String get orDivider => 'of';

  @override
  String get openWhatYouGot => 'Maak oop wat jy gekry het';

  @override
  String get openPasteIt => 'Plak dit';

  @override
  String get openPasteItHint => 'Gesluite teks, uitnodiging of aanvaarding';

  @override
  String get openLinksTip =>
      'Skakels en QR-kodes kom hierheen. Niks gaan oop voordat jy op Maak oop tik nie.';

  @override
  String get openNothingToPaste =>
      'Niks om te plak nie. Kopieer eers die gesluite teks.';

  @override
  String get openLockedWithPassword => 'Gesluit met \'n wagwoord';

  @override
  String get lockStepWho => 'Wie';

  @override
  String get lockStepWhat => 'Wat';

  @override
  String lockForName(String name) {
    return 'Sluit vir $name';
  }

  @override
  String get lockKindMessage => 'Boodskap';

  @override
  String get lockKindFile => 'Lêer';

  @override
  String get lockWriteMessageHint => 'Skryf jou boodskap…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Net $name kan dit oopmaak, een keer.';
  }

  @override
  String get lockChooseFile => 'Kies lêers';

  @override
  String get lockDropHint => 'Of los hulle hier op \'n rekenaar';

  @override
  String get lockChangeFile => 'Verander';

  @override
  String get lockPasswordLabel => 'Wagwoord hiervoor';

  @override
  String get lockSayPassword => 'Sê die wagwoord. Moenie dit stuur nie.';

  @override
  String get lockAction => 'Sluit';

  @override
  String get lockWriteSomethingFirst => 'Skryf eers iets.';

  @override
  String get lockChooseFileFirst => 'Kies eers \'n lêer.';

  @override
  String get lockPasswordNotGood => 'Dit moet Goed bereik.';

  @override
  String get lockFailed => 'Kon dit nie sluit nie. Probeer weer.';

  @override
  String get lockStoppedNothingKept => 'Gestop. Niks is gehou nie.';

  @override
  String get workingLocking => 'Sluit tans';

  @override
  String get workingOpening => 'Maak tans oop';

  @override
  String get workingStarting => 'Begin tans…';

  @override
  String get workingPause => 'Pouseer';

  @override
  String get workingGoOn => 'Gaan voort';

  @override
  String get workingPaused => 'Gepouseer';

  @override
  String lockedForName(String name) {
    return 'Gesluit vir $name';
  }

  @override
  String get lockedWithPassword => 'Gesluit met \'n wagwoord';

  @override
  String get lockedNowSendIt => 'Stuur dit nou.';

  @override
  String get lockedSentToShareMenu => 'Na jou deelkieslys gestuur.';

  @override
  String get lockedShareAgain => 'Deel weer';

  @override
  String get lockedCopyText => 'Kopieer gesluite teks';

  @override
  String get lockedSaveFile => 'Stoor gesluite lêer';

  @override
  String get flowDone => 'Klaar';

  @override
  String get openChooseFile => 'Kies lêers';

  @override
  String get openChooseFileHint => 'Een of meer .fuzz-lêers';

  @override
  String get openReading => 'Lees tans…';

  @override
  String openLinkTitle(String name) {
    return 'Maak die boodskap van $name oop?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Maak die lêer van $name oop?';
  }

  @override
  String get openLinkLine =>
      'Dit gaan een keer oop en bly dan in jou geskiedenis met hulle.';

  @override
  String get openLinkOpen => 'Maak oop';

  @override
  String get openLinkNotNow => 'Nie nou nie';

  @override
  String replyLinkTitle(String name) {
    return 'Koppel met $name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Koppel net as $name vir jou hierdie aanvaarding gestuur het.';
  }

  @override
  String get replyLinkConnect => 'Koppel';

  @override
  String get linkWaitsForSafe =>
      '\'n Skakel wag. Dit gaan oop wanneer jy hierdie kluisitem verlaat.';

  @override
  String get fileWaitsForSafe =>
      '\'n Lêer wag. Dit gaan oop wanneer jy hierdie kluisitem verlaat.';

  @override
  String openedFromName(String name) {
    return 'Van $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Pas nou · gehou in $name se geskiedenis';
  }

  @override
  String get openedWithPassword => 'Met \'n wagwoord oopgemaak';

  @override
  String get openedNotKept => 'Pas nou · nie gehou nie';

  @override
  String openedInHistoryNow(String name) {
    return 'Nou in $name se geskiedenis.';
  }

  @override
  String get openedSaveTip =>
      'Stoor gee jou \'n gewone kopie. Dan is dit joune.';

  @override
  String get openPasswordTitle => 'Wat is die wagwoord?';

  @override
  String get openPasswordLabel => 'Wagwoord';

  @override
  String get openPasswordWrong =>
      'Dit maak dit nie oop nie. Kyk weer en probeer weer.';

  @override
  String get openErrorAlreadyTitle => 'Reeds oopgemaak';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Elke gesluite ding gaan een keer oop. Dit is in $name se geskiedenis.';
  }

  @override
  String get openErrorNotYoursTitle => 'Nie van jou mense nie';

  @override
  String get openErrorNotYoursLine => 'Vra hulle eers vir \'n uitnodiging.';

  @override
  String get openErrorDamagedTitle => 'Kan dit nie oopmaak nie';

  @override
  String get openErrorDamagedLine =>
      'Dit is dalk afgesny, te oud of vir iemand anders. Vra hulle om dit weer te sluit.';

  @override
  String get openErrorOldTitle => 'Te oud om oop te maak';

  @override
  String openErrorOldLine(String name) {
    return 'Vra $name om dit weer te sluit.';
  }

  @override
  String get openErrorNewerTitle => 'Benodig \'n nuwer Fuzzzy Ink';

  @override
  String get openErrorNewerLine => 'Werk die app by en probeer dan weer.';

  @override
  String get openErrorOwnTitle => 'Dis jou eie uitnodiging';

  @override
  String get openErrorOwnLine => 'Stuur dit na die ander persoon.';

  @override
  String get openErrorConnectedTitle => 'Reeds gekoppel';

  @override
  String openErrorConnectedLine(String name) {
    return 'Jy en $name is reeds gekoppel.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Dit is nie van Fuzzzy Ink nie';

  @override
  String get openErrorNotFuzzzyLine =>
      'Maak gesluite teks, \'n uitnodiging of \'n aanvaarding oop.';

  @override
  String get openErrorArrivingTitle => 'Kom nog aan';

  @override
  String get openErrorArrivingLine =>
      'Wag totdat die lêer heeltemal aangekom het, en probeer dan weer.';

  @override
  String get openErrorResendTitle => 'Hierdie lêer het nie oopgegaan nie';

  @override
  String get openErrorResendLine =>
      'Dit kan nou nie op hierdie foon oopgaan nie. Vra hulle om dit weer te stuur.';

  @override
  String openErrorGoToName(String name) {
    return 'Gaan na $name';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Kon dit nie oopmaak nie. Probeer weer.';

  @override
  String get shareTitleInvite => 'Deel uitnodiging';

  @override
  String get shareTitleReply => 'Deel aanvaarding';

  @override
  String get shareTitleMessage => 'Deel gesluite boodskap';

  @override
  String get shareTitleFile => 'Deel gesluite lêer';

  @override
  String get shareLineInvite => 'Op enige manier. Selfs in die openbaar.';

  @override
  String get shareLineReply => 'Op enige manier wat jy wil.';

  @override
  String shareLineForName(String name) {
    return 'Net $name kan dit oopmaak.';
  }

  @override
  String get shareLinePassword => 'Hulle het die wagwoord nodig.';

  @override
  String get shareSendLink => 'Stuur \'n skakel';

  @override
  String get shareSendLinkHint => 'Gaan in die app oop';

  @override
  String get shareShowQr => 'Wys \'n QR-kode';

  @override
  String get shareShowQrHint => 'Hulle skandeer dit';

  @override
  String get shareSendFile => 'Stuur as \'n lêer';

  @override
  String get shareSendFileHint => '\'n Klein lêer';

  @override
  String get shareCopyText => 'Kopieer as teks';

  @override
  String get shareCopyTextHint => 'Bly oral gesluit';

  @override
  String get shareCopiedStaysLocked => 'Gekopieer. Dit bly gesluit.';

  @override
  String get qrLabelInvite => 'Jou uitnodiging';

  @override
  String get qrLabelReply => 'Jou aanvaarding';

  @override
  String get qrLabelMessage => 'Gesluite boodskap';

  @override
  String qrLetNameScan(String name) {
    return 'Laat $name dit skandeer.';
  }

  @override
  String get qrLetThemScan => 'Laat hulle dit skandeer.';

  @override
  String get qrSafeToShowAnyone =>
      'Veilig om vir enigiemand te wys. Net hul aanvaarding koppel julle.';

  @override
  String get qrOnlyRightPerson => 'Wys dit net vir die regte persoon.';

  @override
  String get historyYouLockedMessage => 'Jy het \'n boodskap gesluit';

  @override
  String get historyYouOpenedMessage => 'Jy het \'n boodskap oopgemaak';

  @override
  String historyYouLockedFile(String file) {
    return 'Jy het $file gesluit';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Jy het $file oopgemaak';
  }

  @override
  String get historyTapToRead => 'tik om te lees';

  @override
  String get historyTapToSee => 'tik om te sien';

  @override
  String get fileCardLocked => 'Gesluit';

  @override
  String get fileCardKeptInSafe => 'Gesluit gehou in My kluis';

  @override
  String get lockedPreviewLabel => 'Gesluite weergawe · veilig om te stuur';

  @override
  String get confirmCopied => 'Gekopieer';

  @override
  String get confirmHandedOver => 'Oorhandig';

  @override
  String get safetyGridLabel => 'Veiligheidsnommers';

  @override
  String lockoutWaitLeft(String time) {
    return 'Wag $time';
  }

  @override
  String get settingsLookAndLanguage => 'Voorkoms en taal';

  @override
  String get settingsLook => 'Voorkoms';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get lookLikeMyPhone => 'Soos my foon';

  @override
  String get lookLight => 'Lig';

  @override
  String get lookDark => 'Donker';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Mini-karakters bewaak jou kluis en slotte. Net vir die pret.';

  @override
  String get fuzzzyCastOn => 'Fuzzzy Cast is aan. Jou wagte is op hul pos.';

  @override
  String get softSounds => 'Sagte klanke';

  @override
  String get safeLockedTitle => 'My kluis is gesluit';

  @override
  String get safeLockButton => 'Sluit My kluis';

  @override
  String get safeOpensWithMaster => 'Gaan oop met jou meesterwagwoord.';

  @override
  String get safeOpensWithOwn => 'Gaan oop met jou kluiswagwoord.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Maak oop met Face ID',
        'touchId': 'Maak oop met Touch ID',
        'fingerprint': 'Maak oop met vingerafdruk',
        'face': 'Maak oop met gesigontsluiting',
        'other': 'Maak oop met vingerafdruk of gesig',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Gebruik meesterwagwoord';

  @override
  String get safeUseSafePassword => 'Gebruik kluiswagwoord';

  @override
  String get safePasswordField => 'Kluiswagwoord';

  @override
  String get safeOpenButton => 'Maak My kluis oop';

  @override
  String get safeUseRecoveryKey => 'Gebruik herstelsleutel';

  @override
  String get safeWrongPassword => 'Nie reg nie. Probeer weer.';

  @override
  String get safeTooManyTries => 'Te veel pogings.';

  @override
  String get safeCouldNotOpen => 'Kon nie My kluis oopmaak nie. Probeer weer.';

  @override
  String get safeRecoveryTitle => 'Tik jou herstelsleutel';

  @override
  String get safeRecoveryLine => 'Spasies en hoofletters maak nie saak nie.';

  @override
  String get safeRecoveryNoKey =>
      'Geen sleutel nie? Dan kan niks dit oopmaak nie.';

  @override
  String get safeRecoveryNewPassword => 'Nuwe kluiswagwoord';

  @override
  String get safeSearch => 'Soek';

  @override
  String get safeAllGroups => 'Alle groepe';

  @override
  String get safeNewGroup => 'Nuwe groep';

  @override
  String get safeEmptyTitle => 'Nog niks hier nie';

  @override
  String get safeEmptyLine => 'Tik op Voeg by.';

  @override
  String get safeNothingFound => 'Niks gevind nie';

  @override
  String get safeTryAnotherWord => 'Probeer \'n ander woord.';

  @override
  String get safeLoadError =>
      'Kon nie My kluis laai nie. Sluit dit en maak dit weer oop.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Sluit homself ná $minutes minute weg';
  }

  @override
  String get safeAdd => 'Voeg by';

  @override
  String get safeAddTitle => 'Voeg by My kluis';

  @override
  String get safeUsername => 'Gebruikersnaam of e-pos';

  @override
  String get safeWebsite => 'Webwerf';

  @override
  String get safeNotes => 'Notas';

  @override
  String get safeShowPassword => 'Wys wagwoord';

  @override
  String get safeHidePassword => 'Versteek wagwoord';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Gekopieer · word oor $seconds s uitgevee';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Gekopieerde wagwoorde word ná $seconds sekondes uitgevee.';
  }

  @override
  String get safeCleared => 'Uitgevee.';

  @override
  String get safeCopyOff => 'Kopiëring is in Instellings afgeskakel.';

  @override
  String get safeGroup => 'Groep';

  @override
  String get safeNoGroup => 'Geen groep nie';

  @override
  String get safeMove => 'Skuif';

  @override
  String get safeEdit => 'Wysig';

  @override
  String safeMoreFor(String title) {
    return 'Meer vir $title';
  }

  @override
  String get safeSaveTip => 'Stoor gee jou \'n gewone kopie. Dan is dit joune.';

  @override
  String get safeMoveToGroup => 'Skuif na \'n groep';

  @override
  String safeDeleteTitle(String title) {
    return 'Skrap $title?';
  }

  @override
  String get safeDeleteLine =>
      'Dit verlaat My kluis vir altyd. Dit kan nie ontdoen word nie.';

  @override
  String get safeDeleted => 'Uit My kluis geskrap.';

  @override
  String safeMovedTo(String group) {
    return 'Geskuif na $group.';
  }

  @override
  String get safeMovedOut => 'Uit sy groep verwyder.';

  @override
  String get safeSaved => 'In My kluis gestoor.';

  @override
  String get safeItemLoadFailed => 'Kon dit nie oopmaak nie. Probeer weer.';

  @override
  String get safeSaveFailed => 'Kon nie stoor nie. Probeer weer.';

  @override
  String get safeGroupName => 'Groepnaam';

  @override
  String get safeGroupHint => 'bv. Familie';

  @override
  String get safeAddGroup => 'Voeg groep by';

  @override
  String get safeNewPasswordTitle => 'Nuwe wagwoord';

  @override
  String get safeNewNoteTitle => 'Nuwe nota';

  @override
  String get safeNewFileTitle => 'Nuwe lêer';

  @override
  String get safeTitle => 'Titel';

  @override
  String get safeTitleHintPassword => 'bv. Bankapp';

  @override
  String get safeTitleHintNote => 'bv. Paspoortnommer';

  @override
  String get safeTitleHintFile => 'bv. Huisversekering';

  @override
  String get safeOptional => 'opsioneel';

  @override
  String get safeNoteHint => 'Enigiets om veilig te hou';

  @override
  String get safeChooseFile => 'Kies \'n lêer';

  @override
  String get safeOriginalStays => 'Jou oorspronklike bly waar dit is.';

  @override
  String get safeChangeFile => 'Verander';

  @override
  String get safeChooseFileFirst => 'Kies eers \'n lêer.';

  @override
  String get accessWelcomeLine => 'Sluit dit. Net hulle kan dit oopmaak.';

  @override
  String get accessWelcomeTag => 'Geen rekeninge · niks gaan aanlyn nie';

  @override
  String get accessStart => 'Begin';

  @override
  String get accessHowItWorks => 'Hoe dit werk';

  @override
  String get accessHowAddPerson => 'Voeg \'n persoon by';

  @override
  String get accessHowLockForThem => 'Sluit vir hulle';

  @override
  String get accessHowTheyOpenOnce => 'Hulle maak dit oop, een keer';

  @override
  String get accessWhyOnce => 'Hoekom een keer?';

  @override
  String get accessHowTip =>
      'Een meesterwagwoord bewaak alles. Jy maak dit volgende.';

  @override
  String get accessContinue => 'Gaan voort';

  @override
  String get accessStepPassword => 'Wagwoord';

  @override
  String get accessMakeMasterPassword => 'Maak \'n meesterwagwoord';

  @override
  String get accessTypeItAgain => 'Tik dit weer';

  @override
  String get accessNoResetBold => 'Geen terugstelling nie.';

  @override
  String get accessNoResetLine =>
      'Verloor dit en jou herstelsleutel, en alles is weg.';

  @override
  String get accessUnderstandNoAccess =>
      'Ek verstaan: geen wagwoord en geen sleutel beteken geen toegang nie.';

  @override
  String get accessPasswordsDontMatch => 'Hulle stem nog nie ooreen nie.';

  @override
  String get accessStrengthWeak => 'Swak';

  @override
  String get accessStrengthFair => 'Redelik';

  @override
  String get accessStrengthGood => 'Goed';

  @override
  String get accessStrengthStrong => 'Sterk';

  @override
  String get accessStrengthHintEmpty => 'Wenk: \'n paar lukrake woorde.';

  @override
  String get accessStrengthHintWeak => 'Maak dit langer.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Maklik om te raai. \'n Paar lukrake woorde is sterker. Jy kan dit steeds gebruik.';

  @override
  String get accessStrengthHintFair => 'Voeg nog \'n paar woorde by.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Dit kan sterker wees. Voeg nog \'n paar woorde by. Jy kan dit steeds gebruik.';

  @override
  String get accessStrengthHintGood => 'Moeilik om te raai.';

  @override
  String get accessStrengthHintStrong => 'Baie moeilik om te raai.';

  @override
  String accessStrengthLabel(String level) {
    return 'Wagwoordsterkte: $level';
  }

  @override
  String get accessShowPassword => 'Wys wagwoord';

  @override
  String get accessHidePassword => 'Versteek wagwoord';

  @override
  String get accessYourRecoveryKey => 'Jou herstelsleutel';

  @override
  String get accessRecoverySpare => 'Jou reserwe, as jy die wagwoord vergeet.';

  @override
  String get accessPrint => 'Druk';

  @override
  String get accessSaveAsFile => 'Stoor as lêer';

  @override
  String get accessSaved => 'Gestoor';

  @override
  String get accessKeepOffPhone =>
      'Hou dit weg van hierdie foon af. Enigiemand met dit kan alles oopmaak.';

  @override
  String get accessKeptItSafe => 'Ek het dit veilig gebêre';

  @override
  String get accessSkipForNow => 'Slaan nou oor';

  @override
  String get accessSkipKeyTitle => 'Slaan die herstelsleutel oor?';

  @override
  String get accessSkipKeyMessage =>
      'As jy sonder dit jou wagwoord vergeet, is alles verlore. Jy kan later in Instellings een maak.';

  @override
  String get accessSkipKeyKeep => 'Hou dit nou';

  @override
  String get accessSkipKeyAnyway => 'Slaan in elk geval oor';

  @override
  String get accessPrintPreview => 'Drukvoorskou';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · herstelsleutel';

  @override
  String get accessPrintLine1 =>
      'Maak Fuzzzy Ink en My kluis oop as jy jou wagwoord vergeet.';

  @override
  String get accessPrintLine2 =>
      'Enigiemand met hierdie sleutel en jou foon kan alles oopmaak. Hou dit weg van jou foon.';

  @override
  String get accessPrintLine3 =>
      'Verloor jou wagwoord en hierdie sleutel, en niks kan herwin word nie.';

  @override
  String accessPrintMade(String date) {
    return 'Gemaak op $date. \'n Nuwe sleutel uit Instellings stop hierdie een.';
  }

  @override
  String get accessPrintHint =>
      'Jou foon se deelkieslys gaan oop. Kies Druk daar, nie Stoor in Foto\'s of \'n wolk-app nie.';

  @override
  String get accessPrintHintIos =>
      'Kies \'n drukker. Die sleutel gaan reguit daarheen, sonder dat \'n kopie gestoor word.';

  @override
  String get accessPrintHintMac =>
      'Die drukvenster gaan oop. Kies jou drukker, nie Stoor as PDF nie.';

  @override
  String get accessPrintFailed =>
      'Die drukblad kon nie gemaak word nie. Probeer Stoor as lêer.';

  @override
  String get accessStepQuickUnlock => 'Vinnige ontsluiting';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Ontsluit met Face ID?',
        'touchId': 'Ontsluit met Touch ID?',
        'fingerprint': 'Ontsluit met jou vingerafdruk?',
        'face': 'Ontsluit met jou gesig?',
        'other': 'Ontsluit met jou vingerafdruk of gesig?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Jou wagwoord werk ook altyd.';

  @override
  String get accessBioTip => 'Sluit homself ná 5 minute weg';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Gebruik Face ID',
        'touchId': 'Gebruik Touch ID',
        'fingerprint': 'Gebruik vingerafdruk',
        'face': 'Gebruik gesigontsluiting',
        'other': 'Gebruik vingerafdruk of gesig',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Nie nou nie';

  @override
  String get accessReadyTitle => 'Jy is gereed';

  @override
  String get accessAddFirstPerson => 'Voeg jou eerste persoon by';

  @override
  String get accessLookAround => 'Kyk eers rond';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink is gesluit';

  @override
  String get accessWrongPassword => 'Nie reg nie. Probeer weer.';

  @override
  String get accessTooManyTries => 'Te veel pogings.';

  @override
  String get accessForgotPassword => 'Wagwoord vergeet?';

  @override
  String get accessLinkWaiting =>
      '\'n Skakel wag. Ontsluit om dit oop te maak.';

  @override
  String get accessFileWaiting => '\'n Lêer wag. Ontsluit om dit oop te maak.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID het verander, so vinnige ontsluiting is af. Skakel dit weer in Instellings aan.',
        'touchId':
            'Touch ID het verander, so vinnige ontsluiting is af. Skakel dit weer in Instellings aan.',
        'fingerprint':
            'Jou vingerafdrukke het verander, so vinnige ontsluiting is af. Skakel dit weer in Instellings aan.',
        'face':
            'Jou gesigontsluiting het verander, so vinnige ontsluiting is af. Skakel dit weer in Instellings aan.',
        'other':
            'Jou vingerafdruk of gesig het verander, so vinnige ontsluiting is af. Skakel dit weer in Instellings aan.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      '\'n Opdatering het vinnige ontsluiting afgeskakel om dit veiliger te maak. Skakel dit weer in Instellings aan.';

  @override
  String get accessRecoveryKeyHeader => 'Herstelsleutel';

  @override
  String get accessTypeRecoveryKey => 'Tik jou herstelsleutel';

  @override
  String get accessSpacesDontMatter =>
      'Spasies en hoofletters maak nie saak nie.';

  @override
  String get accessNoKeyNothing =>
      'Geen sleutel nie? Dan kan niks dit oopmaak nie.';

  @override
  String get accessKeyTooShort => '\'n Herstelsleutel het 8 groepe van 4.';

  @override
  String get accessKeyDoesntMatch =>
      'Daardie sleutel pas nie. Kyk na elke groep.';

  @override
  String get accessNewMasterPassword => 'Nuwe meesterwagwoord';

  @override
  String get accessKeyAccepted => 'Sleutel aanvaar.';

  @override
  String get accessSaveNewPassword => 'Stoor nuwe wagwoord';

  @override
  String get accessNewPasswordSaved => 'Nuwe meesterwagwoord gestoor.';

  @override
  String get accessSettingsKeepingSafe => 'Hou dit veilig';

  @override
  String get accessChangeIt => 'Verander dit';

  @override
  String get accessMakeNewOne => 'Maak \'n nuwe een';

  @override
  String get accessNoKeyYet => 'Nog geen';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Vingerafdruk',
        'face': 'Gesigontsluiting',
        'other': 'Vingerafdruk of gesig',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Nie op hierdie toestel nie';

  @override
  String get accessLockTheApp => 'Sluit die app';

  @override
  String accessLockAfter(String time) {
    return 'Ná $time';
  }

  @override
  String get accessLockNow => 'Sluit nou';

  @override
  String get accessLockAfterTitle => 'Sluit die app ná';

  @override
  String get accessRightAway => 'Dadelik';

  @override
  String get accessOneMinute => '1 minuut';

  @override
  String get accessFiveMinutes => '5 minute';

  @override
  String get accessFifteenMinutes => '15 minute';

  @override
  String get accessOneHour => '1 uur';

  @override
  String get accessRecommended => 'aanbeveel';

  @override
  String get accessOpensWith => 'Gaan oop met';

  @override
  String get accessItsOwnPassword => 'Sy eie wagwoord';

  @override
  String get accessCopyPasswords => 'Kopieer wagwoorde';

  @override
  String get accessClearsAfter30 => 'Word ná 30 sekondes uitgevee';

  @override
  String get accessOff => 'Af';

  @override
  String get accessSoftSoundsSoon => 'Kom in \'n opdatering';

  @override
  String get accessHelp => 'Hulp';

  @override
  String get accessHowFuzzzyInkWorks => 'Hoe Fuzzzy Ink werk';

  @override
  String get accessPrivacyTermsSupport =>
      'Privaatheid, voorwaardes en ondersteuning';

  @override
  String get accessOpensYourBrowser => 'Maak jou blaaier oop';

  @override
  String get accessBrowserTip =>
      'Maak jou blaaier oop. Die app self gaan nooit aanlyn nie.';

  @override
  String get accessDeveloper => 'Ontwikkelaar';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · weergawe $version (bou $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Skakel Face ID aan',
        'touchId': 'Skakel Touch ID aan',
        'fingerprint': 'Skakel vingerafdruk aan',
        'face': 'Skakel gesigontsluiting aan',
        'other': 'Skakel vingerafdruk of gesig aan',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Tik jou meesterwagwoord een keer.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID vir My kluis',
        'touchId': 'Touch ID vir My kluis',
        'fingerprint': 'Vingerafdruk vir My kluis',
        'face': 'Gesigontsluiting vir My kluis',
        'other': 'Vingerafdruk of gesig vir My kluis',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Tik My kluis se eie wagwoord een keer.';

  @override
  String get accessTurnOn => 'Skakel aan';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID is aan.',
        'touchId': 'Touch ID is aan.',
        'fingerprint': 'Vingerafdruk is aan.',
        'face': 'Gesigontsluiting is aan.',
        'other': 'Vingerafdruk of gesig is aan.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'My kluis se wagwoord';

  @override
  String get accessChangeMasterPassword => 'Verander meesterwagwoord';

  @override
  String get accessCurrentPassword => 'Huidige wagwoord';

  @override
  String get accessNewPassword => 'Nuwe wagwoord';

  @override
  String get accessRecoveryKeepsWorking => 'Jou herstelsleutel werk steeds.';

  @override
  String get accessChangePassword => 'Verander wagwoord';

  @override
  String get accessMasterPasswordChanged => 'Meesterwagwoord verander.';

  @override
  String get accessMakeNewKey => 'Maak \'n nuwe sleutel';

  @override
  String get accessOldKeyStops => 'Die ou sleutel werk nie meer nie.';

  @override
  String get accessSafePasswordToo =>
      'My kluis het sy eie wagwoord. Tik dit ook, sodat die nuwe sleutel My kluis oopmaak.';

  @override
  String get accessYourNewKey => 'Jou nuwe sleutel';

  @override
  String get accessNoPasswordNoKey =>
      'Geen wagwoord en geen sleutel beteken geen toegang nie.';

  @override
  String get accessNewKeyKept => 'Jou nuwe herstelsleutel is gestel.';

  @override
  String get accessSafeOpensWith => 'My kluis gaan oop met';

  @override
  String get accessSimplestRecommended => 'Eenvoudigste. Aanbeveel.';

  @override
  String get accessOneMoreToRemember => 'Nog een om te onthou';

  @override
  String get accessSafePassword => 'Kluiswagwoord';

  @override
  String get accessSaveSafePassword => 'Stoor kluiswagwoord';

  @override
  String get accessSafeHasOwnPassword => 'My kluis het nou sy eie wagwoord.';

  @override
  String get accessSafeGetsNewKey =>
      'Volgende kry jy \'n nuwe herstelsleutel. Dit maak My kluis oop, en die ou sleutel werk nie meer nie.';

  @override
  String get accessUseMasterPassword => 'Gebruik meesterwagwoord';

  @override
  String get accessSafeUsesMaster =>
      'My kluis gaan weer oop met jou meesterwagwoord.';

  @override
  String get accessSafeNotMadeYet =>
      'My kluis is nog nie gemaak nie. Maak dit een keer oop vanaf sy oortjie.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Jou meesterwagwoord, om te bevestig';

  @override
  String get accessHowOnceTitle => 'Elke ding gaan een keer oop';

  @override
  String get accessHowOnceBody =>
      'Om dit oop te maak, gebruik sy sleutel op. \'n Kopie bly in jou geskiedenis.';

  @override
  String get accessHowHistoryTitle => 'Geskiedenis bly op hierdie foon';

  @override
  String get accessHowHistoryBody =>
      'Gesluit met jou meesterwagwoord. \'n Nuwe foon kan dit nie lees nie. Stoor \'n persoon se geskiedenis as \'n lêer om \'n kopie te hou.';

  @override
  String get accessHowOrderTitle => 'Maak dinge in volgorde oop';

  @override
  String get accessHowOrderBody =>
      '\'n Baie ou boodskap kan dalk te oud wees om oop te maak. Vra hulle dan om dit weer te sluit.';

  @override
  String get accessHowCheckTitle => 'Gaan \'n persoon na';

  @override
  String get accessHowCheckBody =>
      'Dieselfde prente op albei fone: niemand het tussenin gekom nie. \"Nagegaan\" is jou eie aantekening.';

  @override
  String get accessHowLinksTitle => 'Skakels';

  @override
  String get accessHowLinksBody =>
      'Wat ná die # kom, bereik nooit ons webwerf nie.';

  @override
  String get accessHowFilesTitle => 'Lêers wat jy stoor';

  @override
  String get accessHowFilesBody =>
      'Die app hou net gesluite lêers. \'n Gestoorde kopie is joune om te beskerm.';

  @override
  String get accessHowHoodTitle => 'Onder die enjinkap';

  @override
  String get accessHowHoodBody =>
      'Boodskappe gebruik die Olm double ratchet (vodozemac, onafhanklik geoudit): \'n nuwe sleutel vir elke boodskap. Lêers word in stukke met XChaCha20-Poly1305 verseël. Wagwoorde gaan deur Argon2id. Sleutels woon in die app se inheemse kern en word nooit iewers heen gestuur nie.';

  @override
  String get accessMoreAboutEncryption => 'Meer oor enkripsie';

  @override
  String personMoreFor(String name) {
    return 'Meer vir $name';
  }

  @override
  String get personNotCheckedLead => 'Nog nie nagegaan nie.';

  @override
  String get personNotCheckedAction => 'Gaan prente na.';

  @override
  String get historyFilterAll => 'Alles';

  @override
  String get historyFilterLocked => 'Gesluit';

  @override
  String get historyFilterOpened => 'Oopgemaak';

  @override
  String get historyToday => 'Vandag';

  @override
  String get historyYesterday => 'Gister';

  @override
  String get historyEmpty => 'Nog niks hier nie.';

  @override
  String get historyEmptyLocked => 'Nog niks gesluit nie.';

  @override
  String get historyEmptyOpened => 'Nog niks oopgemaak nie.';

  @override
  String get historyStaysLocked => 'Geskiedenis bly gesluit op hierdie foon.';

  @override
  String get historyLoadError => 'Kon nie die geskiedenis laai nie.';

  @override
  String waitingCardTitle(String name) {
    return 'Wag vir $name se aanvaarding';
  }

  @override
  String get waitingShareInviteAgain => 'Deel uitnodiging weer';

  @override
  String get waitingGotReply => 'Ek het die aanvaarding gekry';

  @override
  String get personMenuCheckNumbers => 'Gaan prente na';

  @override
  String get personMenuNotCheckedYet => 'Nog nie nagegaan nie';

  @override
  String get personMenuSendReplyAgain => 'Stuur my aanvaarding weer';

  @override
  String get personMenuSaveHistory => 'Stoor geskiedenis as \'n lêer';

  @override
  String get personMenuSaveHistoryHint => 'Gesluit met \'n wagwoord';

  @override
  String personMenuRemove(String name) {
    return 'Verwyder $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Verwyder $name?';
  }

  @override
  String get removePersonBody =>
      'Hul geskiedenis en lêers verlaat hierdie foon. Dit kan nie ontdoen word nie.';

  @override
  String get removePersonConfirm => 'Verwyder';

  @override
  String removePersonDone(String name) {
    return '$name is verwyder.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Kon nie $name verwyder nie. Probeer weer.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Stoor $name se geskiedenis';
  }

  @override
  String get exportHistoryLine => 'Een lêer, gesluit met hierdie wagwoord.';

  @override
  String get exportHistoryPassword => 'Wagwoord vir die lêer';

  @override
  String get exportHistorySave => 'Stoor lêer';

  @override
  String get exportHistorySaved => 'Geskiedenis as \'n lêer gestoor.';

  @override
  String itemForName(String name) {
    return 'Vir $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Jy het dit gesluit · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Oopgemaak $day · $time';
  }

  @override
  String get itemShareAgain => 'Deel weer';

  @override
  String get itemCopyLocked => 'Kopieer gesluit';

  @override
  String get itemOnlyLockedKept => 'Net die gesluite kopie word gehou.';

  @override
  String get itemSave => 'Stoor';

  @override
  String get itemUnreadable =>
      'Hierdie boodskap kan nie op hierdie foon gelees word nie.';

  @override
  String get itemDone => 'Klaar';

  @override
  String get inviteStepName => 'Naam';

  @override
  String get inviteStepSend => 'Stuur';

  @override
  String get inviteWhoFor => 'Vir wie is dit?';

  @override
  String get inviteTheirName => 'Hul naam';

  @override
  String get inviteNameHint => 'bv. Tamar';

  @override
  String get inviteOnlyYouSee => 'Net jy sien dit.';

  @override
  String get inviteMake => 'Maak die uitnodiging';

  @override
  String get inviteNameTaken => 'Jy het reeds iemand met hierdie naam.';

  @override
  String get inviteMakeFailed =>
      'Kon nie die uitnodiging maak nie. Probeer weer.';

  @override
  String inviteSendTo(String name) {
    return 'Stuur dit na $name';
  }

  @override
  String get inviteDoneForNow => 'Klaar vir nou';

  @override
  String inviteGotNameReply(String name) {
    return 'Ek het $name se aanvaarding gekry';
  }

  @override
  String get inviteSharedLine => 'Na jou deelkieslys gestuur.';

  @override
  String get inviteConnecting => 'Koppel tans…';

  @override
  String get inviteLoadFailed =>
      'Kon nie die uitnodiging lees nie. Maak dit toe en weer oop.';

  @override
  String get replyOpenTitle => 'Maak die aanvaarding oop';

  @override
  String get pasteItHint => 'Gekopieerde teks of skakel';

  @override
  String get chooseFile => 'Kies \'n lêer';

  @override
  String get chooseFileHint => 'Die lêer wat hulle gestuur het';

  @override
  String get replyNothingToPaste =>
      'Niks om te plak nie. Kopieer eers die aanvaarding.';

  @override
  String get inviteNothingToPaste =>
      'Niks om te plak nie. Kopieer eers die uitnodiging.';

  @override
  String get notAReply =>
      'Dit is nie \'n aanvaarding nie. Kyk wat jy geplak het.';

  @override
  String get couldNotReadFile => 'Kon nie daardie lêer lees nie.';

  @override
  String get replyNotConnected =>
      'Daardie aanvaarding het julle nie gekoppel nie. Vra weer daarvoor.';

  @override
  String get gotStepOpen => 'Maak dit oop';

  @override
  String get gotStepReply => 'Aanvaarding';

  @override
  String get gotOpenTitle => 'Maak die uitnodiging oop';

  @override
  String get gotInviteGood => 'Die uitnodiging is in orde.';

  @override
  String get gotInviteOlderApp =>
      'Hierdie uitnodiging is van \'n ouer Fuzzzy Ink. Jy kan hierdie persoon net met die volle nommer nagaan.';

  @override
  String get gotWhoSent => 'Wie het dit gestuur?';

  @override
  String get gotAccept => 'Aanvaar';

  @override
  String get gotOwnInviteTitle => 'Dis jou eie uitnodiging';

  @override
  String get gotOwnInviteLine => 'Stuur dit na die ander persoon.';

  @override
  String get gotAlreadyTitle => 'Julle is reeds gekoppel';

  @override
  String get gotAlreadyLine =>
      'Hierdie uitnodiging is reeds op hierdie foon oop.';

  @override
  String get gotDamagedTitle => 'Kan dit nie oopmaak nie';

  @override
  String get gotDamagedLine =>
      'Dit is dalk afgesny of vir iemand anders. Vra hulle om dit weer te stuur.';

  @override
  String get gotAcceptFailed =>
      'Kon nie die uitnodiging aanvaar nie. Probeer weer.';

  @override
  String replySendTo(String name) {
    return 'Stuur jou aanvaarding na $name';
  }

  @override
  String get replySameWay =>
      'Op dieselfde manier as wat die uitnodiging gekom het.';

  @override
  String get replyCheckTip => 'Gaan dan saam prente na.';

  @override
  String get stepInviteOpened => 'Uitnodiging oopgemaak';

  @override
  String get stepYouReply => 'Jy aanvaar';

  @override
  String connectedWith(String name) {
    return 'Gekoppel met $name';
  }

  @override
  String isItReally(String name) {
    return 'Is dit regtig $name?';
  }

  @override
  String get checkTogether => 'Gaan saam prente na.';

  @override
  String get checkNow => 'Gaan nou na';

  @override
  String get checkLater => 'Later';

  @override
  String get twiceTitle => 'Iemand anders het dalk aanvaar';

  @override
  String twiceLine(String name) {
    return 'Jou uitnodiging aan $name is twee keer aanvaar.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Moet nog niks vir $name sluit nie.';
  }

  @override
  String get twiceNoteRest => 'Gaan eers prente na.';

  @override
  String twiceRemove(String name) {
    return 'Verwyder $name, nooi weer';
  }

  @override
  String get safetyCompare => 'Vergelyk tydens \'n oproep, of langs mekaar.';

  @override
  String get safetySame => 'Dieselfde nommers';

  @override
  String get safetyDifferent => 'Verskillende nommers';

  @override
  String get safetyMarkNotChecked => 'Merk as nie nagegaan nie';

  @override
  String safetyCheckedBefore(String name) {
    return 'Jy het $name al voorheen nagegaan.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return '$name is nou Nie nagegaan nie.';
  }

  @override
  String get safetyLoadFailed =>
      'Kon nie die nommers lees nie. Maak hulle toe en weer oop.';

  @override
  String get safetySaveFailed => 'Kon dit nie stoor nie. Probeer weer.';

  @override
  String get infoCheckPicturesTitle => 'Hoekom prente nagaan?';

  @override
  String get infoCheckPicturesLine2 =>
      'Dieselfde prente op albei fone: niemand het tussenin gekom nie.';

  @override
  String get picturesCompare =>
      'Sê die vier prente vir mekaar tydens \'n oproep.';

  @override
  String get picturesSame => 'Dieselfde prente';

  @override
  String get picturesDifferent => 'Verskillende prente';

  @override
  String picturesWaiting(String name) {
    return 'Prente verskyn ná $name se eerste boodskap.';
  }

  @override
  String get picturesBothPhones =>
      'Net dieselfde as albei fone vier prente wys.';

  @override
  String picturesWaitingSent(String name) {
    return 'Het $name al \'n boodskap gestuur?';
  }

  @override
  String get picturesHeldBackLead => 'Dan behoort die prente hier te wees.';

  @override
  String get picturesHeldBackRest =>
      'Iemand is dalk tussenin. Vergelyk die volle nommer.';

  @override
  String get picturesFullNumberLink =>
      'Baie privaat? Vergelyk die volle nommer.';

  @override
  String get picturesFullNumber => 'Vergelyk die volle nommer';

  @override
  String get picturesGridLabel => 'Veiligheidsprente';

  @override
  String pictureLabel(int number, String name) {
    return 'Prent $number: $name';
  }

  @override
  String get picturesNone =>
      'Geen prente vir hierdie verbinding nie. Vergelyk eerder die nommers.';

  @override
  String get picturesMismatchTitle => 'Iemand is dalk tussenin';

  @override
  String picturesMismatchLine(String name) {
    return '$name se boodskappe pas nie by die uitnodiging wat jy aanvaar het nie.';
  }

  @override
  String get picturesCompareAgain => 'Vergelyk weer';

  @override
  String get picturesLoadFailed =>
      'Kon nie die prente laai nie. Maak hulle toe en weer oop.';

  @override
  String mismatchLead(String name) {
    return 'Moet niks vir $name stuur nie.';
  }

  @override
  String get mismatchRest =>
      'Iemand is dalk tussenin. Verwyder hulle en voeg hulle weer by, verkieslik persoonlik.';

  @override
  String checkedTitle(String name) {
    return 'Dit is regtig $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Kon nie daardie lêer lees nie. Maak dit weer oop van waar dit is.';

  @override
  String get protectionFromStart =>
      'Kwantumbeskerm van die eerste boodskap af.';

  @override
  String get protectionOnLead => 'Kwantumbeskerm.';

  @override
  String get protectionOnRest => 'Vroeëre boodskappe bly soos hulle was.';

  @override
  String get protectionSendingLead => 'Jou boodskappe is kwantumbeskerm.';

  @override
  String protectionSendingRest(String name) {
    return '$name s\'n sal ook wees sodra hulle een van joune oopmaak.';
  }

  @override
  String get protectionUpgradingLead => 'Kwantumbeskerming word aangeskakel.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Dit is aan sodra jy \'n boodskap stuur en $name antwoord.';
  }

  @override
  String get protectionNotYetLead => 'Nog nie kwantumbeskerm nie.';

  @override
  String protectionNotYetRest(String name) {
    return 'Alles werk steeds. Dit skakel vanself aan sodra $name die nuutste Fuzzzy Ink het en julle elkeen \'n boodskap stuur.';
  }

  @override
  String get quantumCheckOfferLead => 'Kwantumbeskerming is aan.';

  @override
  String get quantumCheckOfferAction =>
      'Vergelyk die nuwe nommer om dit te bevestig.';

  @override
  String get quantumCheckOfferDismiss => 'Nie nou nie';

  @override
  String get safetyNumberV1 =>
      'Weergawe 1. As die ander foon weergawe 3 wys, stuur elkeen \'n boodskap en vergelyk dan weer. As dit geen weergawe wys nie, werk eers albei apps by.';

  @override
  String get safetyNumberV3FromStart =>
      'Weergawe 3. Die ander foon moet ook weergawe 3 wys. As dit weergawe 1 wys, moenie dit as nagegaan merk nie: iemand is dalk tussenin. Verwyder hulle en voeg hulle weer by.';

  @override
  String get safetyNumberV3Upgraded =>
      'Weergawe 3. As die ander foon nog weergawe 1 wys, stuur elkeen \'n boodskap en vergelyk dan weer. Merk dit eers as nagegaan wanneer albei weergawe 3 en dieselfde nommers wys.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Jy het $name nagegaan voordat kwantumbeskerming aan was. Vergelyk hierdie nommers nog een keer om dit te bevestig.';
  }

  @override
  String picturesVersion(int version) {
    return 'Weergawe $version. Albei fone moet dieselfde weergawe wys.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Jy het $name nagegaan voordat kwantumbeskerming aan was. Vergelyk die volle nommer om dit te bevestig.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Nie kwantumbeskerm nie';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Boodskappe met $name is nou kwantumbeskerm, so hierdie een is nie oopgemaak nie. Vra $name om dit weer te sluit.';
  }

  @override
  String get fileUnprotected =>
      'Hierdie lêer is nie kwantumbeskerm nie, so dit is nie oopgemaak nie. Vra hulle om dit weer te sluit.';

  @override
  String get gotInviteNotProtected =>
      'Hierdie uitnodiging is van \'n ouer Fuzzzy Ink. Julle begin sonder kwantumbeskerming; dit skakel vanself aan sodra hulle bywerk.';

  @override
  String get itemNotQuantumProtected => 'Nie kwantumbeskerm nie';

  @override
  String get accessKeysMissing =>
      'Fuzzzy Ink se sleutels ontbreek in hierdie toestel se veilige sleutelberging, maar jou kletse of jou kluis is nog hier. Niks is uitgevee nie. Probeer weer, of herbegin die toestel. As die sleutels steeds ontbreek, kan niks hier oopgemaak word nie, en jy kan kies om alles uit te vee en oor te begin.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Gebruik minstens $count karakters. \'n Paar lukrake woorde werk goed.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Sterker met $count of meer karakters. \'n Paar lukrake woorde werk goed. Jy kan dit steeds gebruik.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return '$name se foon wys die nuwe nommer eers nadat dit een van jou nuwe boodskappe oopgemaak het. Vergelyk dan; tot dan sal die nommers verskil.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Kon nie lees hoe hierdie klets beskerm word nie, so dit kan nie nou as nagegaan gemerk word nie. Gaan terug en maak hierdie skerm weer oop.';

  @override
  String get replyDowngraded =>
      'Hierdie antwoord is nie die beskermde soort waarvoor jou uitnodiging gevra het nie. Iemand kan dalk tussenin wees. Moenie dit gebruik nie; maak \'n nuwe uitnodiging, verkieslik persoonlik.';

  @override
  String get openErrorDowngradedTitle =>
      'Nie die beskermde antwoord waarvoor jou uitnodiging gevra het nie';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Iemand kan dalk tussenin wees. Moenie dit gebruik nie. As jy oor $name onseker is, vergelyk julle nommers, verkieslik persoonlik.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Dit is dalk te oud, reeds op hierdie foon oopgemaak, of vir iemand anders bedoel.';

  @override
  String get historyNotSavedYet =>
      'Kon dit nie nou by die geskiedenis voeg nie. Dit word veilig bewaar en word bygevoeg wanneer jy weer ontsluit.';

  @override
  String get openErrorKeptTitle => 'Nog nie oopgemaak nie';

  @override
  String get fileKeptInHistory =>
      'Dit word veilig bewaar. Maak dit oop uit die persoon se geskiedenis.';

  @override
  String get eraseFailed =>
      'Kon nie alles uitvee nie. Om oor te begin, maak Fuzzzy Ink se berging in die toestel se instellings skoon, of skrap die app en installeer dit weer.';

  @override
  String get lockTextTooLong =>
      'Hierdie teks is te lank om as \'n boodskap te sluit. Maak dit korter, of stoor dit as \'n lêer en sluit die lêer.';

  @override
  String get openErrorTooLongLine =>
      'Hierdie teks is langer as wat \'n geslote boodskap kan wees. As jy meer as die boodskap gekopieer het, kopieer net die boodskap. As dit werklik een lang boodskap is, vra die sender om die teks as \'n lêer te stoor en daardie lêer te sluit.';

  @override
  String get historyTooLargeToKeep =>
      'Hierdie boodskap was te groot om in die geskiedenis te hou.';

  @override
  String dropForName(String name) {
    return 'Om vir $name te sluit, of om oop te maak.';
  }

  @override
  String get dropUnreadable =>
      'Kon nie lees wat jy gelos het nie. Stoor dit eers op hierdie rekenaar en los dit dan hier.';

  @override
  String get filesTitle => 'Jou lêers';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lêers om te sluit',
      one: '1 lêer om te sluit',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lêers om oop te maak',
      one: '1 lêer om oop te maak',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Kan nie dié gebruik nie';

  @override
  String get filesNotOpened => 'Nie oopgemaak nie';

  @override
  String get filesNotLocked => 'Nie gesluit nie';

  @override
  String get filesAdd => 'Voeg lêers by';

  @override
  String filesRemove(String file) {
    return 'Verwyder $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lêers was reeds in die lys.',
      one: '1 lêer was reeds in die lys.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Sluit eers die ander lêers of maak hulle oop, of verwyder hulle.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Jy kan vir $name sluit sodra julle gekoppel is.';
  }

  @override
  String fileFromOther(String name) {
    return 'Van $name, so dit gaan na $name se geskiedenis.';
  }

  @override
  String fileMessageFrom(String name) {
    return '\'n Boodskap van $name';
  }

  @override
  String get fileInvite => '\'n Uitnodiging';

  @override
  String fileReplyFor(String name) {
    return '\'n Aanvaarding vir jou uitnodiging aan $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Daar is twee verskillende aanvaardings vir jou uitnodiging aan $name, so iemand anders het dit dalk aanvaar. Vra $name watter een hulle s\'n is en verwyder die ander een.';
  }

  @override
  String get fileIsFolder =>
      'Dit is \'n vouer. Voeg die lêers by wat daarin is.';

  @override
  String get fileMissing =>
      'Dit is nie meer daar nie. Dit is dalk geskuif of uitgevee.';

  @override
  String get fileOnlyNamedLocked =>
      'Eindig op .fuzz, maar Fuzzzy Ink het dit nie gesluit nie.';

  @override
  String get fileStopped => 'Gestop voordat dit oopgemaak is.';

  @override
  String get fileNotLocked =>
      'Kon nie hierdie een sluit nie. Probeer dit weer.';

  @override
  String get fileRead => 'Lees';

  @override
  String fileOpenNamed(String file) {
    return 'Maak $file oop';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Stoor $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Lêer $position van $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hierdie $count lêers is vir Maak oop, nie vir Sluit nie',
      one: 'Hierdie lêer is vir Maak oop, nie vir Sluit nie',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Sluit in elk geval';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lêers gesluit vir $name',
      one: '1 lêer gesluit vir $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lêers gesluit met \'n wagwoord',
      one: '1 lêer gesluit met \'n wagwoord',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Niks is gesluit nie';

  @override
  String lockedOpenTogether(String name) {
    return 'Vra $name om hulle almal saam oop te maak, of die oudste eerste. Wie die nuutste eerste oopmaak, kan nie meer die oudste oopmaak nie.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deel $count gesluite lêers',
      one: 'Deel 1 gesluite lêer',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Stuur as lêers';

  @override
  String get shareSendFilesHint => 'Almal saam';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lêers het \'n wagwoord nodig',
      one: '1 lêer het sy wagwoord nodig',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dit het sommige oopgemaak. $count lêers het \'n ander wagwoord nodig.',
      one: 'Dit het die ander oopgemaak. 1 lêer het \'n ander wagwoord nodig.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Nog nie oopgemaak nie. \'n Ouer een van $name moet eers oopgaan.';
  }

  @override
  String get openOlderTitle => 'Iets ouers ontbreek';

  @override
  String openOlderMissing(String name) {
    return 'Ouer dinge van $name is nie hier nie. As hulle vir jou meer gestuur het, maak dit eers oop: hierna gaan dit dalk nie meer oop nie.';
  }

  @override
  String get openAnyway => 'Maak in elk geval oop';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sommige lêers het dieselfde naam gehad, so $count van hulle het nie aangekom nie. Kies dié weer, een op \'n slag.',
      one:
          'Twee lêers het dieselfde naam gehad, so net een het aangekom. Kies die ander een weer.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die toepassing het gesluit voordat $count lêers klaar was. Kies hulle weer.',
      one:
          'Die toepassing het gesluit voordat 1 lêer klaar was. Kies dit weer.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Stuur hulle nou.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Net $name kan hulle oopmaak, elkeen een keer.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Net $name kan hulle oopmaak.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Besig om vir $name te sluit';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Besig om lêers van $name oop te maak';
  }

  @override
  String get queueLockingWithPassword => 'Besig om met \'n wagwoord te sluit';

  @override
  String get queueOpeningWithPassword =>
      'Besig om met \'n wagwoord oop te maak';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oor',
      one: '1 oor',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Wag';

  @override
  String get queueGoesOn =>
      'Jy kan hierdie bladsy verlaat. Die lêers gaan voort.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lêers gesluit',
      one: '1 lêer gesluit',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lêers oopgemaak',
      one: '1 lêer oopgemaak',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nie klaar nie',
      one: '1 nie klaar nie',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Maak hierdie resultate skoon';

  @override
  String get queueStoppedBeforeLock => 'Gestop voordat dit gesluit is.';

  @override
  String get queueTakeOffTitle => 'Haal dit van die lys af?';

  @override
  String queueTakeOffLine(String name) {
    return 'Daar wag nog van $name om oopgemaak te word. Daarna sal hierdie een, of \'n ouer een wat nie hier is nie, dalk nie meer oopgaan nie.';
  }

  @override
  String get queueKeepOnList => 'Hou dit';

  @override
  String get queueTakeOff => 'Haal dit af';
}
