// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bosnian (`bs`).
class FuzzzyInkLocalizationsBs extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsBs([String locale = 'bs']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Nazad';

  @override
  String get failedToCreateChat => 'Osoba nije dodana. Pokušajte ponovo.';

  @override
  String get failedToReadAcceptance => 'Prihvatanje nije moguće pročitati.';

  @override
  String get deleteChat => 'Ukloni osobu';

  @override
  String get cancel => 'Otkaži';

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
  String get failedToGetAcceptance => 'Prihvatanje nije moguće preuzeti.';

  @override
  String get errorPickingFiles => 'Greška pri odabiru fajlova.';

  @override
  String get loading => 'Učitavanje';

  @override
  String get failedToProcessFiles => 'Obrada fajlova nije uspjela';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Već imate nekoga s ovim imenom.';

  @override
  String get open => 'Otvori';

  @override
  String get dropFilesHere => 'Ispustite fajlove ovdje';

  @override
  String get basicEncryption => 'Osnovno šifriranje';

  @override
  String get customKey => 'Vlastiti ključ';

  @override
  String get enterYourSecretKey => 'Unesite svoj tajni ključ';

  @override
  String get textToEncryptDecrypt => 'Tekst za šifriranje ili dešifriranje';

  @override
  String get encryptText => 'Šifriraj tekst';

  @override
  String get decryptText => 'Dešifriraj tekst';

  @override
  String get result => 'Rezultat';

  @override
  String get processSelectedFiles => 'Obradi odabrane fajlove';

  @override
  String get pleaseEnterAKey => 'Unesite ključ';

  @override
  String get pleaseSelectFilesToProcess => 'Odaberite fajlove za obradu';

  @override
  String get anUnknownErrorOccurred => 'Došlo je do nepoznate greške';

  @override
  String get textAndKeyCannotBeEmpty => 'Tekst i ključ ne mogu biti prazni';

  @override
  String get encryptionFailed => 'Šifriranje nije uspjelo';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Šifrirani tekst i ključ ne mogu biti prazni';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Dešifriranje nije uspjelo. Provjerite ključ ili šifrirani tekst.';

  @override
  String get next => 'Dalje';

  @override
  String get settings => 'Postavke';

  @override
  String get invalidLink => 'Ovaj link je nevažeći ili oštećen.';

  @override
  String get alreadyConnected => 'Već ste povezani!';

  @override
  String get cantAcceptOwnInvitation =>
      'Ne možete prihvatiti vlastitu pozivnicu.';

  @override
  String get chatNotFoundForAcceptance =>
      'Ovo prihvatanje ne odgovara nijednoj pozivnici koju ste poslali.';

  @override
  String get failedToProcessAcceptance =>
      'Ovaj link prihvatanja nije moguće pročitati.';

  @override
  String get vaultUntitled => 'Bez naslova';

  @override
  String get vaultSave => 'Sačuvaj';

  @override
  String get vaultPasswords => 'Lozinke';

  @override
  String get vaultNotes => 'Bilješke';

  @override
  String get vaultFiles => 'Fajlovi';

  @override
  String get vaultFileLabel => 'Fajl';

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
      'Zaboravili ste lozinku? Vaši podaci su šifrirani i ne mogu se vratiti.';

  @override
  String get unknownError => 'Nepoznata greška';

  @override
  String get keyStrengthWeak => 'Slaba (prekratka)';

  @override
  String get keyStrengthModerate => 'Srednja (dodajte brojeve ili slova)';

  @override
  String get keyStrengthStrong => 'Jaka';

  @override
  String get keyStrengthGood => 'Dobra';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Obrada: $fileName -> $progress%';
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
      'Test brzine zaključavanja fajlova (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Zaključava i otvara testni fajl od 64 MiB i prikazuje MB/s';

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
      'Lozinka je preslaba. Koristite dužu, sa slovima, brojevima i simbolima.';

  @override
  String get accessPasswordFirst => 'Prvo upišite lozinku.';

  @override
  String get biometricNotStrongEnough =>
      'Otisak prsta ili otključavanje licem na ovom uređaju nije dovoljno sigurno da zaštiti vašu lozinku. Nastavite otključavati lozinkom.';

  @override
  String get biometricNotTurnedOn => 'Brzo otključavanje nije uključeno.';

  @override
  String get vaultBiometricInvalidated =>
      'Vaš otisak prsta ili lice se promijenilo, pa je brzo otključavanje isključeno. Ponovo ga uključite u Postavkama.';

  @override
  String get invitationAlreadyUsed => 'Ova pozivnica je već iskorištena.';

  @override
  String get invalidInvitation => 'Ova pozivnica nije važeća ili je oštećena.';

  @override
  String get invalidAcceptance =>
      'Ovo prihvatanje nije važeće ili je oštećeno.';

  @override
  String get wrongChatBlob => 'Ovo pripada drugoj osobi.';

  @override
  String get corruptBlob => 'Ovo nije važeća zaključana poruka.';

  @override
  String get safetyNumberTitle => 'Sigurnosni broj';

  @override
  String safetyNumberVersion(int version) {
    return 'Verzija $version. Ako druga osoba vidi drugu verziju ili nijednu, ažurirajte obje aplikacije prije poređenja.';
  }

  @override
  String get wrongPasswordFile =>
      'Pogrešna lozinka — ovaj fajl se njom ne otvara.';

  @override
  String get fileStillArriving =>
      'Ovaj fajl se još zapisuje — sačekajte da u potpunosti stigne, pa pokušajte ponovo.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Ovaj fajl se ne može otvoriti; zamolite pošiljaoca da ga pošalje ponovo.';

  @override
  String get basicsWrongPassword =>
      'Pogrešan ključ — ovaj tekst se njim ne otvara.';

  @override
  String get forwardSecrecyTitle => 'Otvara se jednom, na ovom uređaju';

  @override
  String get forwardSecrecyNotice =>
      'Svaka zaključana poruka može se otvoriti jednom, samo na ovom uređaju. Vaša historija ostaje u aplikaciji — izvezite arhivu da napravite rezervnu kopiju. Novi uređaj ne može pročitati stare poruke.';

  @override
  String get aboutEncryptionTitle => 'O šifriranju';

  @override
  String get aboutEncryptionHistoryTitle => 'Vaša historija na ovom uređaju';

  @override
  String get aboutEncryptionBodyHistory =>
      'Svaki tekst koji zaključate ili otvorite čuva se u aplikaciji, zapečaćen za svaku osobu ključem koji ima samo ovaj uređaj. Vaša glavna lozinka štiti svaki ključ: bez nje ili bez ključa za oporavak ništa što se ovdje čuva ne može se otvoriti. Moj sef se otvara glavnom lozinkom ili vlastitom lozinkom; kada mu date vlastitu lozinku, dobija i novi ključ i novi ključ za oporavak. Fajlovi se čuvaju na isti način: aplikacija čuva samo zapečaćeni fajl i otključava ga samo dok ga otvarate, čuvate ili dijelite. Fajl koji sačuvate ili podijelite je vaš — izlazi iz aplikacije kao običan fajl, pa ga štitite kao i svaki drugi fajl. Aplikacija se sama zaključava nakon vremena neaktivnosti koje odaberete, kao i kada je neko vrijeme u pozadini. Ako uključite otključavanje otiskom prsta ili licem, vaša lozinka se čuva na ovom uređaju kako bi je otisak prsta ili lice mogli otključati.';

  @override
  String get aboutEncryptionWindowTitle => 'Otvarajte redom';

  @override
  String get aboutEncryptionBodyWindow =>
      'Aplikacija čuva ključeve za preskočene poruke, ali ne neograničeno. Poruka koja je više od 63 poruke iza najnovije koju ste već otvorili od te osobe više se ne može otvoriti — aplikacija kaže da je prestara — a odjednom se čuva najviše 40 preskočenih poruka. Ni vlastite poslane poruke ne možete otvoriti; zato aplikacija čuva ono što ste poslali.';

  @override
  String get aboutEncryptionLinksTitle => 'Linkovi poruka';

  @override
  String get aboutEncryptionBodyLinks =>
      'Link nosi samo zaključanu poruku, iza znaka # — dijela koji preglednik nikada ne šalje nijednom serveru. Link nikada ništa ne otvara sam: aplikacija pokazuje od koga je i otvara ga tek kada dodirnete Otvori. Link prihvatanja vas povezuje tek kada dodirnete Poveži.';

  @override
  String get aboutEncryptionErrorsTitle => 'Šta znače greške';

  @override
  String get aboutEncryptionBodyErrors =>
      '„Već otvoreno“: ova poruka je već otvorena na ovom uređaju ili njen jednokratni ključ više ne postoji — preskočeno je više od 40 poruka prije nje ili je razgovor od tada odmakao nekoliko krugova — pa se ovdje više nikada ne može pročitati. „Nije važeća zaključana poruka“: oštećena je, nepotpuna ili pripada drugoj osobi — aplikacija ne može razlikovati ove slučajeve. „Prestaro“: više je od 63 poruke iza najnovije koju ste već otvorili od te osobe. „Pogrešan ključ“ / „Pogrešna lozinka“ (Osnove): ključ ili lozinka se ne poklapa, ili je tekst ili fajl oštećen — ni ovo aplikacija ne može razlikovati. Kod fajlova, prijem koji ne uspije ili se otkaže nakon što je počeo već je iskoristio jednokratni ključ fajla: zamolite pošiljaoca da ponovo pošalje fajl.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Svaka osoba s kojom se povežete ima četiri sigurnosne slike i sigurnosni broj od 60 cifara, oboje izračunato iz ključeva identiteta oba uređaja. Izgovorite slike jedno drugom u pozivu ili uporedite broj glasom ili uživo: ako se poklapaju, niko nije bio u sredini kada ste se povezali. Osoba koja je prihvatila pozivnicu vidi slike nakon prve poruke od osobe koja ju je poslala. „Provjereno“ je vaša vlastita bilješka da ste to uradili — aplikacija to ne može provjeriti umjesto vas.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Ispod haube';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Poruke koriste Olm double ratchet (vodozemac, nezavisno revidiran) — novi ključ za svaku poruku, zbog čega se zaključana poruka može iskoristiti samo jednom. Fajlovi se zapečaćuju algoritmom XChaCha20-Poly1305 u dijelovima; oštećen fajl se odbija i ništa ne ostaje na disku. Lozinke prolaze kroz Argon2id. Vaši tajni ključevi su u nativnom jezgru aplikacije i nikada se nikamo ne šalju. Nema web verzije: jezgro je nativni kod.';

  @override
  String get alreadyReceived =>
      'Ovaj fajl je već primljen na ovom uređaju — ne može se otvoriti drugi put.';

  @override
  String get fileTooOld =>
      'Ovaj fajl je prestar za otvaranje — mnogo novijih poruka je otvoreno prije njega.';

  @override
  String get fileCorrupt =>
      'Ovo nije važeći zaključani fajl — oštećen je, nepotpun ili od druge osobe.';

  @override
  String get fileCancelled =>
      'Prijem je otkazan — ovaj fajl se sada ne može otvoriti na ovom uređaju; zamolite pošiljaoca da ga pošalje ponovo.';

  @override
  String get exportChatArchiveFailed =>
      'Historiju nije moguće sačuvati kao fajl.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Još nema historije za čuvanje.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Prvo otključajte Fuzzzy Ink — vaša historija se ne može pročitati dok je zaključana.';

  @override
  String get couldNotOpenFile => 'Fajl nije moguće otvoriti.';

  @override
  String get privacyPolicy => 'Pravila privatnosti';

  @override
  String get termsOfUse => 'Uslovi korištenja';

  @override
  String get support => 'Podrška';

  @override
  String get dataDeletion => 'Brisanje vaših podataka';

  @override
  String get couldNotOpenLink => 'Link nije moguće otvoriti.';

  @override
  String get biometricUnlockChats =>
      'Potvrdite da ste to vi da otključate Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Potvrdite da ste to vi da otvorite Moj sef';

  @override
  String get biometricUnlockVaultTitle => 'Otvori Moj sef';

  @override
  String get biometricSavePassword =>
      'Potvrdite da ste to vi da uključite brzo otključavanje';

  @override
  String get vaultMoveUnfinishedTitle => 'Moj sef nije premješten';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Moj sef nije bilo moguće premjestiti na njegovo zaštićeno mjesto u aplikaciji. Ništa nije izbrisano. Zatvorite i ponovo otvorite aplikaciju da pokušate opet.';

  @override
  String get copyRefused => 'Može se kopirati samo zapečaćeni tekst.';

  @override
  String get vaultCopyPassword => 'Kopiraj lozinku';

  @override
  String get saveFile => 'Sačuvaj';

  @override
  String get fileSaved => 'Sačuvano.';

  @override
  String get couldNotSaveFile => 'Fajl nije moguće sačuvati.';

  @override
  String get unfuzzingFile => 'Otvaranje…';

  @override
  String get fileNoPreview =>
      'Ovaj fajl se ne može prikazati u aplikaciji. Sačuvajte ga da ga otvorite drugom aplikacijom.';

  @override
  String get basicsFuzzedFilesTitle => 'Zaključani fajlovi u aplikaciji';

  @override
  String get masterPassword => 'Glavna lozinka';

  @override
  String get masterPasswordPreviousData =>
      'Ova verzija koristi glavnu lozinku. Osobe, historija i Moj sef iz ranije testne verzije ne mogu se njom otvoriti, pa će biti uklonjeni. Fajlovi koje ste sačuvali ostaju gdje jesu.';

  @override
  String get accessSetupInterrupted =>
      'Postavljanje prošli put nije završeno. Ključ za oporavak koji ste tada vidjeli neće raditi. Dobit ćete novi.';

  @override
  String get masterPasswordFailed =>
      'Vaši ključevi nisu kreirani. Pokušajte ponovo.';

  @override
  String get recoveryKeyTitle => 'Ključ za oporavak';

  @override
  String get recoveryKeySaveFailed => 'Ključ za oporavak nije sačuvan.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Fuzzzy Ink ključ za oporavak\n\n$key\n\nAko zaboravite glavnu lozinku, ovim ključem možete postaviti novu. Čuvajte ga na sigurnom mjestu, dalje od uređaja. Bez lozinke ili ovog ključa za oporavak niko — ni mi — ne može vratiti vaše podatke.\n';
  }

  @override
  String get recoveryKeyField => 'Ključ za oporavak';

  @override
  String get recoveryKeyTypo =>
      'U ovom ključu za oporavak ima greška u kucanju. Provjerite svaku grupu od četiri znaka.';

  @override
  String get recoveryKeyWrong =>
      'Ovaj ključ za oporavak ne otvara ovu aplikaciju.';

  @override
  String get chatUnlockErase => 'Izbriši sve i počni ispočetka';

  @override
  String get eraseTitle => 'Izbrisati sve?';

  @override
  String get eraseMessage =>
      'Vaše osobe, historija, Moj sef i postavke zauvijek napuštaju ovaj uređaj. Nema poništavanja. Fajlovi koje ste sačuvali ostaju gdje jesu.';

  @override
  String get eraseConfirm => 'Izbriši sve';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink ne može pročitati sigurnu pohranu ključeva na ovom uređaju, pa ostaje zaključan. Pokušajte ponovo; ako se nastavi dešavati, ponovo pokrenite uređaj.';

  @override
  String get tryAgain => 'Pokušaj ponovo';

  @override
  String get appLockNow => 'Zaključaj Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'Postavka nije sačuvana.';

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
  String get homeOpenSubtitle => 'Ono što ste dobili';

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
      'Vaše osobe nije moguće učitati. Zatvorite i ponovo otvorite aplikaciju.';

  @override
  String get stepYouSendInvite => 'Vi šaljete pozivnicu';

  @override
  String get stepTheyReply => 'Druga osoba prihvata';

  @override
  String get stepInviteSent => 'Pozivnica poslana';

  @override
  String stepNameReplies(String name) {
    return '$name prihvata';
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
  String get addYouStart => 'Vi počinjete';

  @override
  String get addGotInvite => 'Imam pozivnicu';

  @override
  String get addTheyStarted => 'Druga osoba je počela';

  @override
  String get chipWaitingForReply => 'Čeka se prihvatanje';

  @override
  String get chipChecked => 'Provjereno';

  @override
  String get chipNotChecked => 'Nije provjereno';

  @override
  String get personRowWaitingLine => 'Onda možete zaključavati jedno za drugo';

  @override
  String waitNoteReply(String name) {
    return 'Kada $name prihvati, moći ćete zaključavati poruke jedno za drugo.';
  }

  @override
  String get waitNoteAnyWay =>
      'Pošaljite pozivnicu bilo kako, čak i javno. Ostaje sigurna.';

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
  String get infoNoResetTitle => 'Zašto nema resetovanja?';

  @override
  String get infoNoResetLine1 => 'Vaša lozinka nikada ne napušta ovaj telefon.';

  @override
  String get infoNoResetLine2 =>
      'Mi je ne vidimo, pa je niko ne može resetovati.';

  @override
  String get infoNoResetLine3 => 'Vaš ključ za oporavak je jedina rezerva.';

  @override
  String get infoRecoveryKeyTitle => 'Vaš ključ za oporavak';

  @override
  String get infoRecoveryKeyLine1 => 'Vaša rezerva ako zaboravite lozinku.';

  @override
  String get infoRecoveryKeyLine2 => 'Otvara Fuzzzy Ink, a i Moj sef.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Odštampajte ga ili sačuvajte van ovog telefona. Svako ko ima njega i vaš telefon može otvoriti sve.';

  @override
  String get infoOpensOnceTitle => 'Zašto samo jednom?';

  @override
  String get infoOpensOnceLine1 => 'Svaka zaključana stvar ima vlastiti ključ.';

  @override
  String get infoOpensOnceLine2 =>
      'Otvaranje troši ključ, na bilo kojem telefonu.';

  @override
  String get infoOpensOnceLine3 =>
      'Kopija ostaje u vašoj historiji, zaključana.';

  @override
  String get infoSafeAnywhereTitle => 'Sigurno za slanje bilo gdje';

  @override
  String get infoSafeAnywhereLine1 => 'Pozivnica ne može ništa otvoriti.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Samo prihvatanje druge osobe vas dvoje povezuje.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Zatim zajedno provjerite slike, da znate da je to ta osoba.';

  @override
  String get infoCheckNumbersTitle => 'Zašto provjeravati brojeve?';

  @override
  String get infoCheckNumbersLine1 =>
      'Svako ko je vidio vašu pozivnicu mogao ju je prihvatiti.';

  @override
  String get infoCheckNumbersLine2 =>
      'Isti brojevi na oba telefona: niko nije upao između.';

  @override
  String get infoFilesTitle => 'Gdje idu fajlovi?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink čuva samo zaključanu kopiju.';

  @override
  String get infoFilesLine2 => '„Otvori“ ga prikazuje ovdje. Ništa se ne čuva.';

  @override
  String get infoFilesLine3 =>
      '„Sačuvaj“ vam daje običnu kopiju. Od tada je na vama da je štitite.';

  @override
  String get infoNoCopyingTitle => 'Zašto nema kopiranja?';

  @override
  String get infoNoCopyingLine1 =>
      'Ono što otvorite ostaje u aplikaciji Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Može se kopirati samo zaključani tekst. Siguran je bilo gdje.';

  @override
  String get infoPasswordLockingTitle => 'Zaključavanje lozinkom';

  @override
  String get infoPasswordLockingLine1 =>
      'Svako ko ima lozinku može ga otvoriti.';

  @override
  String get infoPasswordLockingLine2 =>
      'Lozinku izgovorite. Nikada je ne šaljite uz zaključanu stvar.';

  @override
  String get infoSafePasswordTitle => 'Vlastita lozinka Mog sefa';

  @override
  String get infoSafePasswordLine1 => 'Još jedna lozinka za pamćenje.';

  @override
  String get infoSafePasswordLine2 =>
      'Zaboravili ste je? Vaš ključ za oporavak otvara i Moj sef.';

  @override
  String get tagNoCopyNoScreenshots => 'Bez kopiranja · bez snimaka ekrana';

  @override
  String get tagNoCopy => 'Bez kopiranja';

  @override
  String get lockWhoTitle => 'Za koga je?';

  @override
  String get lockWithPassword => 'Zaključaj lozinkom';

  @override
  String get lockNoInviteNeeded => 'Nije potrebna pozivnica';

  @override
  String get lockAddPersonFirst => 'Prvo dodajte osobu';

  @override
  String get orDivider => 'ili';

  @override
  String get openWhatYouGot => 'Otvorite ono što ste dobili';

  @override
  String get openPasteIt => 'Zalijepi';

  @override
  String get openPasteItHint => 'Zaključani tekst, pozivnica ili prihvatanje';

  @override
  String get openLinksTip =>
      'Linkovi i QR kodovi stižu ovdje. Ništa se ne otvara dok ne dodirnete Otvori.';

  @override
  String get openNothingToPaste =>
      'Nema ništa za lijepljenje. Prvo kopirajte zaključani tekst.';

  @override
  String get openLockedWithPassword => 'Zaključano lozinkom';

  @override
  String get lockStepWho => 'Ko';

  @override
  String get lockStepWhat => 'Šta';

  @override
  String lockForName(String name) {
    return 'Zaključaj za: $name';
  }

  @override
  String get lockKindMessage => 'Poruka';

  @override
  String get lockKindFile => 'Fajl';

  @override
  String get lockWriteMessageHint => 'Napišite poruku…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Samo $name to može otvoriti, jednom.';
  }

  @override
  String get lockChooseFile => 'Odaberi fajlove';

  @override
  String get lockDropHint => 'Ili ih ispustite ovdje na računaru';

  @override
  String get lockChangeFile => 'Promijeni';

  @override
  String get lockPasswordLabel => 'Lozinka za ovo';

  @override
  String get lockSayPassword => 'Lozinku izgovorite. Ne šaljite je.';

  @override
  String get lockAction => 'Zaključaj';

  @override
  String get lockWriteSomethingFirst => 'Prvo nešto napišite.';

  @override
  String get lockChooseFileFirst => 'Prvo odaberite fajl.';

  @override
  String get lockPasswordNotGood => 'Mora biti barem Dobra.';

  @override
  String get lockFailed => 'Zaključavanje nije uspjelo. Pokušajte ponovo.';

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
  String get lockedNowSendIt => 'Sada to pošaljite.';

  @override
  String get lockedSentToShareMenu => 'Poslano u meni za dijeljenje.';

  @override
  String get lockedShareAgain => 'Podijeli ponovo';

  @override
  String get lockedCopyText => 'Kopiraj zaključani tekst';

  @override
  String get lockedSaveFile => 'Sačuvaj zaključani fajl';

  @override
  String get flowDone => 'Gotovo';

  @override
  String get openChooseFile => 'Odaberi fajlove';

  @override
  String get openChooseFileHint => 'Jedan ili više .fuzz fajlova';

  @override
  String get openReading => 'Čitanje…';

  @override
  String openLinkTitle(String name) {
    return 'Otvoriti poruku od osobe $name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Otvoriti fajl od osobe $name?';
  }

  @override
  String get openLinkLine =>
      'Otvara se jednom, a zatim ostaje u vašoj zajedničkoj historiji.';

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
    return 'Povežite se samo ako je ovo prihvatanje stiglo od osobe $name.';
  }

  @override
  String get replyLinkConnect => 'Poveži';

  @override
  String get linkWaitsForSafe =>
      'Link čeka. Otvorit će se kada napustite ovu stavku sefa.';

  @override
  String get fileWaitsForSafe =>
      'Fajl čeka. Otvorit će se kada napustite ovu stavku sefa.';

  @override
  String openedFromName(String name) {
    return 'Od: $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Upravo sada · sačuvano u historiji: $name';
  }

  @override
  String get openedWithPassword => 'Otvoreno lozinkom';

  @override
  String get openedNotKept => 'Upravo sada · nije sačuvano';

  @override
  String openedInHistoryNow(String name) {
    return 'Sada je u historiji: $name.';
  }

  @override
  String get openedSaveTip => '„Sačuvaj“ vam daje običnu kopiju. Onda je vaša.';

  @override
  String get openPasswordTitle => 'Koja je lozinka?';

  @override
  String get openPasswordLabel => 'Lozinka';

  @override
  String get openPasswordWrong =>
      'To ga ne otvara. Provjerite i pokušajte ponovo.';

  @override
  String get openErrorAlreadyTitle => 'Već otvoreno';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Svaka zaključana stvar se otvara jednom. Nalazi se u historiji: $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Nije od vaših osoba';

  @override
  String get openErrorNotYoursLine => 'Prvo zatražite pozivnicu od te osobe.';

  @override
  String get openErrorDamagedTitle => 'Ovo se ne može otvoriti';

  @override
  String get openErrorDamagedLine =>
      'Možda je odsječeno, prestaro ili za nekog drugog. Zamolite da to ponovo zaključaju.';

  @override
  String get openErrorOldTitle => 'Prestaro za otvaranje';

  @override
  String openErrorOldLine(String name) {
    return 'Zamolite osobu $name da to ponovo zaključa.';
  }

  @override
  String get openErrorNewerTitle => 'Potreban je noviji Fuzzzy Ink';

  @override
  String get openErrorNewerLine =>
      'Ažurirajte aplikaciju, pa pokušajte ponovo.';

  @override
  String get openErrorOwnTitle => 'To je vaša vlastita pozivnica';

  @override
  String get openErrorOwnLine => 'Pošaljite je drugoj osobi.';

  @override
  String get openErrorConnectedTitle => 'Već ste povezani';

  @override
  String openErrorConnectedLine(String name) {
    return 'Vi i $name ste već povezani.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Ovo nije iz aplikacije Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Otvorite zaključani tekst, pozivnicu ili prihvatanje.';

  @override
  String get openErrorArrivingTitle => 'Još stiže';

  @override
  String get openErrorArrivingLine =>
      'Sačekajte da fajl u potpunosti stigne, pa pokušajte ponovo.';

  @override
  String get openErrorResendTitle => 'Ovaj fajl se nije otvorio';

  @override
  String get openErrorResendLine =>
      'Sada se ne može otvoriti na ovom telefonu. Zamolite da vam ga pošalju ponovo.';

  @override
  String openErrorGoToName(String name) {
    return 'Idi na: $name';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Otvaranje nije uspjelo. Pokušajte ponovo.';

  @override
  String get shareTitleInvite => 'Podijeli pozivnicu';

  @override
  String get shareTitleReply => 'Podijeli prihvatanje';

  @override
  String get shareTitleMessage => 'Podijeli zaključanu poruku';

  @override
  String get shareTitleFile => 'Podijeli zaključani fajl';

  @override
  String get shareLineInvite => 'Bilo kako. Čak i javno.';

  @override
  String get shareLineReply => 'Kako god želite.';

  @override
  String shareLineForName(String name) {
    return 'Samo $name to može otvoriti.';
  }

  @override
  String get shareLinePassword => 'Potrebna im je lozinka.';

  @override
  String get shareSendLink => 'Pošalji link';

  @override
  String get shareSendLinkHint => 'Otvara se u aplikaciji';

  @override
  String get shareShowQr => 'Prikaži QR kod';

  @override
  String get shareShowQrHint => 'Oni ga skeniraju';

  @override
  String get shareSendFile => 'Pošalji kao fajl';

  @override
  String get shareSendFileHint => 'Mali fajl';

  @override
  String get shareCopyText => 'Kopiraj kao tekst';

  @override
  String get shareCopyTextHint => 'Ostaje zaključano bilo gdje';

  @override
  String get shareCopiedStaysLocked => 'Kopirano. Ostaje zaključano.';

  @override
  String get qrLabelInvite => 'Vaša pozivnica';

  @override
  String get qrLabelReply => 'Vaše prihvatanje';

  @override
  String get qrLabelMessage => 'Zaključana poruka';

  @override
  String qrLetNameScan(String name) {
    return 'Neka $name ovo skenira.';
  }

  @override
  String get qrLetThemScan => 'Neka ovo skeniraju.';

  @override
  String get qrSafeToShowAnyone =>
      'Sigurno za pokazivanje bilo kome. Samo prihvatanje druge osobe vas povezuje.';

  @override
  String get qrOnlyRightPerson => 'Pokažite samo pravoj osobi.';

  @override
  String get historyYouLockedMessage => 'Zaključali ste poruku';

  @override
  String get historyYouOpenedMessage => 'Otvorili ste poruku';

  @override
  String historyYouLockedFile(String file) {
    return 'Zaključali ste: $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Otvorili ste: $file';
  }

  @override
  String get historyTapToRead => 'dodirnite za čitanje';

  @override
  String get historyTapToSee => 'dodirnite za prikaz';

  @override
  String get fileCardLocked => 'Zaključano';

  @override
  String get fileCardKeptInSafe => 'Čuva se zaključano u Mom sefu';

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
    return 'Sačekajte $time';
  }

  @override
  String get settingsLookAndLanguage => 'Izgled i jezik';

  @override
  String get settingsLook => 'Izgled';

  @override
  String get settingsLanguage => 'Jezik';

  @override
  String get lookLikeMyPhone => 'Kao na telefonu';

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
      'Mali likovi čuvaju vaš sef i brave. Samo iz zabave.';

  @override
  String get fuzzzyCastOn =>
      'Fuzzzy Cast je uključen. Vaši čuvari su na straži.';

  @override
  String get softSounds => 'Tihi zvukovi';

  @override
  String get safeLockedTitle => 'Moj sef je zaključan';

  @override
  String get safeLockButton => 'Zaključaj Moj sef';

  @override
  String get safeOpensWithMaster => 'Otvara se vašom glavnom lozinkom.';

  @override
  String get safeOpensWithOwn => 'Otvara se lozinkom sefa.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Otvori pomoću Face ID',
        'touchId': 'Otvori pomoću Touch ID',
        'fingerprint': 'Otvori otiskom prsta',
        'face': 'Otvori otključavanjem licem',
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
  String get safeWrongPassword => 'Nije tačno. Pokušajte ponovo.';

  @override
  String get safeTooManyTries => 'Previše pokušaja.';

  @override
  String get safeCouldNotOpen =>
      'Moj sef nije moguće otvoriti. Pokušajte ponovo.';

  @override
  String get safeRecoveryTitle => 'Unesite ključ za oporavak';

  @override
  String get safeRecoveryLine => 'Razmaci i velika slova nisu bitni.';

  @override
  String get safeRecoveryNoKey =>
      'Nemate ključ? Onda ga ništa ne može otvoriti.';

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
  String get safeEmptyLine => 'Dodirnite Dodaj.';

  @override
  String get safeNothingFound => 'Ništa nije pronađeno';

  @override
  String get safeTryAnotherWord => 'Pokušajte s drugom riječi.';

  @override
  String get safeLoadError =>
      'Moj sef nije moguće učitati. Zaključajte ga i ponovo otvorite.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Sam se zaključava nakon $minutes min odsutnosti';
  }

  @override
  String get safeAdd => 'Dodaj';

  @override
  String get safeAddTitle => 'Dodaj u Moj sef';

  @override
  String get safeUsername => 'Korisničko ime ili e-mail';

  @override
  String get safeWebsite => 'Web stranica';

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
    return 'Kopirane lozinke se brišu nakon $seconds s.';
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
  String get safeSaveTip => '„Sačuvaj“ vam daje običnu kopiju. Onda je vaša.';

  @override
  String get safeMoveToGroup => 'Premjesti u grupu';

  @override
  String safeDeleteTitle(String title) {
    return 'Izbrisati „$title“?';
  }

  @override
  String get safeDeleteLine => 'Zauvijek napušta Moj sef. Nema poništavanja.';

  @override
  String get safeDeleted => 'Izbrisano iz Mog sefa.';

  @override
  String safeMovedTo(String group) {
    return 'Premješteno u grupu: $group.';
  }

  @override
  String get safeMovedOut => 'Uklonjeno iz grupe.';

  @override
  String get safeSaved => 'Sačuvano u Mom sefu.';

  @override
  String get safeItemLoadFailed =>
      'Ovo nije moguće otvoriti. Pokušajte ponovo.';

  @override
  String get safeSaveFailed => 'Čuvanje nije uspjelo. Pokušajte ponovo.';

  @override
  String get safeGroupName => 'Naziv grupe';

  @override
  String get safeGroupHint => 'npr. Porodica';

  @override
  String get safeAddGroup => 'Dodaj grupu';

  @override
  String get safeNewPasswordTitle => 'Nova lozinka';

  @override
  String get safeNewNoteTitle => 'Nova bilješka';

  @override
  String get safeNewFileTitle => 'Novi fajl';

  @override
  String get safeTitle => 'Naslov';

  @override
  String get safeTitleHintPassword => 'npr. Aplikacija banke';

  @override
  String get safeTitleHintNote => 'npr. Broj pasoša';

  @override
  String get safeTitleHintFile => 'npr. Osiguranje kuće';

  @override
  String get safeOptional => 'nije obavezno';

  @override
  String get safeNoteHint => 'Bilo šta što treba čuvati';

  @override
  String get safeChooseFile => 'Odaberi fajl';

  @override
  String get safeOriginalStays => 'Vaš original ostaje gdje jeste.';

  @override
  String get safeChangeFile => 'Promijeni';

  @override
  String get safeChooseFileFirst => 'Prvo odaberite fajl.';

  @override
  String get accessWelcomeLine => 'Zaključajte. Samo oni to mogu otvoriti.';

  @override
  String get accessWelcomeTag => 'Bez računa · ništa ne ide na internet';

  @override
  String get accessStart => 'Počni';

  @override
  String get accessHowItWorks => 'Kako radi';

  @override
  String get accessHowAddPerson => 'Dodajte osobu';

  @override
  String get accessHowLockForThem => 'Zaključajte za tu osobu';

  @override
  String get accessHowTheyOpenOnce => 'Osoba to otvori, jednom';

  @override
  String get accessWhyOnce => 'Zašto jednom?';

  @override
  String get accessHowTip =>
      'Jedna glavna lozinka čuva sve. Sljedeće ćete je napraviti.';

  @override
  String get accessContinue => 'Nastavi';

  @override
  String get accessStepPassword => 'Lozinka';

  @override
  String get accessMakeMasterPassword => 'Napravite glavnu lozinku';

  @override
  String get accessTypeItAgain => 'Unesite je ponovo';

  @override
  String get accessNoResetBold => 'Nema resetovanja.';

  @override
  String get accessNoResetLine =>
      'Izgubite li nju i ključ za oporavak, sve je nestalo.';

  @override
  String get accessUnderstandNoAccess =>
      'Razumijem: bez lozinke i bez ključa nema pristupa.';

  @override
  String get accessPasswordsDontMatch => 'Još se ne poklapaju.';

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
  String get accessStrengthHintWeak => 'Produžite je.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Lako se pogađa. Nekoliko nasumičnih riječi je jače. Ipak je možete koristiti.';

  @override
  String get accessStrengthHintFair => 'Dodajte još nekoliko riječi.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Može biti jača. Dodajte još nekoliko riječi. Ipak je možete koristiti.';

  @override
  String get accessStrengthHintGood => 'Teško se pogađa.';

  @override
  String get accessStrengthHintStrong => 'Vrlo teško se pogađa.';

  @override
  String accessStrengthLabel(String level) {
    return 'Jačina lozinke: $level';
  }

  @override
  String get accessShowPassword => 'Prikaži lozinku';

  @override
  String get accessHidePassword => 'Sakrij lozinku';

  @override
  String get accessYourRecoveryKey => 'Vaš ključ za oporavak';

  @override
  String get accessRecoverySpare => 'Vaša rezerva, ako zaboravite lozinku.';

  @override
  String get accessPrint => 'Štampaj';

  @override
  String get accessSaveAsFile => 'Sačuvaj kao fajl';

  @override
  String get accessSaved => 'Sačuvano';

  @override
  String get accessKeepOffPhone =>
      'Čuvajte ga van ovog telefona. Svako ko ga ima može otvoriti sve.';

  @override
  String get accessKeptItSafe => 'Ključ je na sigurnom';

  @override
  String get accessSkipForNow => 'Preskoči zasad';

  @override
  String get accessSkipKeyTitle => 'Preskočiti ključ za oporavak?';

  @override
  String get accessSkipKeyMessage =>
      'Ako bez njega zaboravite lozinku, sve je izgubljeno. Možete ga napraviti kasnije u Postavkama.';

  @override
  String get accessSkipKeyKeep => 'Sačuvaj ga sada';

  @override
  String get accessSkipKeyAnyway => 'Ipak preskoči';

  @override
  String get accessPrintPreview => 'Pregled prije štampe';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · ključ za oporavak';

  @override
  String get accessPrintLine1 =>
      'Otvara Fuzzzy Ink i Moj sef ako zaboravite lozinku.';

  @override
  String get accessPrintLine2 =>
      'Svako ko ima ovaj ključ i vaš telefon može otvoriti sve. Čuvajte ga dalje od telefona.';

  @override
  String get accessPrintLine3 =>
      'Izgubite li lozinku i ovaj ključ, ništa se ne može vratiti.';

  @override
  String accessPrintMade(String date) {
    return 'Napravljeno $date. Novi ključ iz Postavki poništava ovaj.';
  }

  @override
  String get accessPrintHint =>
      'Otvorit će se meni za dijeljenje na telefonu. Tamo odaberite Štampaj, a ne Sačuvaj u Fotografije ili aplikaciju za oblak.';

  @override
  String get accessPrintHintIos =>
      'Odaberite štampač. Ključ ide direktno na njega, bez sačuvane kopije.';

  @override
  String get accessPrintHintMac =>
      'Otvorit će se prozor za štampanje. Odaberite svoj štampač, a ne Sačuvaj kao PDF.';

  @override
  String get accessPrintFailed =>
      'List za štampanje nije moguće napraviti. Pokušajte Sačuvaj kao fajl.';

  @override
  String get accessStepQuickUnlock => 'Brzo otključavanje';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Otključavati pomoću Face ID?',
        'touchId': 'Otključavati pomoću Touch ID?',
        'fingerprint': 'Otključavati otiskom prsta?',
        'face': 'Otključavati licem?',
        'other': 'Otključavati otiskom prsta ili licem?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Vaša lozinka uvijek radi i dalje.';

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
  String get accessReadyTitle => 'Spremni ste';

  @override
  String get accessAddFirstPerson => 'Dodajte prvu osobu';

  @override
  String get accessLookAround => 'Prvo razgledaj';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink je zaključan';

  @override
  String get accessWrongPassword => 'Nije tačno. Pokušajte ponovo.';

  @override
  String get accessTooManyTries => 'Previše pokušaja.';

  @override
  String get accessForgotPassword => 'Zaboravili ste lozinku?';

  @override
  String get accessLinkWaiting => 'Link čeka. Otključajte da ga otvorite.';

  @override
  String get accessFileWaiting => 'Fajl čeka. Otključajte da ga otvorite.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID se promijenio, pa je brzo otključavanje isključeno. Ponovo ga uključite u Postavkama.',
        'touchId':
            'Touch ID se promijenio, pa je brzo otključavanje isključeno. Ponovo ga uključite u Postavkama.',
        'fingerprint':
            'Vaši otisci prstiju su se promijenili, pa je brzo otključavanje isključeno. Ponovo ga uključite u Postavkama.',
        'face':
            'Vaše otključavanje licem se promijenilo, pa je brzo otključavanje isključeno. Ponovo ga uključite u Postavkama.',
        'other':
            'Vaš otisak prsta ili lice se promijenilo, pa je brzo otključavanje isključeno. Ponovo ga uključite u Postavkama.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Ažuriranje je isključilo brzo otključavanje radi veće sigurnosti. Ponovo ga uključite u Postavkama.';

  @override
  String get accessRecoveryKeyHeader => 'Ključ za oporavak';

  @override
  String get accessTypeRecoveryKey => 'Unesite ključ za oporavak';

  @override
  String get accessSpacesDontMatter => 'Razmaci i velika slova nisu bitni.';

  @override
  String get accessNoKeyNothing =>
      'Nemate ključ? Onda ga ništa ne može otvoriti.';

  @override
  String get accessKeyTooShort => 'Ključ za oporavak ima 8 grupa po 4 znaka.';

  @override
  String get accessKeyDoesntMatch =>
      'Taj ključ se ne poklapa. Provjerite svaku grupu.';

  @override
  String get accessNewMasterPassword => 'Nova glavna lozinka';

  @override
  String get accessKeyAccepted => 'Ključ je prihvaćen.';

  @override
  String get accessSaveNewPassword => 'Sačuvaj novu lozinku';

  @override
  String get accessNewPasswordSaved => 'Nova glavna lozinka je sačuvana.';

  @override
  String get accessSettingsKeepingSafe => 'Zaštita';

  @override
  String get accessChangeIt => 'Promijeni';

  @override
  String get accessMakeNewOne => 'Napravi novi';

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
  String get accessNotOnThisDevice => 'Nije na ovom uređaju';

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
  String get accessOpensWith => 'Način otvaranja';

  @override
  String get accessItsOwnPassword => 'Vlastita lozinka';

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
  String get accessHowFuzzzyInkWorks => 'Kako radi Fuzzzy Ink';

  @override
  String get accessPrivacyTermsSupport => 'Privatnost, uslovi i podrška';

  @override
  String get accessOpensYourBrowser => 'Otvara vaš preglednik';

  @override
  String get accessBrowserTip =>
      'Otvara vaš preglednik. Sama aplikacija nikada ne ide na internet.';

  @override
  String get accessDeveloper => 'Za programere';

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
  String get accessTurnOnBioLine => 'Unesite glavnu lozinku jednom.';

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
      'Unesite vlastitu lozinku Mog sefa jednom.';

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
  String get accessMySafePassword => 'Lozinka Mog sefa';

  @override
  String get accessChangeMasterPassword => 'Promijeni glavnu lozinku';

  @override
  String get accessCurrentPassword => 'Trenutna lozinka';

  @override
  String get accessNewPassword => 'Nova lozinka';

  @override
  String get accessRecoveryKeepsWorking =>
      'Vaš ključ za oporavak i dalje radi.';

  @override
  String get accessChangePassword => 'Promijeni lozinku';

  @override
  String get accessMasterPasswordChanged => 'Glavna lozinka je promijenjena.';

  @override
  String get accessMakeNewKey => 'Napravi novi ključ';

  @override
  String get accessOldKeyStops => 'Stari ključ prestaje raditi.';

  @override
  String get accessSafePasswordToo =>
      'Moj sef ima vlastitu lozinku. Unesite i nju, kako bi novi ključ otvarao Moj sef.';

  @override
  String get accessYourNewKey => 'Vaš novi ključ';

  @override
  String get accessNoPasswordNoKey => 'Bez lozinke i bez ključa nema pristupa.';

  @override
  String get accessNewKeyKept => 'Vaš novi ključ za oporavak je postavljen.';

  @override
  String get accessSafeOpensWith => 'Način otvaranja Mog sefa';

  @override
  String get accessSimplestRecommended => 'Najjednostavnije. Preporučeno.';

  @override
  String get accessOneMoreToRemember => 'Još jedna za pamćenje';

  @override
  String get accessSafePassword => 'Lozinka sefa';

  @override
  String get accessSaveSafePassword => 'Sačuvaj lozinku sefa';

  @override
  String get accessSafeHasOwnPassword => 'Moj sef sada ima vlastitu lozinku.';

  @override
  String get accessSafeGetsNewKey =>
      'Zatim dobijate novi ključ za oporavak. On otvara Moj sef, a stari ključ prestaje raditi.';

  @override
  String get accessUseMasterPassword => 'Koristi glavnu lozinku';

  @override
  String get accessSafeUsesMaster =>
      'Moj sef se ponovo otvara vašom glavnom lozinkom.';

  @override
  String get accessSafeNotMadeYet =>
      'Moj sef još nije napravljen. Otvorite ga jednom iz njegove kartice.';

  @override
  String get accessMasterPasswordToConfirm => 'Vaša glavna lozinka, za potvrdu';

  @override
  String get accessHowOnceTitle => 'Sve se otvara jednom';

  @override
  String get accessHowOnceBody =>
      'Otvaranje troši ključ. Kopija ostaje u vašoj historiji.';

  @override
  String get accessHowHistoryTitle => 'Historija ostaje na ovom telefonu';

  @override
  String get accessHowHistoryBody =>
      'Zaključana vašom glavnom lozinkom. Novi telefon je ne može pročitati. Sačuvajte historiju osobe kao fajl da imate kopiju.';

  @override
  String get accessHowOrderTitle => 'Otvarajte redom';

  @override
  String get accessHowOrderBody =>
      'Vrlo stara poruka može biti prestara za otvaranje. Tada zamolite da je ponovo zaključaju.';

  @override
  String get accessHowCheckTitle => 'Provjera osobe';

  @override
  String get accessHowCheckBody =>
      'Iste slike na oba telefona: niko nije upao između. „Provjereno“ je vaša vlastita bilješka.';

  @override
  String get accessHowLinksTitle => 'Linkovi';

  @override
  String get accessHowLinksBody =>
      'Ono što dolazi iza znaka # nikada ne stiže do naše web stranice.';

  @override
  String get accessHowFilesTitle => 'Fajlovi koje sačuvate';

  @override
  String get accessHowFilesBody =>
      'Aplikacija čuva samo zaključane fajlove. Sačuvanu kopiju štitite vi.';

  @override
  String get accessHowHoodTitle => 'Ispod haube';

  @override
  String get accessHowHoodBody =>
      'Poruke koriste Olm double ratchet (vodozemac, nezavisno revidiran): novi ključ za svaku poruku. Fajlovi se zapečaćuju algoritmom XChaCha20-Poly1305 u dijelovima. Lozinke prolaze kroz Argon2id. Ključevi su u nativnom jezgru aplikacije i nikada se nikamo ne šalju.';

  @override
  String get accessMoreAboutEncryption => 'Više o šifriranju';

  @override
  String personMoreFor(String name) {
    return 'Više za: $name';
  }

  @override
  String get personNotCheckedLead => 'Još nije provjereno.';

  @override
  String get personNotCheckedAction => 'Provjerite slike.';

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
      'Historija ostaje zaključana na ovom telefonu.';

  @override
  String get historyLoadError => 'Historiju nije moguće učitati.';

  @override
  String waitingCardTitle(String name) {
    return 'Čeka se prihvatanje: $name';
  }

  @override
  String get waitingShareInviteAgain => 'Ponovo podijeli pozivnicu';

  @override
  String get waitingGotReply => 'Imam prihvatanje';

  @override
  String get personMenuCheckNumbers => 'Provjeri slike';

  @override
  String get personMenuNotCheckedYet => 'Još nije provjereno';

  @override
  String get personMenuSendReplyAgain => 'Ponovo pošalji moje prihvatanje';

  @override
  String get personMenuSaveHistory => 'Sačuvaj historiju kao fajl';

  @override
  String get personMenuSaveHistoryHint => 'Zaključano lozinkom';

  @override
  String personMenuRemove(String name) {
    return 'Ukloni: $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Ukloniti osobu $name?';
  }

  @override
  String get removePersonBody =>
      'Historija i fajlovi ove osobe napuštaju ovaj telefon. Nema poništavanja.';

  @override
  String get removePersonConfirm => 'Ukloni';

  @override
  String removePersonDone(String name) {
    return 'Osoba $name je uklonjena.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Osobu $name nije moguće ukloniti. Pokušajte ponovo.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Sačuvaj historiju: $name';
  }

  @override
  String get exportHistoryLine => 'Jedan fajl, zaključan ovom lozinkom.';

  @override
  String get exportHistoryPassword => 'Lozinka za fajl';

  @override
  String get exportHistorySave => 'Sačuvaj fajl';

  @override
  String get exportHistorySaved => 'Historija je sačuvana kao fajl.';

  @override
  String itemForName(String name) {
    return 'Za: $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Zaključali ste ovo · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Otvoreno $day · $time';
  }

  @override
  String get itemShareAgain => 'Podijeli ponovo';

  @override
  String get itemCopyLocked => 'Kopiraj zaključano';

  @override
  String get itemOnlyLockedKept => 'Čuva se samo zaključana kopija.';

  @override
  String get itemSave => 'Sačuvaj';

  @override
  String get itemUnreadable =>
      'Ova poruka se ne može pročitati na ovom telefonu.';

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
  String get inviteOnlyYouSee => 'Vidite ga samo vi.';

  @override
  String get inviteMake => 'Napravi pozivnicu';

  @override
  String get inviteNameTaken => 'Već imate nekoga s ovim imenom.';

  @override
  String get inviteMakeFailed =>
      'Pozivnicu nije moguće napraviti. Pokušajte ponovo.';

  @override
  String inviteSendTo(String name) {
    return 'Pošaljite je osobi $name';
  }

  @override
  String get inviteDoneForNow => 'Gotovo zasad';

  @override
  String inviteGotNameReply(String name) {
    return 'Imam prihvatanje: $name';
  }

  @override
  String get inviteSharedLine => 'Poslano u meni za dijeljenje.';

  @override
  String get inviteConnecting => 'Povezivanje…';

  @override
  String get inviteLoadFailed =>
      'Pozivnicu nije moguće pročitati. Zatvorite je i ponovo otvorite.';

  @override
  String get replyOpenTitle => 'Otvori prihvatanje';

  @override
  String get pasteItHint => 'Kopirani tekst ili link';

  @override
  String get chooseFile => 'Odaberi fajl';

  @override
  String get chooseFileHint => 'Fajl koji vam je poslan';

  @override
  String get replyNothingToPaste =>
      'Nema ništa za lijepljenje. Prvo kopirajte prihvatanje.';

  @override
  String get inviteNothingToPaste =>
      'Nema ništa za lijepljenje. Prvo kopirajte pozivnicu.';

  @override
  String get notAReply => 'To nije prihvatanje. Provjerite šta ste zalijepili.';

  @override
  String get couldNotReadFile => 'Taj fajl nije moguće pročitati.';

  @override
  String get replyNotConnected =>
      'To prihvatanje vas nije povezalo. Zatražite ga ponovo.';

  @override
  String get gotStepOpen => 'Otvaranje';

  @override
  String get gotStepReply => 'Prihvatanje';

  @override
  String get gotOpenTitle => 'Otvori pozivnicu';

  @override
  String get gotInviteGood => 'Pozivnica je ispravna.';

  @override
  String get gotInviteOlderApp =>
      'Ova pozivnica je iz starije verzije aplikacije Fuzzzy Ink. Ovu osobu možete provjeriti samo pomoću cijelog broja.';

  @override
  String get gotWhoSent => 'Ko ju je poslao?';

  @override
  String get gotAccept => 'Prihvati';

  @override
  String get gotOwnInviteTitle => 'To je vaša vlastita pozivnica';

  @override
  String get gotOwnInviteLine => 'Pošaljite je drugoj osobi.';

  @override
  String get gotAlreadyTitle => 'Već ste povezani';

  @override
  String get gotAlreadyLine =>
      'Ova pozivnica je već otvorena na ovom telefonu.';

  @override
  String get gotDamagedTitle => 'Ovo se ne može otvoriti';

  @override
  String get gotDamagedLine =>
      'Možda je odsječeno ili je za nekog drugog. Zamolite da vam pošalju ponovo.';

  @override
  String get gotAcceptFailed =>
      'Pozivnicu nije moguće prihvatiti. Pokušajte ponovo.';

  @override
  String replySendTo(String name) {
    return 'Pošaljite svoje prihvatanje osobi $name';
  }

  @override
  String get replySameWay => 'Na isti način na koji je stigla pozivnica.';

  @override
  String get replyCheckTip => 'Zatim zajedno provjerite slike.';

  @override
  String get stepInviteOpened => 'Pozivnica otvorena';

  @override
  String get stepYouReply => 'Vi prihvatate';

  @override
  String connectedWith(String name) {
    return 'Povezani ste s osobom $name';
  }

  @override
  String isItReally(String name) {
    return 'Je li to zaista $name?';
  }

  @override
  String get checkTogether => 'Zajedno provjerite slike.';

  @override
  String get checkNow => 'Provjeri sada';

  @override
  String get checkLater => 'Kasnije';

  @override
  String get twiceTitle => 'Možda je prihvatio neko drugi';

  @override
  String twiceLine(String name) {
    return 'Vaša pozivnica za osobu $name prihvaćena je dvaput.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Još ništa ne zaključavajte za osobu $name.';
  }

  @override
  String get twiceNoteRest => 'Prvo provjerite slike.';

  @override
  String twiceRemove(String name) {
    return 'Ukloni osobu $name, ponovo pozovi';
  }

  @override
  String get safetyCompare => 'Uporedite u pozivu ili jedno pored drugog.';

  @override
  String get safetySame => 'Isti brojevi';

  @override
  String get safetyDifferent => 'Različiti brojevi';

  @override
  String get safetyMarkNotChecked => 'Označi kao neprovjereno';

  @override
  String safetyCheckedBefore(String name) {
    return 'Već ste ranije provjerili osobu $name.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return 'Status osobe $name je sada: Nije provjereno.';
  }

  @override
  String get safetyLoadFailed =>
      'Brojeve nije moguće pročitati. Zatvorite ih i ponovo otvorite.';

  @override
  String get safetySaveFailed => 'To nije moguće sačuvati. Pokušajte ponovo.';

  @override
  String get infoCheckPicturesTitle => 'Zašto provjeravati slike?';

  @override
  String get infoCheckPicturesLine2 =>
      'Iste slike na oba telefona: niko nije upao između.';

  @override
  String get picturesCompare =>
      'U pozivu izgovorite četiri slike jedno drugom.';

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
      'Isto samo ako oba telefona pokazuju četiri slike.';

  @override
  String picturesWaitingSent(String name) {
    return 'Je li od osobe $name već stigla poruka?';
  }

  @override
  String get picturesHeldBackLead => 'Onda bi slike trebale biti ovdje.';

  @override
  String get picturesHeldBackRest =>
      'Možda je neko između. Uporedite cijeli broj.';

  @override
  String get picturesFullNumberLink => 'Vrlo privatno? Uporedite cijeli broj.';

  @override
  String get picturesFullNumber => 'Uporedi cijeli broj';

  @override
  String get picturesGridLabel => 'Sigurnosne slike';

  @override
  String pictureLabel(int number, String name) {
    return 'Slika $number: $name';
  }

  @override
  String get picturesNone =>
      'Za ovu vezu nema slika. Umjesto toga uporedite brojeve.';

  @override
  String get picturesMismatchTitle => 'Možda je neko između';

  @override
  String picturesMismatchLine(String name) {
    return 'Poruke od osobe $name ne odgovaraju pozivnici koju ste prihvatili.';
  }

  @override
  String get picturesCompareAgain => 'Uporedi ponovo';

  @override
  String get picturesLoadFailed =>
      'Slike nije moguće učitati. Zatvorite ih i ponovo otvorite.';

  @override
  String mismatchLead(String name) {
    return 'Ne šaljite ništa osobi $name.';
  }

  @override
  String get mismatchRest =>
      'Možda je neko između. Uklonite osobu i ponovo je dodajte, najbolje uživo.';

  @override
  String checkedTitle(String name) {
    return 'To je zaista $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Taj fajl nije moguće pročitati. Ponovo ga otvorite s mjesta gdje se nalazi.';

  @override
  String get protectionFromStart => 'Kvantno zaštićeno od prve poruke.';

  @override
  String get protectionOnLead => 'Kvantno zaštićeno.';

  @override
  String get protectionOnRest => 'Ranije poruke ostaju kakve su bile.';

  @override
  String get protectionSendingLead => 'Vaše poruke su kvantno zaštićene.';

  @override
  String protectionSendingRest(String name) {
    return 'Poruke osobe $name bit će zaštićene čim otvori jednu od vaših.';
  }

  @override
  String get protectionUpgradingLead => 'Kvantna zaštita se uključuje.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Uključena je čim pošaljete poruku i osoba $name odgovori.';
  }

  @override
  String get protectionNotYetLead => 'Još nije kvantno zaštićeno.';

  @override
  String protectionNotYetRest(String name) {
    return 'Sve i dalje radi. Zaštita se uključuje sama čim osoba $name bude imala najnoviji Fuzzzy Ink i svako od vas pošalje poruku.';
  }

  @override
  String get quantumCheckOfferLead => 'Kvantna zaštita je uključena.';

  @override
  String get quantumCheckOfferAction => 'Uporedite novi broj da je potvrdite.';

  @override
  String get quantumCheckOfferDismiss => 'Ne sada';

  @override
  String get safetyNumberV1 =>
      'Verzija 1. Ako drugi telefon prikazuje verziju 3, neka svako pošalje poruku, pa ponovo uporedite. Ako ne prikazuje nijednu verziju, prvo ažurirajte obje aplikacije.';

  @override
  String get safetyNumberV3FromStart =>
      'Verzija 3. I drugi telefon mora prikazivati verziju 3. Ako prikazuje verziju 1, ne označavajte kao provjereno: možda je neko između. Uklonite osobu i ponovo je dodajte.';

  @override
  String get safetyNumberV3Upgraded =>
      'Verzija 3. Ako drugi telefon još prikazuje verziju 1, neka svako pošalje poruku, pa ponovo uporedite. Označite kao provjereno tek kada oba prikazuju verziju 3 i iste brojeve.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Osobu $name ste provjerili prije nego što je kvantna zaštita uključena. Uporedite ove brojeve još jednom da je potvrdite.';
  }

  @override
  String picturesVersion(int version) {
    return 'Verzija $version. Oba telefona moraju prikazivati istu verziju.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Osobu $name ste provjerili prije nego što je kvantna zaštita uključena. Uporedite cijeli broj da je potvrdite.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Nije kvantno zaštićeno';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Poruke s osobom $name sada su kvantno zaštićene, pa ova nije otvorena. Zamolite osobu $name da je ponovo zaključa.';
  }

  @override
  String get fileUnprotected =>
      'Ovaj fajl nije kvantno zaštićen, pa nije otvoren. Zamolite da ga ponovo zaključaju.';

  @override
  String get gotInviteNotProtected =>
      'Ova pozivnica je iz starije verzije aplikacije Fuzzzy Ink. Počinjete bez kvantne zaštite; ona se uključuje sama čim druga osoba ažurira aplikaciju.';

  @override
  String get itemNotQuantumProtected => 'Nije kvantno zaštićeno';

  @override
  String get accessKeysMissing =>
      'Ključevi aplikacije Fuzzzy Ink nedostaju u sigurnoj pohrani ključeva ovog uređaja, ali vaši razgovori ili sef su još ovdje. Ništa nije obrisano. Pokušajte ponovo ili ponovo pokrenite uređaj. Ako ključevi i dalje nedostaju, ništa se ovdje ne može otvoriti, pa možete odabrati da sve obrišete i počnete ispočetka.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Koristite najmanje $count znakova. Nekoliko nasumičnih riječi je dobar izbor.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Jača je sa $count ili više znakova. Nekoliko nasumičnih riječi je dobar izbor. Ipak je možete koristiti.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Telefon osobe $name prikazuje novi broj tek kada otvori jednu od vaših novih poruka. Uporedite tada; do tada bi se brojevi razlikovali.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Nije moguće pročitati kako je ovaj razgovor zaštićen, pa se sada ne može označiti kao provjeren. Vratite se i ponovo otvorite ovaj ekran.';

  @override
  String get replyDowngraded =>
      'Ovaj odgovor nije zaštićena vrsta koju je vaša pozivnica tražila. Možda je neko između vas. Ne koristite ga; napravite novu pozivnicu, najbolje uživo.';

  @override
  String get openErrorDowngradedTitle =>
      'Nije zaštićeni odgovor koji je vaša pozivnica tražila';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Možda je neko između vas. Ne koristite ga. Ako niste sigurni u vezi s osobom $name, uporedite brojeve, najbolje uživo.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Možda je prestaro, već otvoreno na ovom telefonu ili je za nekog drugog.';

  @override
  String get historyNotSavedYet =>
      'Sada se nije moglo dodati u historiju. Čuva se na sigurnom i bit će dodano kad sljedeći put otključate.';

  @override
  String get openErrorKeptTitle => 'Još nije otvoreno';

  @override
  String get fileKeptInHistory =>
      'Čuva se na sigurnom. Otvorite ga iz historije te osobe.';

  @override
  String get eraseFailed =>
      'Nije uspjelo brisanje svega. Da počnete ispočetka, obrišite pohranu aplikacije Fuzzzy Ink u postavkama uređaja ili izbrišite aplikaciju pa je ponovo instalirajte.';

  @override
  String get lockTextTooLong =>
      'Ovaj tekst je predug da bi se zaključao kao poruka. Skratite ga ili ga sačuvajte kao datoteku i zaključajte datoteku.';

  @override
  String get openErrorTooLongLine =>
      'Ovaj tekst je duži nego što zaključana poruka može biti. Ako ste kopirali više od poruke, kopirajte samo poruku. Ako je to zaista jedna duga poruka, zamolite pošiljaoca da tekst sačuva kao datoteku i zaključa tu datoteku.';

  @override
  String get historyTooLargeToKeep =>
      'Ova poruka je bila prevelika da bi se sačuvala u historiji.';

  @override
  String dropForName(String name) {
    return 'Da zaključate za osobu $name, ili da otvorite.';
  }

  @override
  String get dropUnreadable =>
      'Nije moguće pročitati ono što ste ispustili. Prvo to sačuvajte na ovom računaru, pa ispustite ovdje.';

  @override
  String get filesTitle => 'Vaši fajlovi';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fajlova za zaključavanje',
      few: '$count fajla za zaključavanje',
      one: '$count fajl za zaključavanje',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fajlova za otvaranje',
      few: '$count fajla za otvaranje',
      one: '$count fajl za otvaranje',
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
  String get filesAdd => 'Dodaj fajlove';

  @override
  String filesRemove(String file) {
    return 'Ukloni $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fajlova je već bilo na listi.',
      few: '$count fajla su već bila na listi.',
      one: '$count fajl je već bio na listi.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Prvo zaključajte ili otvorite ostale fajlove, ili ih uklonite.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Moći ćete zaključavati za osobu $name kada se povežete.';
  }

  @override
  String fileFromOther(String name) {
    return 'Od osobe $name, pa ide u historiju osobe $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Poruka od osobe $name';
  }

  @override
  String get fileInvite => 'Pozivnica';

  @override
  String fileReplyFor(String name) {
    return 'Prihvatanje vaše pozivnice za osobu $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Postoje dva različita prihvatanja vaše pozivnice za osobu $name, pa ju je možda prihvatio neko drugi. Pitajte osobu $name koje je njeno i uklonite drugo.';
  }

  @override
  String get fileIsFolder => 'Ovo je folder. Dodajte fajlove koji su u njemu.';

  @override
  String get fileMissing => 'Više nije tamo. Možda je premješten ili izbrisan.';

  @override
  String get fileOnlyNamedLocked =>
      'Nazvan je .fuzz, ali ga Fuzzzy Ink nije zaključao.';

  @override
  String get fileStopped => 'Zaustavljeno prije otvaranja.';

  @override
  String get fileNotLocked =>
      'Ovaj se nije mogao zaključati. Pokušajte ponovo.';

  @override
  String get fileRead => 'Pročitaj';

  @override
  String fileOpenNamed(String file) {
    return 'Otvori $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Sačuvaj $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Fajl $position od $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fajlova je za otvaranje, ne za zaključavanje',
      few: '$count fajla su za otvaranje, ne za zaključavanje',
      one: '$count fajl je za otvaranje, ne za zaključavanje',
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
      other: '$count fajlova zaključano za: $name',
      few: '$count fajla zaključana za: $name',
      one: '$count fajl zaključan za: $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fajlova zaključano lozinkom',
      few: '$count fajla zaključana lozinkom',
      one: '$count fajl zaključan lozinkom',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Ništa nije zaključano';

  @override
  String lockedOpenTogether(String name) {
    return 'Zamolite osobu $name da ih otvori sve zajedno, ili prvo najstarije. Ko prvo otvori najnovije, najstarije više ne može otvoriti.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Podijeli $count zaključanih fajlova',
      few: 'Podijeli $count zaključana fajla',
      one: 'Podijeli $count zaključani fajl',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Pošalji kao fajlove';

  @override
  String get shareSendFilesHint => 'Sve zajedno';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Za $count fajlova potrebna je lozinka',
      few: 'Za $count fajla potrebna je lozinka',
      one: 'Za $count fajl potrebna je lozinka',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'To je otvorilo neke. Za $count fajlova potrebna je druga lozinka.',
      few: 'To je otvorilo neke. Za $count fajla potrebna je druga lozinka.',
      one: 'To je otvorilo ostale. Za $count fajl potrebna je druga lozinka.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Još nije otvoreno. Prvo se mora otvoriti nešto starije od osobe $name.';
  }

  @override
  String get openOlderTitle => 'Nedostaje nešto starije';

  @override
  String openOlderMissing(String name) {
    return 'Starije stvari od osobe $name nisu ovdje. Ako vam je ta osoba poslala još, prvo to otvorite: nakon ovoga, to se možda više neće moći otvoriti.';
  }

  @override
  String get openAnyway => 'Ipak otvori';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Neki fajlovi su imali isti naziv, pa $count fajlova nije stiglo. Odaberite ih ponovo, pojedinačno.',
      few:
          'Neki fajlovi su imali isti naziv, pa $count fajla nisu stigla. Odaberite ih ponovo, pojedinačno.',
      one:
          'Neki fajlovi su imali isti naziv, pa $count fajl nije stigao. Odaberite ponovo, pojedinačno.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Aplikacija se zaključala prije nego što je $count fajlova završeno. Odaberite ih ponovo.',
      few:
          'Aplikacija se zaključala prije nego što su $count fajla završena. Odaberite ih ponovo.',
      one:
          'Aplikacija se zaključala prije nego što je $count fajl završen. Odaberite ponovo.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Sada ih pošaljite.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Samo $name ih može otvoriti, svaki jednom.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Samo $name ih može otvoriti.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Zaključavanje za: $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Otvaranje od: $name';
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
  String get queueWaiting => 'Čeka';

  @override
  String get queueGoesOn =>
      'Možete napustiti ovu stranicu. Fajlovi se i dalje obrađuju.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fajlova zaključano',
      few: '$count fajla zaključana',
      one: '$count fajl zaključan',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fajlova otvoreno',
      few: '$count fajla otvorena',
      one: '$count fajl otvoren',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nije završeno',
      few: '$count nisu završena',
      one: '$count nije završen',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Očisti ove rezultate';

  @override
  String get queueStoppedBeforeLock => 'Zaustavljeno prije zaključavanja.';

  @override
  String get queueTakeOffTitle => 'Take it off the list?';

  @override
  String queueTakeOffLine(String name) {
    return 'More from $name is waiting to open. After that, this one, or an older one that isn\'t here, may not open any more.';
  }

  @override
  String get queueKeepOnList => 'Keep it';

  @override
  String get queueTakeOff => 'Take it off';
}
