// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class FuzzzyInkLocalizationsHr extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Natrag';

  @override
  String get failedToCreateChat => 'Osobu nije moguće dodati. Pokušaj ponovno.';

  @override
  String get failedToReadAcceptance => 'Potvrdu nije moguće pročitati.';

  @override
  String get deleteChat => 'Ukloni osobu';

  @override
  String get cancel => 'Odustani';

  @override
  String get delete => 'Izbriši';

  @override
  String get copiedToTheClipboard => 'Kopirano u međuspremnik.';

  @override
  String get copy => 'Kopiraj';

  @override
  String get share => 'Podijeli';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Ukloniti osobu $personName?';
  }

  @override
  String get failedToGetAcceptance => 'Potvrdu nije moguće dohvatiti.';

  @override
  String get errorPickingFiles => 'Pogreška pri odabiru datoteka.';

  @override
  String get loading => 'Učitavanje';

  @override
  String get failedToProcessFiles => 'Obrada datoteka nije uspjela';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Već imaš nekoga s tim imenom.';

  @override
  String get open => 'Otvori';

  @override
  String get dropFilesHere => 'Ovdje ispusti datoteke';

  @override
  String get basicEncryption => 'Osnovno šifriranje';

  @override
  String get customKey => 'Vlastiti ključ';

  @override
  String get enterYourSecretKey => 'Unesi svoj tajni ključ';

  @override
  String get textToEncryptDecrypt => 'Tekst za šifriranje ili dešifriranje';

  @override
  String get encryptText => 'Šifriraj tekst';

  @override
  String get decryptText => 'Dešifriraj tekst';

  @override
  String get result => 'Rezultat';

  @override
  String get processSelectedFiles => 'Obradi odabrane datoteke';

  @override
  String get pleaseEnterAKey => 'Unesi ključ';

  @override
  String get pleaseSelectFilesToProcess => 'Odaberi datoteke za obradu';

  @override
  String get anUnknownErrorOccurred => 'Došlo je do nepoznate pogreške';

  @override
  String get textAndKeyCannotBeEmpty => 'Tekst i ključ ne smiju biti prazni';

  @override
  String get encryptionFailed => 'Šifriranje nije uspjelo';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Šifrirani tekst i ključ ne smiju biti prazni';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Dešifriranje nije uspjelo. Provjeri ključ ili šifrirani tekst.';

  @override
  String get next => 'Dalje';

  @override
  String get settings => 'Postavke';

  @override
  String get invalidLink => 'Ova poveznica nije valjana ili je oštećena.';

  @override
  String get alreadyConnected => 'Već ste povezani!';

  @override
  String get cantAcceptOwnInvitation =>
      'Ne možeš prihvatiti vlastitu pozivnicu.';

  @override
  String get chatNotFoundForAcceptance =>
      'Ova potvrda ne odgovara nijednoj pozivnici koju si poslao.';

  @override
  String get failedToProcessAcceptance =>
      'Ovu poveznicu s potvrdom nije moguće pročitati.';

  @override
  String get vaultUntitled => 'Bez naslova';

  @override
  String get vaultSave => 'Spremi';

  @override
  String get vaultPasswords => 'Lozinke';

  @override
  String get vaultNotes => 'Bilješke';

  @override
  String get vaultFiles => 'Datoteke';

  @override
  String get vaultFileLabel => 'Datoteka';

  @override
  String get vaultAll => 'Sve';

  @override
  String get vaultPasswordLabel => 'Lozinka';

  @override
  String get vaultNoteLabel => 'Bilješka';

  @override
  String get vaultIncorrectPassword => 'Pogrešna lozinka';

  @override
  String get vaultForgotPassword =>
      'Zaboravljena lozinka? Tvoji su podaci šifrirani i ne mogu se vratiti.';

  @override
  String get unknownError => 'Nepoznata pogreška';

  @override
  String get keyStrengthWeak => 'Slaba (prekratka)';

  @override
  String get keyStrengthModerate => 'Osrednja (dodaj brojeve ili slova)';

  @override
  String get keyStrengthStrong => 'Jaka';

  @override
  String get keyStrengthGood => 'Dobra';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Obrada: $fileName -> $progress %';
  }

  @override
  String get processingFailed => 'Obrada nije uspjela';

  @override
  String get chatUnlockTitle => 'Otključaj Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Pogrešna lozinka';

  @override
  String get chatAuthUnlock => 'Otključaj';

  @override
  String get chatAuthResecuringKeys => 'Ponovno osiguravanje ključeva…';

  @override
  String get benchmarkFileEncryption =>
      'Test brzine zaključavanja datoteka (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Zaključava i otvara probnu datoteku od 64 MiB i prikazuje MB/s';

  @override
  String get benchmarkResult => 'Rezultat testa brzine';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Šifriranje: $encrypt MB/s · Dešifriranje: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (nije uračunato u MB/s)\n$device · $buildMode build';
  }

  @override
  String get close => 'Zatvori';

  @override
  String get chatAuthPasswordTooWeak =>
      'Lozinka je preslaba. Upotrijebi dulju, sa slovima, brojevima i simbolima.';

  @override
  String get accessPasswordFirst => 'Prvo upiši lozinku.';

  @override
  String get biometricNotStrongEnough =>
      'Otisak prsta ili otključavanje licem na ovom uređaju nije dovoljno sigurno da zaštiti tvoju lozinku. Nastavi otključavati lozinkom.';

  @override
  String get biometricNotTurnedOn => 'Brzo otključavanje nije uključeno.';

  @override
  String get vaultBiometricInvalidated =>
      'Tvoj otisak prsta ili lice se promijenilo pa je brzo otključavanje isključeno. Ponovno ga uključi u Postavkama.';

  @override
  String get invitationAlreadyUsed => 'Ova je pozivnica već iskorištena.';

  @override
  String get invalidInvitation => 'Ova pozivnica nije valjana ili je oštećena.';

  @override
  String get invalidAcceptance => 'Ova potvrda nije valjana ili je oštećena.';

  @override
  String get wrongChatBlob => 'Ovo pripada drugoj osobi.';

  @override
  String get corruptBlob => 'Ovo nije valjana zaključana poruka.';

  @override
  String get safetyNumberTitle => 'Sigurnosni broj';

  @override
  String safetyNumberVersion(int version) {
    return 'Verzija $version. Ako druga osoba vidi drugu verziju ili nijednu, ažurirajte obje aplikacije prije usporedbe.';
  }

  @override
  String get wrongPasswordFile =>
      'Pogrešna lozinka — ova se datoteka njome ne otvara.';

  @override
  String get fileStillArriving =>
      'Ova se datoteka još zapisuje — pričekaj da stigne cijela pa pokušaj ponovno.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Ovu datoteku nije moguće otvoriti; zamoli pošiljatelja da je pošalje ponovno.';

  @override
  String get basicsWrongPassword =>
      'Pogrešan ključ — ovaj se tekst njime ne otvara.';

  @override
  String get forwardSecrecyTitle => 'Otvara se jednom, na ovom uređaju';

  @override
  String get forwardSecrecyNotice =>
      'Svaka zaključana poruka može se otvoriti jednom, i to samo na ovom uređaju. Tvoja povijest ostaje u aplikaciji — izvezi arhivu da napraviš sigurnosnu kopiju. Novi uređaj ne može pročitati stare poruke.';

  @override
  String get aboutEncryptionTitle => 'O šifriranju';

  @override
  String get aboutEncryptionHistoryTitle => 'Tvoja povijest na ovom uređaju';

  @override
  String get aboutEncryptionBodyHistory =>
      'Svaki tekst koji zaključaš ili otvoriš čuva se u aplikaciji, zapečaćen za svaku osobu ključem koji ima samo ovaj uređaj. Tvoja glavna lozinka štiti svaki ključ: bez nje ili bez ključa za oporavak ništa što se ovdje čuva ne može se otvoriti. Moj sef otvara se glavnom lozinkom ili vlastitom lozinkom; kad mu daš vlastitu lozinku, dobiva i novi ključ i novi ključ za oporavak. Datoteke se čuvaju na isti način: aplikacija čuva samo zapečaćenu datoteku i otključava je samo na trenutak dok je otvaraš, spremaš ili dijeliš. Datoteka koju spremiš ili podijeliš tvoja je — iz aplikacije izlazi kao obična datoteka, pa je štiti kao svaku drugu datoteku. Aplikacija se sama zaključava nakon vremena neaktivnosti koje odabereš i kad je neko vrijeme u pozadini. Ako uključiš otključavanje otiskom prsta ili licem, tvoja se lozinka sprema na ovom uređaju kako bi je tvoj otisak prsta ili lice mogli otpustiti.';

  @override
  String get aboutEncryptionWindowTitle => 'Otvaraj redom';

  @override
  String get aboutEncryptionBodyWindow =>
      'Aplikacija čuva ključeve za preskočene poruke, ali ne neograničeno. Poruka koja je više od 63 poruke iza najnovije koju si već otvorio od te osobe više se ne može otvoriti — aplikacija javlja da je prestara — a istodobno se čuva najviše 40 preskočenih poruka. Ni vlastite poslane poruke ne možeš otvoriti; zato aplikacija čuva ono što si poslao.';

  @override
  String get aboutEncryptionLinksTitle => 'Poveznice s porukama';

  @override
  String get aboutEncryptionBodyLinks =>
      'Poveznica nosi samo zaključanu poruku, iza znaka # — dijela koji preglednik nikad ne šalje nijednom poslužitelju. Poveznica sama ništa ne otvara: aplikacija pokazuje od koga je i otvara je tek kad dodirneš Otvori. Poveznica s potvrdom povezuje vas tek kad dodirneš Poveži.';

  @override
  String get aboutEncryptionErrorsTitle => 'Što znače pogreške';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Već otvoreno”: ova je poruka već otvorena na ovom uređaju ili je njezin jednokratni ključ nestao — preskočeno je više od 40 poruka prije nje ili je razgovor od tada odmaknuo nekoliko krugova — pa se ovdje nikad ne može pročitati. “Nije valjana zaključana poruka”: oštećena je, nepotpuna ili pripada drugoj osobi — aplikacija to ne može razlikovati. “Prestaro”: više je od 63 poruke iza najnovije koju si već otvorio od te osobe. “Pogrešan ključ” / “Pogrešna lozinka” (Osnove): ključ ili lozinka ne odgovaraju ili je tekst ili datoteka oštećena — ni to aplikacija ne može razlikovati. Kod datoteka, primanje koje ne uspije ili se prekine nakon što je počelo već je potrošilo jednokratni ključ datoteke: zamoli pošiljatelja da ponovno pošalje datoteku.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Svaka osoba s kojom se povežeš ima četiri sigurnosne slike i sigurnosni broj od 60 znamenki, a oboje je izračunato iz identitetskih ključeva dvaju uređaja. Izgovorite slike jedno drugome u pozivu ili usporedite broj glasom ili uživo: ako se podudaraju, nitko nije bio u sredini kad ste se povezali. Osoba koja je prihvatila pozivnicu vidi slike nakon prve poruke od osobe koja ju je poslala. “Provjereno” je tvoja vlastita bilješka da si to napravio — aplikacija to ne može provjeriti umjesto tebe.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Ispod haube';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Poruke koriste Olm double ratchet (vodozemac, neovisno revidiran) — svježi ključ za svaku poruku, zbog čega je zaključana poruka jednokratna. Datoteke se pečate algoritmom XChaCha20-Poly1305 u dijelovima; oštećena datoteka se odbija i ništa ne ostaje na disku. Lozinke prolaze kroz Argon2id. Tvoji tajni ključevi žive u izvornoj jezgri aplikacije i nikad se nikamo ne šalju. Web-verzija ne postoji: jezgra je izvorni kod.';

  @override
  String get alreadyReceived =>
      'Ova je datoteka već primljena na ovom uređaju — ne može se otvoriti drugi put.';

  @override
  String get fileTooOld =>
      'Ova je datoteka prestara za otvaranje — prije nje otvoreno je mnogo novijih poruka.';

  @override
  String get fileCorrupt =>
      'Ovo nije valjana zaključana datoteka — oštećena je, nepotpuna ili je od druge osobe.';

  @override
  String get fileCancelled =>
      'Primanje je prekinuto — ova se datoteka sada ne može otvoriti na ovom uređaju; zamoli pošiljatelja da je pošalje ponovno.';

  @override
  String get exportChatArchiveFailed =>
      'Povijest nije moguće spremiti kao datoteku.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Još nema povijesti za spremanje.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Najprije otključaj Fuzzzy Ink — povijest se ne može pročitati dok je zaključana.';

  @override
  String get couldNotOpenFile => 'Datoteku nije moguće otvoriti.';

  @override
  String get privacyPolicy => 'Pravila o privatnosti';

  @override
  String get termsOfUse => 'Uvjeti korištenja';

  @override
  String get support => 'Podrška';

  @override
  String get dataDeletion => 'Brisanje tvojih podataka';

  @override
  String get couldNotOpenLink => 'Poveznicu nije moguće otvoriti.';

  @override
  String get biometricUnlockChats =>
      'Potvrdi da si to ti kako bi otključao Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Potvrdi da si to ti kako bi otvorio Moj sef';

  @override
  String get biometricUnlockVaultTitle => 'Otvori Moj sef';

  @override
  String get biometricSavePassword =>
      'Potvrdi da si to ti kako bi uključio brzo otključavanje';

  @override
  String get vaultMoveUnfinishedTitle => 'Moj sef nije premješten';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Moj sef nije bilo moguće premjestiti na njegovo zaštićeno mjesto u aplikaciji. Ništa nije izbrisano. Zatvori i ponovno otvori aplikaciju da pokušaš ponovno.';

  @override
  String get copyRefused => 'Kopirati se može samo zapečaćeni tekst.';

  @override
  String get vaultCopyPassword => 'Kopiraj lozinku';

  @override
  String get saveFile => 'Spremi';

  @override
  String get fileSaved => 'Spremljeno.';

  @override
  String get couldNotSaveFile => 'Datoteku nije moguće spremiti.';

  @override
  String get unfuzzingFile => 'Otvaranje…';

  @override
  String get fileNoPreview =>
      'Ova se datoteka ne može prikazati u aplikaciji. Spremi je da je otvoriš drugom aplikacijom.';

  @override
  String get basicsFuzzedFilesTitle => 'Zaključane datoteke u aplikaciji';

  @override
  String get masterPassword => 'Glavna lozinka';

  @override
  String get masterPasswordPreviousData =>
      'Ova verzija koristi glavnu lozinku. Osobe, povijest i Moj sef iz ranije probne verzije ne mogu se njome otvoriti pa će biti uklonjeni. Datoteke koje si spremio ostaju gdje jesu.';

  @override
  String get accessSetupInterrupted =>
      'Postavljanje prošli put nije dovršeno. Ključ za oporavak koji si tada vidio neće raditi. Dobit ćeš novi.';

  @override
  String get masterPasswordFailed =>
      'Tvoje ključeve nije bilo moguće stvoriti. Pokušaj ponovno.';

  @override
  String get recoveryKeyTitle => 'Ključ za oporavak';

  @override
  String get recoveryKeySaveFailed => 'Ključ za oporavak nije spremljen.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Fuzzzy Ink – ključ za oporavak\n\n$key\n\nAko zaboraviš glavnu lozinku, ovim ključem možeš postaviti novu. Čuvaj ga na sigurnom mjestu, daleko od uređaja. Bez tvoje lozinke ili ovog ključa za oporavak nitko — čak ni mi — ne može vratiti tvoje podatke.\n';
  }

  @override
  String get recoveryKeyField => 'Ključ za oporavak';

  @override
  String get recoveryKeyTypo =>
      'U ovom ključu za oporavak je pogreška pri upisu. Provjeri svaku skupinu od četiri znaka.';

  @override
  String get recoveryKeyWrong =>
      'Ovaj ključ za oporavak ne otvara ovu aplikaciju.';

  @override
  String get chatUnlockErase => 'Izbriši sve i počni ispočetka';

  @override
  String get eraseTitle => 'Izbrisati sve?';

  @override
  String get eraseMessage =>
      'Tvoje osobe, povijest, Moj sef i postavke zauvijek nestaju s ovog uređaja. Nema poništavanja. Datoteke koje si spremio ostaju gdje jesu.';

  @override
  String get eraseConfirm => 'Izbriši sve';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink ne može čitati sigurnu pohranu ključeva na ovom uređaju pa ostaje zaključan. Pokušaj ponovno; ako se to nastavi događati, ponovno pokreni uređaj.';

  @override
  String get tryAgain => 'Pokušaj ponovno';

  @override
  String get appLockNow => 'Zaključaj Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'Postavka nije spremljena.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Otvori Moj sef glavnom lozinkom';

  @override
  String get vaultRecoverySubmit => 'Otvori Moj sef';

  @override
  String get tabHome => 'Početna';

  @override
  String get tabMySafe => 'Moj sef';

  @override
  String get tabSettings => 'Postavke';

  @override
  String get homeLockTitle => 'Zaključaj';

  @override
  String get homeLockSubtitle => 'Za jednu osobu';

  @override
  String get homeOpenTitle => 'Otvori';

  @override
  String get homeOpenSubtitle => 'Što je stiglo';

  @override
  String get homePeople => 'Osobe';

  @override
  String homePeopleCount(int count) {
    return 'Osobe · $count';
  }

  @override
  String get homeAdd => 'Dodaj';

  @override
  String get homeAddPerson => 'Dodaj osobu';

  @override
  String get homeNoOneYet => 'Još nikoga';

  @override
  String get homeLoadError =>
      'Tvoje osobe nije moguće učitati. Zatvori i ponovno otvori aplikaciju.';

  @override
  String get stepYouSendInvite => 'Šalješ pozivnicu';

  @override
  String get stepTheyReply => 'Druga osoba prihvaća';

  @override
  String get stepInviteSent => 'Pozivnica poslana';

  @override
  String stepNameReplies(String name) {
    return '$name prihvaća';
  }

  @override
  String get stepLockForEachOther => 'Zaključavajte jedno za drugo';

  @override
  String stepsProgress(int step, int total) {
    return 'Korak $step od $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Korak $step od $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Gotovo: $step';
  }

  @override
  String stepNext(String step) {
    return 'Sljedeće: $step';
  }

  @override
  String get addSendInvite => 'Pošalji pozivnicu';

  @override
  String get addYouStart => 'Ti počinješ';

  @override
  String get addGotInvite => 'Imam pozivnicu';

  @override
  String get addTheyStarted => 'Druga osoba je počela';

  @override
  String get chipWaitingForReply => 'Čeka se potvrda';

  @override
  String get chipChecked => 'Provjereno';

  @override
  String get chipNotChecked => 'Nije provjereno';

  @override
  String get personRowWaitingLine => 'Zatim možete zaključavati jedno za drugo';

  @override
  String waitNoteReply(String name) {
    return 'Kad $name prihvati, možete zaključavati poruke jedno za drugo.';
  }

  @override
  String get waitNoteAnyWay =>
      'Pošalji pozivnicu bilo kojim putem, čak i javno. Ostaje sigurna.';

  @override
  String get linkWhy => 'Zašto?';

  @override
  String get linkHow => 'Kako?';

  @override
  String get linkMore => 'Više';

  @override
  String get linkOpensExplanation => 'Otvara objašnjenje';

  @override
  String get gotIt => 'Razumijem';

  @override
  String get infoNoResetTitle => 'Zašto nema ponovnog postavljanja?';

  @override
  String get infoNoResetLine1 => 'Tvoja lozinka nikad ne napušta ovaj mobitel.';

  @override
  String get infoNoResetLine2 =>
      'Mi je ne vidimo pa je nitko ne može ponovno postaviti.';

  @override
  String get infoNoResetLine3 => 'Tvoj ključ za oporavak jedina je rezerva.';

  @override
  String get infoRecoveryKeyTitle => 'Tvoj ključ za oporavak';

  @override
  String get infoRecoveryKeyLine1 => 'Tvoja rezerva ako zaboraviš lozinku.';

  @override
  String get infoRecoveryKeyLine2 => 'Otvara Fuzzzy Ink, a i Moj sef.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Ispiši ga ili spremi izvan ovog mobitela. Svatko tko ima njega i tvoj mobitel može otvoriti sve.';

  @override
  String get infoOpensOnceTitle => 'Zašto samo jednom?';

  @override
  String get infoOpensOnceLine1 => 'Svaka zaključana stvar ima vlastiti ključ.';

  @override
  String get infoOpensOnceLine2 =>
      'Otvaranje troši ključ, na bilo kojem mobitelu.';

  @override
  String get infoOpensOnceLine3 =>
      'Kopija ostaje u tvojoj povijesti, zaključana.';

  @override
  String get infoSafeAnywhereTitle => 'Sigurno za slanje bilo kamo';

  @override
  String get infoSafeAnywhereLine1 => 'Pozivnica ne može ništa otvoriti.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Samo vas dvoje povezuje potvrda druge osobe.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Zatim zajedno provjerite slike, da znaš da je to ta osoba.';

  @override
  String get infoCheckNumbersTitle => 'Zašto provjeravati brojeve?';

  @override
  String get infoCheckNumbersLine1 =>
      'Svatko tko je vidio tvoju pozivnicu mogao ju je prihvatiti.';

  @override
  String get infoCheckNumbersLine2 =>
      'Isti brojevi na oba mobitela: nitko nije upao između vas.';

  @override
  String get infoFilesTitle => 'Kamo idu datoteke?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink čuva samo zaključanu kopiju.';

  @override
  String get infoFilesLine2 =>
      'Otvaranjem se prikazuje ovdje. Ništa se ne sprema.';

  @override
  String get infoFilesLine3 =>
      'Spremanjem dobivaš običnu kopiju. Od tada je na tebi da je štitiš.';

  @override
  String get infoNoCopyingTitle => 'Zašto nema kopiranja?';

  @override
  String get infoNoCopyingLine1 =>
      'Ono što otvoriš ostaje unutar aplikacije Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Kopirati se može samo zaključani tekst. Siguran je bilo gdje.';

  @override
  String get infoPasswordLockingTitle => 'Zaključavanje lozinkom';

  @override
  String get infoPasswordLockingLine1 =>
      'Svatko tko ima lozinku može to otvoriti.';

  @override
  String get infoPasswordLockingLine2 =>
      'Lozinku izgovori. Nikad je ne šalji uz zaključanu stvar.';

  @override
  String get infoSafePasswordTitle => 'Vlastita lozinka Mojeg sefa';

  @override
  String get infoSafePasswordLine1 => 'Još jedna lozinka za pamćenje.';

  @override
  String get infoSafePasswordLine2 =>
      'Zaboravljena? Tvoj ključ za oporavak otvara i Moj sef.';

  @override
  String get tagNoCopyNoScreenshots => 'Bez kopiranja · bez snimki zaslona';

  @override
  String get tagNoCopy => 'Bez kopiranja';

  @override
  String get lockWhoTitle => 'Za koga je?';

  @override
  String get lockWithPassword => 'Zaključaj lozinkom';

  @override
  String get lockNoInviteNeeded => 'Pozivnica nije potrebna';

  @override
  String get lockAddPersonFirst => 'Najprije dodaj osobu';

  @override
  String get orDivider => 'ili';

  @override
  String get openWhatYouGot => 'Otvori ono što je stiglo';

  @override
  String get openPasteIt => 'Zalijepi';

  @override
  String get openPasteItHint => 'Zaključani tekst, pozivnica ili potvrda';

  @override
  String get openLinksTip =>
      'Poveznice i QR kodovi stižu ovamo. Ništa se ne otvara dok ne dodirneš Otvori.';

  @override
  String get openNothingToPaste =>
      'Nema ničega za lijepljenje. Najprije kopiraj zaključani tekst.';

  @override
  String get openLockedWithPassword => 'Zaključano lozinkom';

  @override
  String get lockStepWho => 'Tko';

  @override
  String get lockStepWhat => 'Što';

  @override
  String lockForName(String name) {
    return 'Zaključaj za: $name';
  }

  @override
  String get lockKindMessage => 'Poruka';

  @override
  String get lockKindFile => 'Datoteka';

  @override
  String get lockWriteMessageHint => 'Napiši poruku…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Samo $name to može otvoriti, i to jednom.';
  }

  @override
  String get lockChooseFile => 'Odaberi datoteke';

  @override
  String get lockDropHint => 'Ili ih ispusti ovdje na računalu';

  @override
  String get lockChangeFile => 'Promijeni';

  @override
  String get lockPasswordLabel => 'Lozinka za ovo';

  @override
  String get lockSayPassword => 'Lozinku izgovori. Ne šalji je.';

  @override
  String get lockAction => 'Zaključaj';

  @override
  String get lockWriteSomethingFirst => 'Najprije nešto napiši.';

  @override
  String get lockChooseFileFirst => 'Najprije odaberi datoteku.';

  @override
  String get lockPasswordNotGood => 'Mora doseći razinu Dobra.';

  @override
  String get lockFailed => 'Zaključavanje nije uspjelo. Pokušaj ponovno.';

  @override
  String get lockStoppedNothingKept => 'Zaustavljeno. Ništa nije sačuvano.';

  @override
  String get workingLocking => 'Zaključavanje';

  @override
  String get workingOpening => 'Otvaranje';

  @override
  String get workingStarting => 'Pokretanje…';

  @override
  String get workingPause => 'Pauziraj';

  @override
  String get workingGoOn => 'Nastavi';

  @override
  String get workingPaused => 'Pauzirano';

  @override
  String lockedForName(String name) {
    return 'Zaključano za: $name';
  }

  @override
  String get lockedWithPassword => 'Zaključano lozinkom';

  @override
  String get lockedNowSendIt => 'Sada to pošalji.';

  @override
  String get lockedSentToShareMenu => 'Poslano u izbornik za dijeljenje.';

  @override
  String get lockedShareAgain => 'Podijeli ponovno';

  @override
  String get lockedCopyText => 'Kopiraj zaključani tekst';

  @override
  String get lockedSaveFile => 'Spremi zaključanu datoteku';

  @override
  String get flowDone => 'Gotovo';

  @override
  String get openChooseFile => 'Odaberi datoteke';

  @override
  String get openChooseFileHint => 'Jedna ili više datoteka .fuzz';

  @override
  String get openReading => 'Čitanje…';

  @override
  String openLinkTitle(String name) {
    return 'Otvoriti poruku koju šalje $name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Otvoriti datoteku koju šalje $name?';
  }

  @override
  String get openLinkLine =>
      'Otvara se jednom, a zatim ostaje u povijesti s tom osobom.';

  @override
  String get openLinkOpen => 'Otvori';

  @override
  String get openLinkNotNow => 'Ne sada';

  @override
  String replyLinkTitle(String name) {
    return 'Povezati se s osobom $name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Poveži se samo ako ti je ovu potvrdu poslala osoba $name.';
  }

  @override
  String get replyLinkConnect => 'Poveži';

  @override
  String get linkWaitsForSafe =>
      'Poveznica čeka. Otvorit će se kad izađeš iz ove stavke sefa.';

  @override
  String get fileWaitsForSafe =>
      'Datoteka čeka. Otvorit će se kad izađeš iz ove stavke sefa.';

  @override
  String openedFromName(String name) {
    return 'Šalje: $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Upravo sada · sačuvano u povijesti s osobom $name';
  }

  @override
  String get openedWithPassword => 'Otvoreno lozinkom';

  @override
  String get openedNotKept => 'Upravo sada · nije sačuvano';

  @override
  String openedInHistoryNow(String name) {
    return 'Sada je u povijesti s osobom $name.';
  }

  @override
  String get openedSaveTip =>
      'Spremanjem dobivaš običnu kopiju. Tada je tvoja.';

  @override
  String get openPasswordTitle => 'Koja je lozinka?';

  @override
  String get openPasswordLabel => 'Lozinka';

  @override
  String get openPasswordWrong =>
      'Time se ne otvara. Provjeri i pokušaj ponovno.';

  @override
  String get openErrorAlreadyTitle => 'Već otvoreno';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Svaka zaključana stvar otvara se jednom. Nalazi se u povijesti s osobom $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Nije od tvojih osoba';

  @override
  String get openErrorNotYoursLine => 'Najprije zatraži pozivnicu.';

  @override
  String get openErrorDamagedTitle => 'Ovo se ne može otvoriti';

  @override
  String get openErrorDamagedLine =>
      'Možda je odrezano, prestaro ili za nekog drugog. Zamoli pošiljatelja da to ponovno zaključa.';

  @override
  String get openErrorOldTitle => 'Prestaro za otvaranje';

  @override
  String openErrorOldLine(String name) {
    return 'Zamoli osobu $name da to ponovno zaključa.';
  }

  @override
  String get openErrorNewerTitle => 'Potreban je noviji Fuzzzy Ink';

  @override
  String get openErrorNewerLine => 'Ažuriraj aplikaciju pa pokušaj ponovno.';

  @override
  String get openErrorOwnTitle => 'To je tvoja vlastita pozivnica';

  @override
  String get openErrorOwnLine => 'Pošalji je drugoj osobi.';

  @override
  String get openErrorConnectedTitle => 'Već ste povezani';

  @override
  String openErrorConnectedLine(String name) {
    return 'Ti i $name već ste povezani.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Ovo nije iz aplikacije Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Otvori zaključani tekst, pozivnicu ili potvrdu.';

  @override
  String get openErrorArrivingTitle => 'Još stiže';

  @override
  String get openErrorArrivingLine =>
      'Pričekaj da datoteka stigne cijela pa pokušaj ponovno.';

  @override
  String get openErrorResendTitle => 'Ova se datoteka nije otvorila';

  @override
  String get openErrorResendLine =>
      'Sada se ne može otvoriti na ovom mobitelu. Zamoli pošiljatelja da je ponovno pošalje.';

  @override
  String openErrorGoToName(String name) {
    return 'Idi na: $name';
  }

  @override
  String get openErrorOk => 'U redu';

  @override
  String get openFailed => 'Otvaranje nije uspjelo. Pokušaj ponovno.';

  @override
  String get shareTitleInvite => 'Podijeli pozivnicu';

  @override
  String get shareTitleReply => 'Podijeli potvrdu';

  @override
  String get shareTitleMessage => 'Podijeli zaključanu poruku';

  @override
  String get shareTitleFile => 'Podijeli zaključanu datoteku';

  @override
  String get shareLineInvite => 'Bilo kojim putem. Čak i javno.';

  @override
  String get shareLineReply => 'Kojim god putem želiš.';

  @override
  String shareLineForName(String name) {
    return 'Samo $name to može otvoriti.';
  }

  @override
  String get shareLinePassword => 'Potrebna je lozinka.';

  @override
  String get shareSendLink => 'Pošalji poveznicu';

  @override
  String get shareSendLinkHint => 'Otvara se u aplikaciji';

  @override
  String get shareShowQr => 'Prikaži QR kod';

  @override
  String get shareShowQrHint => 'Druga osoba ga skenira';

  @override
  String get shareSendFile => 'Pošalji kao datoteku';

  @override
  String get shareSendFileHint => 'Mala datoteka';

  @override
  String get shareCopyText => 'Kopiraj kao tekst';

  @override
  String get shareCopyTextHint => 'Svugdje ostaje zaključano';

  @override
  String get shareCopiedStaysLocked => 'Kopirano. Ostaje zaključano.';

  @override
  String get qrLabelInvite => 'Tvoja pozivnica';

  @override
  String get qrLabelReply => 'Tvoja potvrda';

  @override
  String get qrLabelMessage => 'Zaključana poruka';

  @override
  String qrLetNameScan(String name) {
    return 'Neka $name ovo skenira.';
  }

  @override
  String get qrLetThemScan => 'Neka druga osoba ovo skenira.';

  @override
  String get qrSafeToShowAnyone =>
      'Sigurno je pokazati bilo kome. Vas povezuje samo potvrda druge osobe.';

  @override
  String get qrOnlyRightPerson => 'Pokaži ga samo pravoj osobi.';

  @override
  String get historyYouLockedMessage => 'Zaključao si poruku';

  @override
  String get historyYouOpenedMessage => 'Otvorio si poruku';

  @override
  String historyYouLockedFile(String file) {
    return 'Zaključao si: $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Otvorio si: $file';
  }

  @override
  String get historyTapToRead => 'dodirni za čitanje';

  @override
  String get historyTapToSee => 'dodirni za prikaz';

  @override
  String get fileCardLocked => 'Zaključano';

  @override
  String get fileCardKeptInSafe => 'Čuva se zaključano u Mojem sefu';

  @override
  String get lockedPreviewLabel => 'Zaključana verzija · sigurno za slanje';

  @override
  String get confirmCopied => 'Kopirano';

  @override
  String get confirmHandedOver => 'Predano';

  @override
  String get safetyGridLabel => 'Sigurnosni brojevi';

  @override
  String lockoutWaitLeft(String time) {
    return 'Pričekaj $time';
  }

  @override
  String get settingsLookAndLanguage => 'Izgled i jezik';

  @override
  String get settingsLook => 'Izgled';

  @override
  String get settingsLanguage => 'Jezik';

  @override
  String get lookLikeMyPhone => 'Kao na mobitelu';

  @override
  String get lookLight => 'Svijetlo';

  @override
  String get lookDark => 'Tamno';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Mali likovi čuvaju tvoj sef i lokote. Samo iz zabave.';

  @override
  String get fuzzzyCastOn =>
      'Fuzzzy Cast je uključen. Tvoji čuvari su na straži.';

  @override
  String get softSounds => 'Tihi zvukovi';

  @override
  String get safeLockedTitle => 'Moj sef je zaključan';

  @override
  String get safeLockButton => 'Zaključaj Moj sef';

  @override
  String get safeOpensWithMaster => 'Otvara se tvojom glavnom lozinkom.';

  @override
  String get safeOpensWithOwn => 'Otvara se lozinkom sefa.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Otvori uz Face ID',
        'touchId': 'Otvori uz Touch ID',
        'fingerprint': 'Otvori otiskom prsta',
        'face': 'Otvori licem',
        'other': 'Otvori otiskom prsta ili licem',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Koristi glavnu lozinku';

  @override
  String get safeUseSafePassword => 'Koristi lozinku sefa';

  @override
  String get safePasswordField => 'Lozinka sefa';

  @override
  String get safeOpenButton => 'Otvori Moj sef';

  @override
  String get safeUseRecoveryKey => 'Koristi ključ za oporavak';

  @override
  String get safeWrongPassword => 'Nije točno. Pokušaj ponovno.';

  @override
  String get safeTooManyTries => 'Previše pokušaja.';

  @override
  String get safeCouldNotOpen =>
      'Moj sef nije moguće otvoriti. Pokušaj ponovno.';

  @override
  String get safeRecoveryTitle => 'Upiši svoj ključ za oporavak';

  @override
  String get safeRecoveryLine => 'Razmaci i velika slova nisu bitni.';

  @override
  String get safeRecoveryNoKey =>
      'Nemaš ključ? Onda ga ništa ne može otvoriti.';

  @override
  String get safeRecoveryNewPassword => 'Nova lozinka sefa';

  @override
  String get safeSearch => 'Pretraži';

  @override
  String get safeAllGroups => 'Sve grupe';

  @override
  String get safeNewGroup => 'Nova grupa';

  @override
  String get safeEmptyTitle => 'Ovdje još nema ničega';

  @override
  String get safeEmptyLine => 'Dodirni Dodaj.';

  @override
  String get safeNothingFound => 'Ništa nije pronađeno';

  @override
  String get safeTryAnotherWord => 'Pokušaj s drugom riječi.';

  @override
  String get safeLoadError =>
      'Moj sef nije moguće učitati. Zaključaj ga i ponovno otvori.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Sam se zaključava nakon $minutes min odsutnosti';
  }

  @override
  String get safeAdd => 'Dodaj';

  @override
  String get safeAddTitle => 'Dodaj u Moj sef';

  @override
  String get safeUsername => 'Korisničko ime ili e-pošta';

  @override
  String get safeWebsite => 'Web-stranica';

  @override
  String get safeNotes => 'Bilješke';

  @override
  String get safeShowPassword => 'Prikaži lozinku';

  @override
  String get safeHidePassword => 'Sakrij lozinku';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Kopirano · briše se za $seconds s';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Kopirane lozinke brišu se nakon $seconds s.';
  }

  @override
  String get safeCleared => 'Obrisano.';

  @override
  String get safeCopyOff => 'Kopiranje je isključeno u Postavkama.';

  @override
  String get safeGroup => 'Grupa';

  @override
  String get safeNoGroup => 'Bez grupe';

  @override
  String get safeMove => 'Premjesti';

  @override
  String get safeEdit => 'Uredi';

  @override
  String safeMoreFor(String title) {
    return 'Više za: $title';
  }

  @override
  String get safeSaveTip => 'Spremanjem dobivaš običnu kopiju. Tada je tvoja.';

  @override
  String get safeMoveToGroup => 'Premjesti u grupu';

  @override
  String safeDeleteTitle(String title) {
    return 'Izbrisati stavku $title?';
  }

  @override
  String get safeDeleteLine =>
      'Zauvijek nestaje iz Mojeg sefa. Nema poništavanja.';

  @override
  String get safeDeleted => 'Izbrisano iz Mojeg sefa.';

  @override
  String safeMovedTo(String group) {
    return 'Premješteno u: $group.';
  }

  @override
  String get safeMovedOut => 'Uklonjeno iz grupe.';

  @override
  String get safeSaved => 'Spremljeno u Moj sef.';

  @override
  String get safeItemLoadFailed => 'Ovo nije moguće otvoriti. Pokušaj ponovno.';

  @override
  String get safeSaveFailed => 'Spremanje nije uspjelo. Pokušaj ponovno.';

  @override
  String get safeGroupName => 'Naziv grupe';

  @override
  String get safeGroupHint => 'npr. Obitelj';

  @override
  String get safeAddGroup => 'Dodaj grupu';

  @override
  String get safeNewPasswordTitle => 'Nova lozinka';

  @override
  String get safeNewNoteTitle => 'Nova bilješka';

  @override
  String get safeNewFileTitle => 'Nova datoteka';

  @override
  String get safeTitle => 'Naslov';

  @override
  String get safeTitleHintPassword => 'npr. Aplikacija banke';

  @override
  String get safeTitleHintNote => 'npr. Broj putovnice';

  @override
  String get safeTitleHintFile => 'npr. Osiguranje kuće';

  @override
  String get safeOptional => 'neobavezno';

  @override
  String get safeNoteHint => 'Bilo što što treba čuvati';

  @override
  String get safeChooseFile => 'Odaberi datoteku';

  @override
  String get safeOriginalStays => 'Tvoj izvornik ostaje gdje jest.';

  @override
  String get safeChangeFile => 'Promijeni';

  @override
  String get safeChooseFileFirst => 'Najprije odaberi datoteku.';

  @override
  String get accessWelcomeLine => 'Zaključaj. Samo primatelj to može otvoriti.';

  @override
  String get accessWelcomeTag => 'Bez računa · ništa ne ide na internet';

  @override
  String get accessStart => 'Započni';

  @override
  String get accessHowItWorks => 'Kako funkcionira';

  @override
  String get accessHowAddPerson => 'Dodaj osobu';

  @override
  String get accessHowLockForThem => 'Zaključaj za tu osobu';

  @override
  String get accessHowTheyOpenOnce => 'Ta osoba to otvara jednom';

  @override
  String get accessWhyOnce => 'Zašto jednom?';

  @override
  String get accessHowTip =>
      'Jedna glavna lozinka čuva sve. Izradit ćeš je u sljedećem koraku.';

  @override
  String get accessContinue => 'Nastavi';

  @override
  String get accessStepPassword => 'Lozinka';

  @override
  String get accessMakeMasterPassword => 'Izradi glavnu lozinku';

  @override
  String get accessTypeItAgain => 'Upiši je ponovno';

  @override
  String get accessNoResetBold => 'Nema ponovnog postavljanja.';

  @override
  String get accessNoResetLine =>
      'Izgubiš li nju i ključ za oporavak, sve je nestalo.';

  @override
  String get accessUnderstandNoAccess =>
      'Razumijem: bez lozinke i bez ključa nema pristupa.';

  @override
  String get accessPasswordsDontMatch => 'Još se ne podudaraju.';

  @override
  String get accessStrengthWeak => 'Slaba';

  @override
  String get accessStrengthFair => 'Osrednja';

  @override
  String get accessStrengthGood => 'Dobra';

  @override
  String get accessStrengthStrong => 'Jaka';

  @override
  String get accessStrengthHintEmpty => 'Savjet: nekoliko nasumičnih riječi.';

  @override
  String get accessStrengthHintWeak => 'Produlji je.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Lako ju je pogoditi. Nekoliko nasumičnih riječi je jače. Ipak je možeš upotrijebiti.';

  @override
  String get accessStrengthHintFair => 'Dodaj još nekoliko riječi.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Može biti jača. Dodaj još nekoliko riječi. Ipak je možeš upotrijebiti.';

  @override
  String get accessStrengthHintGood => 'Teško ju je pogoditi.';

  @override
  String get accessStrengthHintStrong => 'Vrlo ju je teško pogoditi.';

  @override
  String accessStrengthLabel(String level) {
    return 'Jačina lozinke: $level';
  }

  @override
  String get accessShowPassword => 'Prikaži lozinku';

  @override
  String get accessHidePassword => 'Sakrij lozinku';

  @override
  String get accessYourRecoveryKey => 'Tvoj ključ za oporavak';

  @override
  String get accessRecoverySpare => 'Tvoja rezerva, ako zaboraviš lozinku.';

  @override
  String get accessPrint => 'Ispiši';

  @override
  String get accessSaveAsFile => 'Spremi kao datoteku';

  @override
  String get accessSaved => 'Spremljeno';

  @override
  String get accessKeepOffPhone =>
      'Ne drži ga na ovom mobitelu. Svatko tko ga ima može otvoriti sve.';

  @override
  String get accessKeptItSafe => 'Ključ je na sigurnom';

  @override
  String get accessSkipForNow => 'Zasad preskoči';

  @override
  String get accessSkipKeyTitle => 'Preskočiti ključ za oporavak?';

  @override
  String get accessSkipKeyMessage =>
      'Zaboraviš li lozinku bez njega, sve je izgubljeno. Možeš ga izraditi kasnije u Postavkama.';

  @override
  String get accessSkipKeyKeep => 'Spremi ga sada';

  @override
  String get accessSkipKeyAnyway => 'Ipak preskoči';

  @override
  String get accessPrintPreview => 'Pregled ispisa';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · ključ za oporavak';

  @override
  String get accessPrintLine1 =>
      'Otvara Fuzzzy Ink i Moj sef ako zaboraviš lozinku.';

  @override
  String get accessPrintLine2 =>
      'Svatko tko ima ovaj ključ i tvoj mobitel može otvoriti sve. Drži ga daleko od mobitela.';

  @override
  String get accessPrintLine3 =>
      'Izgubiš li lozinku i ovaj ključ, ništa se ne može vratiti.';

  @override
  String accessPrintMade(String date) {
    return 'Izrađeno $date. Novi ključ iz Postavki poništava ovaj.';
  }

  @override
  String get accessPrintHint =>
      'Otvorit će se izbornik za dijeljenje. Ondje odaberi Ispis, a ne Spremi u Fotografije ni aplikaciju u oblaku.';

  @override
  String get accessPrintHintIos =>
      'Odaberi pisač. Ključ ide izravno na njega, bez spremljene kopije.';

  @override
  String get accessPrintHintMac =>
      'Otvorit će se prozor za ispis. Odaberi svoj pisač, a ne Spremi kao PDF.';

  @override
  String get accessPrintFailed =>
      'List za ispis nije moguće izraditi. Pokušaj sa Spremi kao datoteku.';

  @override
  String get accessStepQuickUnlock => 'Brzo otključavanje';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Otključavati uz Face ID?',
        'touchId': 'Otključavati uz Touch ID?',
        'fingerprint': 'Otključavati otiskom prsta?',
        'face': 'Otključavati licem?',
        'other': 'Otključavati otiskom prsta ili licem?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Tvoja lozinka uvijek radi.';

  @override
  String get accessBioTip => 'Sam se zaključava nakon 5 minuta odsutnosti';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Koristi Face ID',
        'touchId': 'Koristi Touch ID',
        'fingerprint': 'Koristi otisak prsta',
        'face': 'Koristi otključavanje licem',
        'other': 'Koristi otisak prsta ili lice',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Ne sada';

  @override
  String get accessReadyTitle => 'Sve je spremno';

  @override
  String get accessAddFirstPerson => 'Dodaj prvu osobu';

  @override
  String get accessLookAround => 'Najprije razgledaj';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink je zaključan';

  @override
  String get accessWrongPassword => 'Nije točno. Pokušaj ponovno.';

  @override
  String get accessTooManyTries => 'Previše pokušaja.';

  @override
  String get accessForgotPassword => 'Zaboravljena lozinka?';

  @override
  String get accessLinkWaiting => 'Poveznica čeka. Otključaj da je otvoriš.';

  @override
  String get accessFileWaiting => 'Datoteka čeka. Otključaj da je otvoriš.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID se promijenio pa je brzo otključavanje isključeno. Ponovno ga uključi u Postavkama.',
        'touchId':
            'Touch ID se promijenio pa je brzo otključavanje isključeno. Ponovno ga uključi u Postavkama.',
        'fingerprint':
            'Tvoji otisci prstiju su se promijenili pa je brzo otključavanje isključeno. Ponovno ga uključi u Postavkama.',
        'face':
            'Tvoje otključavanje licem se promijenilo pa je brzo otključavanje isključeno. Ponovno ga uključi u Postavkama.',
        'other':
            'Tvoj otisak prsta ili lice se promijenio pa je brzo otključavanje isključeno. Ponovno ga uključi u Postavkama.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Ažuriranje je isključilo brzo otključavanje radi veće sigurnosti. Ponovno ga uključi u Postavkama.';

  @override
  String get accessRecoveryKeyHeader => 'Ključ za oporavak';

  @override
  String get accessTypeRecoveryKey => 'Upiši svoj ključ za oporavak';

  @override
  String get accessSpacesDontMatter => 'Razmaci i velika slova nisu bitni.';

  @override
  String get accessNoKeyNothing =>
      'Nemaš ključ? Onda ga ništa ne može otvoriti.';

  @override
  String get accessKeyTooShort => 'Ključ za oporavak ima 8 skupina od 4 znaka.';

  @override
  String get accessKeyDoesntMatch =>
      'Taj ključ ne odgovara. Provjeri svaku skupinu.';

  @override
  String get accessNewMasterPassword => 'Nova glavna lozinka';

  @override
  String get accessKeyAccepted => 'Ključ je prihvaćen.';

  @override
  String get accessSaveNewPassword => 'Spremi novu lozinku';

  @override
  String get accessNewPasswordSaved => 'Nova glavna lozinka je spremljena.';

  @override
  String get accessSettingsKeepingSafe => 'Sigurnost';

  @override
  String get accessChangeIt => 'Promijeni';

  @override
  String get accessMakeNewOne => 'Izradi novi';

  @override
  String get accessNoKeyYet => 'Još nema';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Otisak prsta',
        'face': 'Otključavanje licem',
        'other': 'Otisak prsta ili lice',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Nije dostupno na ovom uređaju';

  @override
  String get accessLockTheApp => 'Zaključaj aplikaciju';

  @override
  String accessLockAfter(String time) {
    return 'Nakon: $time';
  }

  @override
  String get accessLockNow => 'Zaključaj sada';

  @override
  String get accessLockAfterTitle => 'Zaključaj aplikaciju nakon';

  @override
  String get accessRightAway => 'Odmah';

  @override
  String get accessOneMinute => '1 minuta';

  @override
  String get accessFiveMinutes => '5 minuta';

  @override
  String get accessFifteenMinutes => '15 minuta';

  @override
  String get accessOneHour => '1 sat';

  @override
  String get accessRecommended => 'preporučeno';

  @override
  String get accessOpensWith => 'Otvara se s';

  @override
  String get accessItsOwnPassword => 'Vlastitom lozinkom';

  @override
  String get accessCopyPasswords => 'Kopiranje lozinki';

  @override
  String get accessClearsAfter30 => 'Briše se nakon 30 sekundi';

  @override
  String get accessOff => 'Isključeno';

  @override
  String get accessSoftSoundsSoon => 'Stiže u ažuriranju';

  @override
  String get accessHelp => 'Pomoć';

  @override
  String get accessHowFuzzzyInkWorks => 'Kako funkcionira Fuzzzy Ink';

  @override
  String get accessPrivacyTermsSupport => 'Privatnost, uvjeti i podrška';

  @override
  String get accessOpensYourBrowser => 'Otvara tvoj preglednik';

  @override
  String get accessBrowserTip =>
      'Otvara tvoj preglednik. Sama aplikacija nikad ne ide na internet.';

  @override
  String get accessDeveloper => 'Za razvojne programere';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · verzija $version (build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Uključi Face ID',
        'touchId': 'Uključi Touch ID',
        'fingerprint': 'Uključi otisak prsta',
        'face': 'Uključi otključavanje licem',
        'other': 'Uključi otisak prsta ili lice',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Jednom upiši svoju glavnu lozinku.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID za Moj sef',
        'touchId': 'Touch ID za Moj sef',
        'fingerprint': 'Otisak prsta za Moj sef',
        'face': 'Otključavanje licem za Moj sef',
        'other': 'Otisak prsta ili lice za Moj sef',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Jednom upiši vlastitu lozinku Mojeg sefa.';

  @override
  String get accessTurnOn => 'Uključi';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID je uključen.',
        'touchId': 'Touch ID je uključen.',
        'fingerprint': 'Otisak prsta je uključen.',
        'face': 'Otključavanje licem je uključeno.',
        'other': 'Otisak prsta ili lice je uključeno.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Lozinka Mojeg sefa';

  @override
  String get accessChangeMasterPassword => 'Promijeni glavnu lozinku';

  @override
  String get accessCurrentPassword => 'Trenutačna lozinka';

  @override
  String get accessNewPassword => 'Nova lozinka';

  @override
  String get accessRecoveryKeepsWorking =>
      'Tvoj ključ za oporavak i dalje radi.';

  @override
  String get accessChangePassword => 'Promijeni lozinku';

  @override
  String get accessMasterPasswordChanged => 'Glavna lozinka je promijenjena.';

  @override
  String get accessMakeNewKey => 'Izradi novi ključ';

  @override
  String get accessOldKeyStops => 'Stari ključ prestaje raditi.';

  @override
  String get accessSafePasswordToo =>
      'Moj sef ima vlastitu lozinku. Upiši i nju kako bi novi ključ otvarao Moj sef.';

  @override
  String get accessYourNewKey => 'Tvoj novi ključ';

  @override
  String get accessNoPasswordNoKey => 'Bez lozinke i bez ključa nema pristupa.';

  @override
  String get accessNewKeyKept => 'Tvoj novi ključ za oporavak je postavljen.';

  @override
  String get accessSafeOpensWith => 'Moj sef se otvara s';

  @override
  String get accessSimplestRecommended => 'Najjednostavnije. Preporučeno.';

  @override
  String get accessOneMoreToRemember => 'Još jedna za pamćenje';

  @override
  String get accessSafePassword => 'Lozinka sefa';

  @override
  String get accessSaveSafePassword => 'Spremi lozinku sefa';

  @override
  String get accessSafeHasOwnPassword => 'Moj sef sada ima vlastitu lozinku.';

  @override
  String get accessSafeGetsNewKey =>
      'Zatim dobivaš novi ključ za oporavak. On otvara Moj sef, a stari ključ prestaje raditi.';

  @override
  String get accessUseMasterPassword => 'Koristi glavnu lozinku';

  @override
  String get accessSafeUsesMaster =>
      'Moj sef se ponovno otvara tvojom glavnom lozinkom.';

  @override
  String get accessSafeNotMadeYet =>
      'Moj sef još nije izrađen. Jednom ga otvori iz njegove kartice.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Tvoja glavna lozinka, za potvrdu';

  @override
  String get accessHowOnceTitle => 'Svaka se stvar otvara jednom';

  @override
  String get accessHowOnceBody =>
      'Otvaranje troši njezin ključ. Kopija ostaje u tvojoj povijesti.';

  @override
  String get accessHowHistoryTitle => 'Povijest ostaje na ovom mobitelu';

  @override
  String get accessHowHistoryBody =>
      'Zaključana je tvojom glavnom lozinkom. Novi mobitel je ne može pročitati. Spremi povijest s nekom osobom kao datoteku da sačuvaš kopiju.';

  @override
  String get accessHowOrderTitle => 'Otvaraj redom';

  @override
  String get accessHowOrderBody =>
      'Vrlo stara poruka možda je prestara za otvaranje. Tada zamoli pošiljatelja da je ponovno zaključa.';

  @override
  String get accessHowCheckTitle => 'Provjera osobe';

  @override
  String get accessHowCheckBody =>
      'Iste slike na oba mobitela: nitko nije upao između vas. \"Provjereno\" je tvoja vlastita bilješka.';

  @override
  String get accessHowLinksTitle => 'Poveznice';

  @override
  String get accessHowLinksBody =>
      'Ono što dolazi iza znaka # nikad ne stiže do naše web-stranice.';

  @override
  String get accessHowFilesTitle => 'Datoteke koje spremiš';

  @override
  String get accessHowFilesBody =>
      'Aplikacija čuva samo zaključane datoteke. Za spremljenu kopiju brineš ti.';

  @override
  String get accessHowHoodTitle => 'Ispod haube';

  @override
  String get accessHowHoodBody =>
      'Poruke koriste Olm double ratchet (vodozemac, neovisno revidiran): novi ključ za svaku poruku. Datoteke se pečate algoritmom XChaCha20-Poly1305 u dijelovima. Lozinke prolaze kroz Argon2id. Ključevi žive u izvornoj jezgri aplikacije i nikad se nikamo ne šalju.';

  @override
  String get accessMoreAboutEncryption => 'Više o šifriranju';

  @override
  String personMoreFor(String name) {
    return 'Više za: $name';
  }

  @override
  String get personNotCheckedLead => 'Još nije provjereno.';

  @override
  String get personNotCheckedAction => 'Provjeri slike.';

  @override
  String get historyFilterAll => 'Sve';

  @override
  String get historyFilterLocked => 'Zaključano';

  @override
  String get historyFilterOpened => 'Otvoreno';

  @override
  String get historyToday => 'Danas';

  @override
  String get historyYesterday => 'Jučer';

  @override
  String get historyEmpty => 'Ovdje još nema ničega.';

  @override
  String get historyEmptyLocked => 'Još ništa nije zaključano.';

  @override
  String get historyEmptyOpened => 'Još ništa nije otvoreno.';

  @override
  String get historyStaysLocked =>
      'Povijest ostaje zaključana na ovom mobitelu.';

  @override
  String get historyLoadError => 'Povijest nije moguće učitati.';

  @override
  String waitingCardTitle(String name) {
    return 'Čeka se potvrda: $name';
  }

  @override
  String get waitingShareInviteAgain => 'Ponovno podijeli pozivnicu';

  @override
  String get waitingGotReply => 'Imam potvrdu';

  @override
  String get personMenuCheckNumbers => 'Provjeri slike';

  @override
  String get personMenuNotCheckedYet => 'Još nije provjereno';

  @override
  String get personMenuSendReplyAgain => 'Ponovno pošalji svoju potvrdu';

  @override
  String get personMenuSaveHistory => 'Spremi povijest kao datoteku';

  @override
  String get personMenuSaveHistoryHint => 'Zaključano lozinkom';

  @override
  String personMenuRemove(String name) {
    return 'Ukloni osobu $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Ukloniti osobu $name?';
  }

  @override
  String get removePersonBody =>
      'Povijest i datoteke s tom osobom nestaju s ovog mobitela. Nema poništavanja.';

  @override
  String get removePersonConfirm => 'Ukloni';

  @override
  String removePersonDone(String name) {
    return 'Osoba $name je uklonjena.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Osobu $name nije moguće ukloniti. Pokušaj ponovno.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Spremi povijest s osobom $name';
  }

  @override
  String get exportHistoryLine => 'Jedna datoteka, zaključana ovom lozinkom.';

  @override
  String get exportHistoryPassword => 'Lozinka za datoteku';

  @override
  String get exportHistorySave => 'Spremi datoteku';

  @override
  String get exportHistorySaved => 'Povijest je spremljena kao datoteka.';

  @override
  String itemForName(String name) {
    return 'Za: $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Zaključao si ovo · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Otvoreno $day · $time';
  }

  @override
  String get itemShareAgain => 'Podijeli ponovno';

  @override
  String get itemCopyLocked => 'Kopiraj zaključano';

  @override
  String get itemOnlyLockedKept => 'Čuva se samo zaključana kopija.';

  @override
  String get itemSave => 'Spremi';

  @override
  String get itemUnreadable =>
      'Ova se poruka ne može pročitati na ovom mobitelu.';

  @override
  String get itemDone => 'Gotovo';

  @override
  String get inviteStepName => 'Ime';

  @override
  String get inviteStepSend => 'Slanje';

  @override
  String get inviteWhoFor => 'Za koga je?';

  @override
  String get inviteTheirName => 'Ime osobe';

  @override
  String get inviteNameHint => 'npr. Tamar';

  @override
  String get inviteOnlyYouSee => 'Vidiš ga samo ti.';

  @override
  String get inviteMake => 'Izradi pozivnicu';

  @override
  String get inviteNameTaken => 'Već imaš nekoga s tim imenom.';

  @override
  String get inviteMakeFailed =>
      'Pozivnicu nije moguće izraditi. Pokušaj ponovno.';

  @override
  String inviteSendTo(String name) {
    return 'Pošalji je osobi $name';
  }

  @override
  String get inviteDoneForNow => 'Zasad gotovo';

  @override
  String inviteGotNameReply(String name) {
    return 'Imam potvrdu od osobe $name';
  }

  @override
  String get inviteSharedLine => 'Poslano u izbornik za dijeljenje.';

  @override
  String get inviteConnecting => 'Povezivanje…';

  @override
  String get inviteLoadFailed =>
      'Pozivnicu nije moguće pročitati. Zatvori je i ponovno otvori.';

  @override
  String get replyOpenTitle => 'Otvori potvrdu';

  @override
  String get pasteItHint => 'Kopirani tekst ili poveznica';

  @override
  String get chooseFile => 'Odaberi datoteku';

  @override
  String get chooseFileHint => 'Datoteka koju je poslala druga osoba';

  @override
  String get replyNothingToPaste =>
      'Nema ničega za lijepljenje. Najprije kopiraj potvrdu.';

  @override
  String get inviteNothingToPaste =>
      'Nema ničega za lijepljenje. Najprije kopiraj pozivnicu.';

  @override
  String get notAReply => 'To nije potvrda. Provjeri što si zalijepio.';

  @override
  String get couldNotReadFile => 'Tu datoteku nije moguće pročitati.';

  @override
  String get replyNotConnected =>
      'Ta vas potvrda nije povezala. Zatraži je ponovno.';

  @override
  String get gotStepOpen => 'Otvori';

  @override
  String get gotStepReply => 'Potvrda';

  @override
  String get gotOpenTitle => 'Otvori pozivnicu';

  @override
  String get gotInviteGood => 'Pozivnica je ispravna.';

  @override
  String get gotInviteOlderApp =>
      'Ova je pozivnica iz starije verzije aplikacije Fuzzzy Ink. Ovu osobu možeš provjeriti samo cijelim brojem.';

  @override
  String get gotWhoSent => 'Tko ju je poslao?';

  @override
  String get gotAccept => 'Prihvati';

  @override
  String get gotOwnInviteTitle => 'To je tvoja vlastita pozivnica';

  @override
  String get gotOwnInviteLine => 'Pošalji je drugoj osobi.';

  @override
  String get gotAlreadyTitle => 'Već ste povezani';

  @override
  String get gotAlreadyLine =>
      'Ova je pozivnica već otvorena na ovom mobitelu.';

  @override
  String get gotDamagedTitle => 'Ovo se ne može otvoriti';

  @override
  String get gotDamagedLine =>
      'Možda je odrezano ili je za nekog drugog. Zamoli pošiljatelja da to ponovno pošalje.';

  @override
  String get gotAcceptFailed =>
      'Pozivnicu nije moguće prihvatiti. Pokušaj ponovno.';

  @override
  String replySendTo(String name) {
    return 'Pošalji svoju potvrdu osobi $name';
  }

  @override
  String get replySameWay => 'Istim putem kojim je stigla pozivnica.';

  @override
  String get replyCheckTip => 'Zatim zajedno provjerite slike.';

  @override
  String get stepInviteOpened => 'Pozivnica otvorena';

  @override
  String get stepYouReply => 'Ti prihvaćaš';

  @override
  String connectedWith(String name) {
    return 'Povezano s osobom $name';
  }

  @override
  String isItReally(String name) {
    return 'Je li to stvarno $name?';
  }

  @override
  String get checkTogether => 'Zajedno provjerite slike.';

  @override
  String get checkNow => 'Provjeri sada';

  @override
  String get checkLater => 'Kasnije';

  @override
  String get twiceTitle => 'Možda je prihvatio netko drugi';

  @override
  String twiceLine(String name) {
    return 'Tvoja pozivnica za osobu $name prihvaćena je dvaput.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Još ništa ne zaključavaj za osobu $name.';
  }

  @override
  String get twiceNoteRest => 'Najprije provjeri slike.';

  @override
  String twiceRemove(String name) {
    return 'Ukloni osobu $name, pozovi ponovno';
  }

  @override
  String get safetyCompare => 'Usporedite u pozivu ili jedno uz drugo.';

  @override
  String get safetySame => 'Isti brojevi';

  @override
  String get safetyDifferent => 'Različiti brojevi';

  @override
  String get safetyMarkNotChecked => 'Označi kao Nije provjereno';

  @override
  String safetyCheckedBefore(String name) {
    return 'Osobu $name već si provjerio.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return 'Osoba $name sada je označena kao Nije provjereno.';
  }

  @override
  String get safetyLoadFailed =>
      'Brojeve nije moguće pročitati. Zatvori ih i ponovno otvori.';

  @override
  String get safetySaveFailed => 'To nije moguće spremiti. Pokušaj ponovno.';

  @override
  String get infoCheckPicturesTitle => 'Zašto provjeravati slike?';

  @override
  String get infoCheckPicturesLine2 =>
      'Iste slike na oba mobitela: nitko nije upao između vas.';

  @override
  String get picturesCompare =>
      'U pozivu izgovorite četiri slike jedno drugome.';

  @override
  String get picturesSame => 'Iste slike';

  @override
  String get picturesDifferent => 'Različite slike';

  @override
  String picturesWaiting(String name) {
    return 'Slike se pojavljuju nakon prve poruke od osobe $name.';
  }

  @override
  String get picturesBothPhones =>
      'Isto je samo ako oba mobitela prikazuju četiri slike.';

  @override
  String picturesWaitingSent(String name) {
    return 'Osoba $name već je poslala poruku?';
  }

  @override
  String get picturesHeldBackLead => 'Onda bi slike trebale biti ovdje.';

  @override
  String get picturesHeldBackRest =>
      'Netko je možda upao između vas. Usporedite cijeli broj.';

  @override
  String get picturesFullNumberLink => 'Vrlo privatno? Usporedite cijeli broj.';

  @override
  String get picturesFullNumber => 'Usporedi cijeli broj';

  @override
  String get picturesGridLabel => 'Sigurnosne slike';

  @override
  String pictureLabel(int number, String name) {
    return 'Slika $number: $name';
  }

  @override
  String get picturesNone =>
      'Za ovu vezu nema slika. Umjesto toga usporedite brojeve.';

  @override
  String get picturesMismatchTitle => 'Netko je možda upao između vas';

  @override
  String picturesMismatchLine(String name) {
    return 'Poruke osobe $name ne odgovaraju pozivnici koju si prihvatio.';
  }

  @override
  String get picturesCompareAgain => 'Usporedi ponovno';

  @override
  String get picturesLoadFailed =>
      'Slike nije moguće učitati. Zatvori ih i ponovno otvori.';

  @override
  String mismatchLead(String name) {
    return 'Ne šalji ništa osobi $name.';
  }

  @override
  String get mismatchRest =>
      'Netko je možda upao između vas. Ukloni osobu i ponovno je dodaj, najbolje uživo.';

  @override
  String checkedTitle(String name) {
    return 'To je stvarno $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Tu datoteku nije moguće pročitati. Ponovno je otvori s mjesta gdje se nalazi.';

  @override
  String get protectionFromStart => 'Kvantno zaštićeno od prve poruke.';

  @override
  String get protectionOnLead => 'Kvantno zaštićeno.';

  @override
  String get protectionOnRest => 'Ranije poruke ostaju kakve su bile.';

  @override
  String get protectionSendingLead => 'Tvoje poruke su kvantno zaštićene.';

  @override
  String protectionSendingRest(String name) {
    return 'Poruke osobe $name bit će zaštićene čim otvori jednu od tvojih.';
  }

  @override
  String get protectionUpgradingLead => 'Kvantna zaštita se uključuje.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Uključena je čim pošalješ poruku i osoba $name odgovori.';
  }

  @override
  String get protectionNotYetLead => 'Još nije kvantno zaštićeno.';

  @override
  String protectionNotYetRest(String name) {
    return 'Sve i dalje radi. Zaštita se uključuje sama čim osoba $name bude imala najnoviji Fuzzzy Ink i svatko od vas pošalje poruku.';
  }

  @override
  String get quantumCheckOfferLead => 'Kvantna zaštita je uključena.';

  @override
  String get quantumCheckOfferAction => 'Usporedi novi broj da je potvrdiš.';

  @override
  String get quantumCheckOfferDismiss => 'Ne sada';

  @override
  String get safetyNumberV1 =>
      'Verzija 1. Ako drugi telefon prikazuje verziju 3, neka svatko pošalje poruku, pa ponovno usporedite. Ako ne prikazuje nijednu verziju, prvo ažurirajte obje aplikacije.';

  @override
  String get safetyNumberV3FromStart =>
      'Verzija 3. I drugi telefon mora prikazivati verziju 3. Ako prikazuje verziju 1, ne označavaj kao provjereno: netko je možda upao između vas. Ukloni osobu i ponovno je dodaj.';

  @override
  String get safetyNumberV3Upgraded =>
      'Verzija 3. Ako drugi telefon još prikazuje verziju 1, neka svatko pošalje poruku, pa ponovno usporedite. Označi kao provjereno tek kad oba prikazuju verziju 3 i iste brojeve.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Osobu $name provjerio si prije nego što je kvantna zaštita uključena. Usporedi ove brojeve još jednom da je potvrdiš.';
  }

  @override
  String picturesVersion(int version) {
    return 'Verzija $version. Oba telefona moraju prikazivati istu verziju.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Osobu $name provjerio si prije nego što je kvantna zaštita uključena. Usporedi cijeli broj da je potvrdiš.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Nije kvantno zaštićeno';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Poruke s osobom $name sada su kvantno zaštićene, pa ova nije otvorena. Zamoli osobu $name da je ponovno zaključa.';
  }

  @override
  String get fileUnprotected =>
      'Ova datoteka nije kvantno zaštićena, pa nije otvorena. Zamoli pošiljatelja da je ponovno zaključa.';

  @override
  String get gotInviteNotProtected =>
      'Ova je pozivnica iz starije verzije aplikacije Fuzzzy Ink. Počinjete bez kvantne zaštite; ona se uključuje sama čim druga osoba ažurira aplikaciju.';

  @override
  String get itemNotQuantumProtected => 'Nije kvantno zaštićeno';

  @override
  String get accessKeysMissing =>
      'Ključevi aplikacije Fuzzzy Ink nedostaju u sigurnoj pohrani ključeva ovog uređaja, ali tvoji razgovori ili sef još su ovdje. Ništa nije obrisano. Pokušaj ponovno ili ponovno pokreni uređaj. Ako ključevi i dalje nedostaju, ovdje se ništa ne može otvoriti, pa možeš odabrati da sve obrišeš i kreneš ispočetka.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Upotrijebi najmanje $count znakova. Nekoliko nasumičnih riječi dobar je izbor.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Jača je s $count ili više znakova. Nekoliko nasumičnih riječi dobar je izbor. Ipak je možeš upotrijebiti.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Telefon osobe $name prikazuje novi broj tek kad otvori jednu od tvojih novih poruka. Usporedi tada; do tada bi se brojevi razlikovali.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Nije moguće pročitati kako je ovaj razgovor zaštićen, pa se sada ne može označiti kao provjeren. Vrati se i ponovno otvori ovaj zaslon.';

  @override
  String get replyDowngraded =>
      'Ovaj odgovor nije zaštićena vrsta koju je tvoja pozivnica tražila. Možda je netko između vas. Ne koristi ga; napravi novu pozivnicu, najbolje uživo.';

  @override
  String get openErrorDowngradedTitle =>
      'Nije zaštićeni odgovor koji je tvoja pozivnica tražila';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Možda je netko između vas. Ne koristi ga. Ako nisi siguran u vezi s osobom $name, usporedite brojeve, najbolje uživo.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Možda je prestaro, već otvoreno na ovom mobitelu ili je za nekog drugog.';

  @override
  String get historyNotSavedYet =>
      'Sada se nije moglo dodati u povijest. Čuva se na sigurnom i dodat će se kad sljedeći put otključaš.';

  @override
  String get openErrorKeptTitle => 'Još nije otvoreno';

  @override
  String get fileKeptInHistory =>
      'Čuva se na sigurnom. Otvori je iz povijesti s tom osobom.';

  @override
  String get eraseFailed =>
      'Brisanje svega nije uspjelo. Da počneš ispočetka, obriši pohranu aplikacije Fuzzzy Ink u postavkama uređaja ili izbriši aplikaciju pa je ponovno instaliraj.';

  @override
  String get lockTextTooLong =>
      'Ovaj je tekst predug da bi se zaključao kao poruka. Skrati ga ili ga spremi kao datoteku i zaključaj datoteku.';

  @override
  String get openErrorTooLongLine =>
      'Ovaj je tekst duži nego što zaključana poruka može biti. Ako si kopirao više od poruke, kopiraj samo poruku. Ako je to doista jedna duga poruka, zamoli pošiljatelja da tekst spremi kao datoteku i zaključa tu datoteku.';

  @override
  String get historyTooLargeToKeep =>
      'Ova je poruka bila prevelika da bi se spremila u povijest.';

  @override
  String dropForName(String name) {
    return 'Da ih zaključaš za osobu $name ili otvoriš.';
  }

  @override
  String get dropUnreadable =>
      'Nije moguće pročitati ono što je ispušteno. Najprije to spremi na ovo računalo, pa ispusti ovdje.';

  @override
  String get filesTitle => 'Tvoje datoteke';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datoteka za zaključavanje',
      few: '$count datoteke za zaključavanje',
      one: '$count datoteka za zaključavanje',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datoteka za otvaranje',
      few: '$count datoteke za otvaranje',
      one: '$count datoteka za otvaranje',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Ovo se ne može koristiti';

  @override
  String get filesNotOpened => 'Nije otvoreno';

  @override
  String get filesNotLocked => 'Nije zaključano';

  @override
  String get filesAdd => 'Dodaj datoteke';

  @override
  String filesRemove(String file) {
    return 'Ukloni $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datoteka već je bilo na popisu.',
      few: '$count datoteke već su bile na popisu.',
      one: '$count datoteka već je bila na popisu.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Najprije zaključaj ili otvori ostale datoteke, ili ih ukloni.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Možeš zaključavati za osobu $name kad budete povezani.';
  }

  @override
  String fileFromOther(String name) {
    return 'Šalje $name, pa to ide u povijest s osobom $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Poruka od osobe $name';
  }

  @override
  String get fileInvite => 'Pozivnica';

  @override
  String fileReplyFor(String name) {
    return 'Potvrda tvoje pozivnice za osobu $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Postoje dvije različite potvrde tvoje pozivnice za osobu $name, pa ju je možda prihvatio netko drugi. Pitaj osobu $name koja je njezina i ukloni drugu.';
  }

  @override
  String get fileIsFolder => 'Ovo je mapa. Dodaj datoteke koje su u njoj.';

  @override
  String get fileMissing => 'Više je nema. Možda je premještena ili izbrisana.';

  @override
  String get fileOnlyNamedLocked =>
      'Završava na .fuzz, ali je Fuzzzy Ink nije zaključao.';

  @override
  String get fileStopped => 'Zaustavljeno prije otvaranja.';

  @override
  String get fileNotLocked =>
      'Ovu nije bilo moguće zaključati. Pokušaj ponovno.';

  @override
  String get fileRead => 'Pročitaj';

  @override
  String fileOpenNamed(String file) {
    return 'Otvori $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Spremi $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Datoteka $position od $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datoteka je za otvaranje, a ne za zaključavanje',
      few: '$count datoteke su za otvaranje, a ne za zaključavanje',
      one: '$count datoteka je za otvaranje, a ne za zaključavanje',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Ipak zaključaj';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datoteka zaključano za osobu $name',
      few: '$count datoteke zaključane za osobu $name',
      one: '$count datoteka zaključana za osobu $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datoteka zaključano lozinkom',
      few: '$count datoteke zaključane lozinkom',
      one: '$count datoteka zaključana lozinkom',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Ništa nije zaključano';

  @override
  String lockedOpenTogether(String name) {
    return 'Zamoli osobu $name da ih otvori sve zajedno ili najprije najstarije. Tko najprije otvori najnovije, više ne može otvoriti najstarije.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Podijeli $count zaključanih datoteka',
      few: 'Podijeli $count zaključane datoteke',
      one: 'Podijeli $count zaključanu datoteku',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Pošalji kao datoteke';

  @override
  String get shareSendFilesHint => 'Sve zajedno';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Za $count datoteka potrebna je lozinka',
      few: 'Za $count datoteke potrebna je lozinka',
      one: 'Za $count datoteku potrebna je lozinka',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Time su neke datoteke otvorene. Za $count datoteka potrebna je druga lozinka.',
      few:
          'Time su neke datoteke otvorene. Za $count datoteke potrebna je druga lozinka.',
      one:
          'Time su otvorene ostale datoteke. Za $count datoteku potrebna je druga lozinka.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Još nije otvoreno. Najprije se mora otvoriti starija poruka ili datoteka od osobe $name.';
  }

  @override
  String get openOlderTitle => 'Nedostaje nešto starije';

  @override
  String openOlderMissing(String name) {
    return 'Starije stvari od osobe $name nisu ovdje. Ako ti je poslano još nešto, najprije otvori to: nakon ovoga možda se više neće moći otvoriti.';
  }

  @override
  String get openAnyway => 'Ipak otvori';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Neke datoteke imale su isto ime, pa $count datoteka nije stiglo. Ponovno ih odaberi, pojedinačno.',
      few:
          'Neke datoteke imale su isto ime, pa $count datoteke nisu stigle. Ponovno ih odaberi, pojedinačno.',
      one:
          'Neke datoteke imale su isto ime, pa $count datoteka nije stigla. Ponovno odaberi što nedostaje, pojedinačno.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Aplikacija se zaključala prije nego što je $count datoteka dovršeno. Odaberi ih ponovno.',
      few:
          'Aplikacija se zaključala prije nego što su $count datoteke dovršene. Odaberi ih ponovno.',
      one:
          'Aplikacija se zaključala prije nego što je $count datoteka dovršena. Odaberi ponovno.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Sada ih pošalji.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Samo $name ih može otvoriti, svaku jednom.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Samo $name ih može otvoriti.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Zaključavanje za osobu $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Otvaranje datoteka koje šalje $name';
  }

  @override
  String get queueLockingWithPassword => 'Zaključavanje lozinkom';

  @override
  String get queueOpeningWithPassword => 'Otvaranje lozinkom';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'još $count',
      few: 'još $count',
      one: 'još $count',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Na čekanju';

  @override
  String get queueGoesOn =>
      'Možeš napustiti ovu stranicu. Datoteke se i dalje obrađuju.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datoteka zaključano',
      few: '$count datoteke zaključane',
      one: '$count datoteka zaključana',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datoteka otvoreno',
      few: '$count datoteke otvorene',
      one: '$count datoteka otvorena',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nije dovršeno',
      few: '$count nisu dovršene',
      one: '$count nije dovršena',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Očisti ove rezultate';

  @override
  String get queueStoppedBeforeLock => 'Zaustavljeno prije zaključavanja.';

  @override
  String get queueTakeOffTitle => 'Ukloniti s popisa?';

  @override
  String queueTakeOffLine(String name) {
    return 'Još toga od osobe $name čeka na otvaranje. Nakon toga ovo, ili nešto starije čega ovdje nema, možda se više neće moći otvoriti.';
  }

  @override
  String get queueKeepOnList => 'Zadrži';

  @override
  String get queueTakeOff => 'Ukloni';
}
