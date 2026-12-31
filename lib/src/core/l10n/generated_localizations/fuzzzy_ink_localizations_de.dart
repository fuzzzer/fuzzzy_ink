// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class FuzzzyInkLocalizationsDe extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Zurück';

  @override
  String get failedToCreateChat =>
      'Die Person konnte nicht hinzugefügt werden. Versuch es noch mal.';

  @override
  String get failedToReadAcceptance =>
      'Die Zusage konnte nicht gelesen werden.';

  @override
  String get deleteChat => 'Person entfernen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get copiedToTheClipboard => 'In die Zwischenablage kopiert.';

  @override
  String get copy => 'Kopieren';

  @override
  String get share => 'Teilen';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return '$personName entfernen?';
  }

  @override
  String get failedToGetAcceptance =>
      'Die Zusage konnte nicht abgerufen werden.';

  @override
  String get errorPickingFiles => 'Fehler beim Auswählen der Dateien.';

  @override
  String get loading => 'Wird geladen';

  @override
  String get failedToProcessFiles => 'Dateien konnten nicht verarbeitet werden';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Du hast schon jemanden mit diesem Namen.';

  @override
  String get open => 'Öffnen';

  @override
  String get dropFilesHere => 'Dateien hier ablegen';

  @override
  String get basicEncryption => 'Einfache Verschlüsselung';

  @override
  String get customKey => 'Eigener Schlüssel';

  @override
  String get enterYourSecretKey => 'Gib deinen geheimen Schlüssel ein';

  @override
  String get textToEncryptDecrypt => 'Text zum Ver- oder Entschlüsseln';

  @override
  String get encryptText => 'Text verschlüsseln';

  @override
  String get decryptText => 'Text entschlüsseln';

  @override
  String get result => 'Ergebnis';

  @override
  String get processSelectedFiles => 'Ausgewählte Dateien verarbeiten';

  @override
  String get pleaseEnterAKey => 'Bitte gib einen Schlüssel ein';

  @override
  String get pleaseSelectFilesToProcess =>
      'Bitte wähle Dateien zum Verarbeiten aus';

  @override
  String get anUnknownErrorOccurred => 'Ein unbekannter Fehler ist aufgetreten';

  @override
  String get textAndKeyCannotBeEmpty =>
      'Text und Schlüssel dürfen nicht leer sein';

  @override
  String get encryptionFailed => 'Verschlüsselung fehlgeschlagen';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Verschlüsselter Text und Schlüssel dürfen nicht leer sein';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Entschlüsselung fehlgeschlagen. Prüf deinen Schlüssel oder den verschlüsselten Text.';

  @override
  String get next => 'Weiter';

  @override
  String get settings => 'Einstellungen';

  @override
  String get invalidLink => 'Dieser Link ist ungültig oder beschädigt.';

  @override
  String get alreadyConnected => 'Schon verbunden!';

  @override
  String get cantAcceptOwnInvitation =>
      'Du kannst deine eigene Einladung nicht annehmen.';

  @override
  String get chatNotFoundForAcceptance =>
      'Diese Zusage passt zu keiner deiner gesendeten Einladungen.';

  @override
  String get failedToProcessAcceptance =>
      'Dieser Zusage-Link konnte nicht gelesen werden.';

  @override
  String get vaultUntitled => 'Ohne Titel';

  @override
  String get vaultSave => 'Speichern';

  @override
  String get vaultPasswords => 'Passwörter';

  @override
  String get vaultNotes => 'Notizen';

  @override
  String get vaultFiles => 'Dateien';

  @override
  String get vaultFileLabel => 'Datei';

  @override
  String get vaultAll => 'Alle';

  @override
  String get vaultPasswordLabel => 'Passwort';

  @override
  String get vaultNoteLabel => 'Notiz';

  @override
  String get vaultIncorrectPassword => 'Falsches Passwort';

  @override
  String get vaultForgotPassword =>
      'Passwort vergessen? Deine Daten sind verschlüsselt und können nicht wiederhergestellt werden.';

  @override
  String get unknownError => 'Unbekannter Fehler';

  @override
  String get keyStrengthWeak => 'Schwach (zu kurz)';

  @override
  String get keyStrengthModerate =>
      'Mittel (am besten Zahlen oder Buchstaben ergänzen)';

  @override
  String get keyStrengthStrong => 'Stark';

  @override
  String get keyStrengthGood => 'Gut';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Wird verarbeitet: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Verarbeitung fehlgeschlagen';

  @override
  String get chatUnlockTitle => 'Fuzzzy Ink entsperren';

  @override
  String get chatAuthIncorrectPassword => 'Falsches Passwort';

  @override
  String get chatAuthUnlock => 'Entsperren';

  @override
  String get chatAuthResecuringKeys => 'Deine Schlüssel werden neu gesichert…';

  @override
  String get benchmarkFileEncryption => 'Benchmark: Dateien verschließen (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Verschließt und öffnet eine 64 MiB große Testdatei und zeigt MB/s an';

  @override
  String get benchmarkResult => 'Benchmark-Ergebnis';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Verschlüsseln: $encrypt MB/s · Entschlüsseln: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (nicht in den MB/s)\n$device · $buildMode-Build';
  }

  @override
  String get close => 'Schließen';

  @override
  String get chatAuthPasswordTooWeak =>
      'Das Passwort ist zu schwach. Nimm ein längeres mit Buchstaben, Zahlen und Sonderzeichen.';

  @override
  String get accessPasswordFirst => 'Gib zuerst ein Passwort ein.';

  @override
  String get biometricNotStrongEnough =>
      'Fingerabdruck oder Gesichtserkennung auf diesem Gerät ist nicht stark genug, um dein Passwort zu schützen. Entsperre weiter mit deinem Passwort.';

  @override
  String get biometricNotTurnedOn =>
      'Schnellentsperren wurde nicht eingeschaltet.';

  @override
  String get vaultBiometricInvalidated =>
      'Dein Fingerabdruck oder dein Gesicht hat sich geändert, daher wurde Schnellentsperren ausgeschaltet. Schalte es in den Einstellungen wieder ein.';

  @override
  String get invitationAlreadyUsed => 'Diese Einladung wurde schon verwendet.';

  @override
  String get invalidInvitation =>
      'Diese Einladung ist ungültig oder beschädigt.';

  @override
  String get invalidAcceptance => 'Diese Zusage ist ungültig oder beschädigt.';

  @override
  String get wrongChatBlob => 'Das gehört zu einer anderen Person.';

  @override
  String get corruptBlob => 'Das ist keine gültige verschlossene Nachricht.';

  @override
  String get safetyNumberTitle => 'Sicherheitsnummer';

  @override
  String safetyNumberVersion(int version) {
    return 'Version $version. Wenn die andere Person eine andere oder keine Version sieht, aktualisiert vor dem Vergleichen beide Apps.';
  }

  @override
  String get wrongPasswordFile =>
      'Falsches Passwort: Damit lässt sich diese Datei nicht öffnen.';

  @override
  String get fileStillArriving =>
      'Diese Datei wird noch geschrieben. Warte, bis sie vollständig angekommen ist, und versuch es dann noch mal.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Diese Datei kann nicht geöffnet werden; lass sie dir noch mal schicken.';

  @override
  String get basicsWrongPassword =>
      'Falscher Schlüssel: Damit lässt sich dieser Text nicht öffnen.';

  @override
  String get forwardSecrecyTitle => 'Einmal zu öffnen, auf diesem Gerät';

  @override
  String get forwardSecrecyNotice =>
      'Jede verschlossene Nachricht kann einmal geöffnet werden, nur auf diesem Gerät. Dein Verlauf bleibt in der App: Exportiere ein Archiv, um ihn zu sichern. Ein neues Gerät kann alte Nachrichten nicht lesen.';

  @override
  String get aboutEncryptionTitle => 'Über Verschlüsselung';

  @override
  String get aboutEncryptionHistoryTitle => 'Dein Verlauf auf diesem Gerät';

  @override
  String get aboutEncryptionBodyHistory =>
      'Jeder Text, den du verschließt oder öffnest, bleibt in der App, pro Person versiegelt mit einem Schlüssel, den nur dieses Gerät hat. Dein Hauptpasswort schützt jeden Schlüssel: Ohne das Hauptpasswort oder deinen Notfallschlüssel kann nichts, was hier gespeichert ist, geöffnet werden. Mein Tresor lässt sich mit dem Hauptpasswort oder einem eigenen Passwort öffnen; ein eigenes Passwort gibt ihm auch einen neuen Schlüssel und einen neuen Notfallschlüssel. Dateien werden genauso aufbewahrt: Die App behält nur die versiegelte Datei und entsperrt sie für den Moment, in dem du sie öffnest, speicherst oder teilst. Eine Datei, die du speicherst oder teilst, gehört dir: Sie verlässt die App als gewöhnliche Datei, schütze sie also wie jede andere Datei. Die App sperrt sich nach der Zeit ohne Nutzung, die du wählst, und wenn sie eine Weile im Hintergrund war. Wenn du Fingerabdruck oder Gesichtserkennung einschaltest, wird dein Passwort auf diesem Gerät gespeichert, damit dein Fingerabdruck oder dein Gesicht es freigeben kann.';

  @override
  String get aboutEncryptionWindowTitle => 'Der Reihe nach öffnen';

  @override
  String get aboutEncryptionBodyWindow =>
      'Die App hebt Schlüssel für übersprungene Nachrichten auf, aber nicht unbegrenzt. Eine Nachricht, die mehr als 63 Nachrichten hinter der neuesten liegt, die du von dieser Person schon geöffnet hast, lässt sich nicht mehr öffnen (die App sagt dann, sie ist zu alt), und es werden höchstens 40 übersprungene Nachrichten gleichzeitig aufgehoben. Deine eigenen gesendeten Nachrichten kannst du auch nicht öffnen; deshalb behält die App, was du gesendet hast.';

  @override
  String get aboutEncryptionLinksTitle => 'Nachrichten-Links';

  @override
  String get aboutEncryptionBodyLinks =>
      'Ein Link enthält nur die verschlossene Nachricht, hinter dem #, also dem Teil, den ein Browser nie an einen Server schickt. Ein Link öffnet von sich aus nie etwas: Die App zeigt, von wem die Nachricht kommt, und öffnet sie erst, wenn du auf „Öffnen“ tippst. Ein Zusage-Link verbindet dich erst, wenn du auf „Verbinden“ tippst.';

  @override
  String get aboutEncryptionErrorsTitle => 'Was die Fehler bedeuten';

  @override
  String get aboutEncryptionBodyErrors =>
      '„Schon geöffnet“: Diese Nachricht wurde auf diesem Gerät schon einmal geöffnet, oder ihr Einmalschlüssel ist weg (vor ihr wurden mehr als 40 Nachrichten übersprungen, oder das Gespräch ist seitdem mehrere Runden weitergegangen), sodass sie hier nie gelesen werden kann. „Keine gültige verschlossene Nachricht“: Sie ist beschädigt, unvollständig oder gehört zu einer anderen Person. Die App kann das nicht unterscheiden. „Zu alt“: Sie liegt mehr als 63 Nachrichten hinter der neuesten, die du von dieser Person schon geöffnet hast. „Falscher Schlüssel“ / „Falsches Passwort“ (Einfache Verschlüsselung): Schlüssel oder Passwort passen nicht, oder Text oder Datei sind beschädigt. Auch das kann die App nicht unterscheiden. Bei Dateien ist der Einmalschlüssel der Datei schon verbraucht, wenn das Empfangen nach dem Start fehlschlägt oder abgebrochen wird: Lass dir die Datei noch mal schicken.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Für jede Person, mit der du dich verbindest, gibt es vier Sicherheitsbilder und eine 60-stellige Sicherheitsnummer, berechnet aus den Identitätsschlüsseln beider Geräte. Nennt euch die Bilder am Telefon oder vergleicht die Nummer per Sprachanruf oder persönlich: Stimmen sie überein, saß beim Verbinden niemand dazwischen. Wer die Einladung angenommen hat, sieht die Bilder nach der ersten Nachricht der Person, von der die Einladung kam. „Geprüft“ ist deine eigene Notiz, dass du das gemacht hast. Die App kann das nicht für dich prüfen.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Unter der Haube';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Nachrichten nutzen das Olm Double Ratchet (vodozemac, unabhängig geprüft): ein frischer Schlüssel pro Nachricht, weshalb sich eine verschlossene Nachricht nur einmal öffnen lässt. Dateien werden in Blöcken mit XChaCha20-Poly1305 versiegelt; eine beschädigte Datei wird abgelehnt und es bleibt nichts im Speicher zurück. Passwörter laufen durch Argon2id. Deine geheimen Schlüssel liegen im nativen Kern der App und werden nie irgendwohin gesendet. Es gibt keine Webversion: Der Kern ist nativer Code.';

  @override
  String get alreadyReceived =>
      'Diese Datei wurde auf diesem Gerät schon empfangen. Sie lässt sich kein zweites Mal öffnen.';

  @override
  String get fileTooOld =>
      'Diese Datei ist zu alt zum Öffnen: Zuvor wurden viele neuere Nachrichten geöffnet.';

  @override
  String get fileCorrupt =>
      'Das ist keine gültige verschlossene Datei: Sie ist beschädigt, unvollständig oder von einer anderen Person.';

  @override
  String get fileCancelled =>
      'Der Empfang wurde abgebrochen. Diese Datei lässt sich auf diesem Gerät nicht mehr öffnen; bitte die Person, sie noch mal zu senden.';

  @override
  String get exportChatArchiveFailed =>
      'Der Verlauf konnte nicht als Datei gespeichert werden.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Es gibt noch keinen Verlauf zum Speichern.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Entsperre zuerst Fuzzzy Ink: Solange die App gesperrt ist, kann dein Verlauf nicht gelesen werden.';

  @override
  String get couldNotOpenFile => 'Datei konnte nicht geöffnet werden.';

  @override
  String get privacyPolicy => 'Datenschutz';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get support => 'Support';

  @override
  String get dataDeletion => 'Deine Daten löschen';

  @override
  String get couldNotOpenLink => 'Link konnte nicht geöffnet werden.';

  @override
  String get biometricUnlockChats =>
      'Bestätige, dass du es bist, um Fuzzzy Ink zu entsperren';

  @override
  String get biometricUnlockVault =>
      'Bestätige, dass du es bist, um deinen Tresor zu öffnen';

  @override
  String get biometricUnlockVaultTitle => 'Tresor öffnen';

  @override
  String get biometricSavePassword =>
      'Bestätige, dass du es bist, um Schnellentsperren einzuschalten';

  @override
  String get vaultMoveUnfinishedTitle => 'Dein Tresor wurde nicht verschoben';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Dein Tresor konnte nicht an seinen geschützten Platz in der App verschoben werden. Nichts wurde gelöscht. Schließ die App und öffne sie wieder, um es noch mal zu versuchen.';

  @override
  String get copyRefused => 'Nur versiegelter Text kann kopiert werden.';

  @override
  String get vaultCopyPassword => 'Passwort kopieren';

  @override
  String get saveFile => 'Speichern';

  @override
  String get fileSaved => 'Gespeichert.';

  @override
  String get couldNotSaveFile => 'Datei konnte nicht gespeichert werden.';

  @override
  String get unfuzzingFile => 'Wird geöffnet…';

  @override
  String get fileNoPreview =>
      'Diese Datei kann in der App nicht angezeigt werden. Speichere sie, um sie mit einer anderen App zu öffnen.';

  @override
  String get basicsFuzzedFilesTitle => 'Verschlossene Dateien in der App';

  @override
  String get masterPassword => 'Hauptpasswort';

  @override
  String get masterPasswordPreviousData =>
      'Diese Version nutzt ein Hauptpasswort. Personen, Verlauf und Mein Tresor aus der früheren Testversion lassen sich damit nicht öffnen und werden daher entfernt. Dateien, die du gespeichert hast, bleiben, wo sie sind.';

  @override
  String get accessSetupInterrupted =>
      'Die Einrichtung wurde letztes Mal nicht abgeschlossen. Ein Notfallschlüssel, den du dabei gesehen hast, funktioniert nicht. Du bekommst einen neuen.';

  @override
  String get masterPasswordFailed =>
      'Deine Schlüssel konnten nicht erstellt werden. Versuch es noch mal.';

  @override
  String get recoveryKeyTitle => 'Notfallschlüssel';

  @override
  String get recoveryKeySaveFailed =>
      'Der Notfallschlüssel wurde nicht gespeichert.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Notfallschlüssel für Fuzzzy Ink\n\n$key\n\nWenn du dein Hauptpasswort vergisst, kannst du mit diesem Schlüssel ein neues festlegen. Bewahr ihn an einem sicheren Ort auf, getrennt vom Gerät. Ohne dein Passwort oder diesen Notfallschlüssel kann niemand, nicht einmal wir, deine Daten wiederherstellen.\n';
  }

  @override
  String get recoveryKeyField => 'Notfallschlüssel';

  @override
  String get recoveryKeyTypo =>
      'In diesem Notfallschlüssel ist ein Tippfehler. Prüf jede Vierergruppe.';

  @override
  String get recoveryKeyWrong =>
      'Dieser Notfallschlüssel öffnet diese App nicht.';

  @override
  String get chatUnlockErase => 'Alles löschen und neu anfangen';

  @override
  String get eraseTitle => 'Alles löschen?';

  @override
  String get eraseMessage =>
      'Deine Personen, dein Verlauf, dein Tresor und deine Einstellungen werden endgültig von diesem Gerät entfernt. Das lässt sich nicht rückgängig machen. Dateien, die du gespeichert hast, bleiben, wo sie sind.';

  @override
  String get eraseConfirm => 'Alles löschen';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink kann den sicheren Schlüsselspeicher dieses Geräts nicht lesen und bleibt daher gesperrt. Versuch es noch mal; wenn es weiter passiert, starte das Gerät neu.';

  @override
  String get tryAgain => 'Noch mal versuchen';

  @override
  String get appLockNow => 'Fuzzzy Ink sperren';

  @override
  String get autoLockSaveFailed => 'Die Einstellung wurde nicht gespeichert.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Tresor mit meinem Hauptpasswort öffnen';

  @override
  String get vaultRecoverySubmit => 'Tresor öffnen';

  @override
  String get tabHome => 'Start';

  @override
  String get tabMySafe => 'Mein Tresor';

  @override
  String get tabSettings => 'Einstellungen';

  @override
  String get homeLockTitle => 'Verschließen';

  @override
  String get homeLockSubtitle => 'Für eine Person';

  @override
  String get homeOpenTitle => 'Öffnen';

  @override
  String get homeOpenSubtitle => 'Was du bekommen hast';

  @override
  String get homePeople => 'Personen';

  @override
  String homePeopleCount(int count) {
    return 'Personen · $count';
  }

  @override
  String get homeAdd => 'Hinzufügen';

  @override
  String get homeAddPerson => 'Person hinzufügen';

  @override
  String get homeNoOneYet => 'Noch niemand';

  @override
  String get homeLoadError =>
      'Deine Personen konnten nicht geladen werden. Schließ die App und öffne sie wieder.';

  @override
  String get stepYouSendInvite => 'Du schickst eine Einladung';

  @override
  String get stepTheyReply => 'Die andere Person nimmt an';

  @override
  String get stepInviteSent => 'Du lädst ein';

  @override
  String stepNameReplies(String name) {
    return '$name nimmt an';
  }

  @override
  String get stepLockForEachOther => 'Für euch sichern';

  @override
  String stepsProgress(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Schritt $step von $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Fertig: $step';
  }

  @override
  String stepNext(String step) {
    return 'Als Nächstes: $step';
  }

  @override
  String get addSendInvite => 'Einladung senden';

  @override
  String get addYouStart => 'Du fängst an';

  @override
  String get addGotInvite => 'Ich habe eine Einladung';

  @override
  String get addTheyStarted => 'Die andere Person hat angefangen';

  @override
  String get chipWaitingForReply => 'Warte auf Zusage';

  @override
  String get chipChecked => 'Geprüft';

  @override
  String get chipNotChecked => 'Nicht geprüft';

  @override
  String get personRowWaitingLine => 'Dann könnt ihr füreinander verschließen';

  @override
  String waitNoteReply(String name) {
    return 'Sobald $name annimmt, könnt ihr Nachrichten füreinander verschließen.';
  }

  @override
  String get waitNoteAnyWay =>
      'Schick die Einladung, wie du willst, auch öffentlich. Sie bleibt sicher.';

  @override
  String get linkWhy => 'Warum?';

  @override
  String get linkHow => 'Wie?';

  @override
  String get linkMore => 'Mehr';

  @override
  String get linkOpensExplanation => 'Öffnet eine Erklärung';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get infoNoResetTitle => 'Warum kein Zurücksetzen?';

  @override
  String get infoNoResetLine1 => 'Dein Passwort verlässt dieses Handy nie.';

  @override
  String get infoNoResetLine2 =>
      'Wir können es nicht sehen, also kann es niemand zurücksetzen.';

  @override
  String get infoNoResetLine3 =>
      'Dein Notfallschlüssel ist der einzige Ersatz.';

  @override
  String get infoRecoveryKeyTitle => 'Dein Notfallschlüssel';

  @override
  String get infoRecoveryKeyLine1 =>
      'Dein Ersatzschlüssel, falls du das Passwort vergisst.';

  @override
  String get infoRecoveryKeyLine2 =>
      'Er öffnet Fuzzzy Ink und auch deinen Tresor.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Druck ihn aus oder speichere ihn woanders, nicht auf diesem Handy. Wer ihn und dein Handy hat, kann alles öffnen.';

  @override
  String get infoOpensOnceTitle => 'Warum nur einmal?';

  @override
  String get infoOpensOnceLine1 =>
      'Jeder verschlossene Inhalt hat einen eigenen Schlüssel.';

  @override
  String get infoOpensOnceLine2 =>
      'Beim Öffnen wird der Schlüssel verbraucht, auf jedem Handy.';

  @override
  String get infoOpensOnceLine3 =>
      'Eine Kopie bleibt verschlossen in deinem Verlauf.';

  @override
  String get infoSafeAnywhereTitle => 'Lässt sich überall sicher senden';

  @override
  String get infoSafeAnywhereLine1 => 'Eine Einladung kann nichts öffnen.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Nur die Zusage der anderen Person verbindet euch beide.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Dann prüft ihr zusammen Bilder, damit du weißt, dass es die richtige Person ist.';

  @override
  String get infoCheckNumbersTitle => 'Warum Nummern prüfen?';

  @override
  String get infoCheckNumbersLine1 =>
      'Wer deine Einladung gesehen hat, könnte sie annehmen.';

  @override
  String get infoCheckNumbersLine2 =>
      'Gleiche Nummern auf beiden Handys: Niemand sitzt dazwischen.';

  @override
  String get infoFilesTitle => 'Wo landen Dateien?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink behält nur die verschlossene Kopie.';

  @override
  String get infoFilesLine2 =>
      '„Öffnen“ zeigt sie hier an. Es wird nichts gespeichert.';

  @override
  String get infoFilesLine3 =>
      '„Speichern“ gibt dir eine normale Kopie. Ab da musst du sie selbst schützen.';

  @override
  String get infoNoCopyingTitle => 'Warum kein Kopieren?';

  @override
  String get infoNoCopyingLine1 => 'Was du öffnest, bleibt in Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Nur verschlossener Text lässt sich kopieren. Er ist überall sicher.';

  @override
  String get infoPasswordLockingTitle => 'Mit Passwort verschließen';

  @override
  String get infoPasswordLockingLine1 =>
      'Wer das Passwort hat, kann es öffnen.';

  @override
  String get infoPasswordLockingLine2 =>
      'Gib das Passwort mündlich weiter. Schick es nie zusammen mit dem verschlossenen Inhalt.';

  @override
  String get infoSafePasswordTitle => 'Eigenes Passwort für deinen Tresor';

  @override
  String get infoSafePasswordLine1 => 'Noch ein Passwort zum Merken.';

  @override
  String get infoSafePasswordLine2 =>
      'Vergessen? Dein Notfallschlüssel öffnet auch deinen Tresor.';

  @override
  String get tagNoCopyNoScreenshots => 'Kein Kopieren · keine Screenshots';

  @override
  String get tagNoCopy => 'Kein Kopieren';

  @override
  String get lockWhoTitle => 'Für wen ist das?';

  @override
  String get lockWithPassword => 'Mit Passwort verschließen';

  @override
  String get lockNoInviteNeeded => 'Keine Einladung nötig';

  @override
  String get lockAddPersonFirst => 'Erst eine Person hinzufügen';

  @override
  String get orDivider => 'oder';

  @override
  String get openWhatYouGot => 'Öffne, was du bekommen hast';

  @override
  String get openPasteIt => 'Einfügen';

  @override
  String get openPasteItHint => 'Verschlossener Text, Einladung oder Zusage';

  @override
  String get openLinksTip =>
      'Links und QR-Codes landen hier. Nichts wird geöffnet, bis du auf „Öffnen“ tippst.';

  @override
  String get openNothingToPaste =>
      'Nichts zum Einfügen. Kopier erst den verschlossenen Text.';

  @override
  String get openLockedWithPassword => 'Mit Passwort verschlossen';

  @override
  String get lockStepWho => 'Wer';

  @override
  String get lockStepWhat => 'Was';

  @override
  String lockForName(String name) {
    return 'Für $name verschließen';
  }

  @override
  String get lockKindMessage => 'Nachricht';

  @override
  String get lockKindFile => 'Datei';

  @override
  String get lockWriteMessageHint => 'Schreib deine Nachricht…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Nur $name kann das öffnen, einmal.';
  }

  @override
  String get lockChooseFile => 'Dateien wählen';

  @override
  String get lockDropHint => 'Oder am Computer hierher ziehen';

  @override
  String get lockChangeFile => 'Ändern';

  @override
  String get lockPasswordLabel => 'Passwort dafür';

  @override
  String get lockSayPassword =>
      'Gib das Passwort mündlich weiter. Sende es nicht.';

  @override
  String get lockAction => 'Verschließen';

  @override
  String get lockWriteSomethingFirst => 'Schreib erst etwas.';

  @override
  String get lockChooseFileFirst => 'Wähl erst eine Datei aus.';

  @override
  String get lockPasswordNotGood => 'Es muss „Gut“ erreichen.';

  @override
  String get lockFailed =>
      'Konnte nicht verschlossen werden. Versuch es noch mal.';

  @override
  String get lockStoppedNothingKept => 'Gestoppt. Es wurde nichts gespeichert.';

  @override
  String get workingLocking => 'Wird verschlossen';

  @override
  String get workingOpening => 'Wird geöffnet';

  @override
  String get workingStarting => 'Startet…';

  @override
  String get workingPause => 'Pausieren';

  @override
  String get workingGoOn => 'Weiter';

  @override
  String get workingPaused => 'Pausiert';

  @override
  String lockedForName(String name) {
    return 'Für $name verschlossen';
  }

  @override
  String get lockedWithPassword => 'Mit Passwort verschlossen';

  @override
  String get lockedNowSendIt => 'Sende es jetzt.';

  @override
  String get lockedSentToShareMenu => 'An dein Teilen-Menü gesendet.';

  @override
  String get lockedShareAgain => 'Noch mal teilen';

  @override
  String get lockedCopyText => 'Verschlossenen Text kopieren';

  @override
  String get lockedSaveFile => 'Verschlossene Datei speichern';

  @override
  String get flowDone => 'Fertig';

  @override
  String get openChooseFile => 'Dateien wählen';

  @override
  String get openChooseFileHint => 'Eine oder mehrere .fuzz-Dateien';

  @override
  String get openReading => 'Wird gelesen…';

  @override
  String openLinkTitle(String name) {
    return 'Nachricht von $name öffnen?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Datei von $name öffnen?';
  }

  @override
  String get openLinkLine =>
      'Sie lässt sich einmal öffnen und bleibt dann in deinem Verlauf mit dieser Person.';

  @override
  String get openLinkOpen => 'Öffnen';

  @override
  String get openLinkNotNow => 'Nicht jetzt';

  @override
  String replyLinkTitle(String name) {
    return 'Mit $name verbinden?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Verbinde dich nur, wenn $name dir diese Zusage gesendet hat.';
  }

  @override
  String get replyLinkConnect => 'Verbinden';

  @override
  String get linkWaitsForSafe =>
      'Ein Link wartet. Er öffnet sich, wenn du diesen Tresor-Eintrag verlässt.';

  @override
  String get fileWaitsForSafe =>
      'Eine Datei wartet. Sie öffnet sich, wenn du diesen Tresor-Eintrag verlässt.';

  @override
  String openedFromName(String name) {
    return 'Von $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Gerade eben · im Verlauf mit $name aufbewahrt';
  }

  @override
  String get openedWithPassword => 'Mit Passwort geöffnet';

  @override
  String get openedNotKept => 'Gerade eben · nicht aufbewahrt';

  @override
  String openedInHistoryNow(String name) {
    return 'Jetzt im Verlauf mit $name.';
  }

  @override
  String get openedSaveTip =>
      'Mit „Speichern“ bekommst du eine normale Kopie. Dann gehört sie dir.';

  @override
  String get openPasswordTitle => 'Wie lautet das Passwort?';

  @override
  String get openPasswordLabel => 'Passwort';

  @override
  String get openPasswordWrong =>
      'Damit lässt es sich nicht öffnen. Prüf es und versuch es noch mal.';

  @override
  String get openErrorAlreadyTitle => 'Schon geöffnet';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Alles Verschlossene lässt sich einmal öffnen. Es ist im Verlauf mit $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Nicht von einer verbundenen Person';

  @override
  String get openErrorNotYoursLine =>
      'Bitte die Person erst um eine Einladung.';

  @override
  String get openErrorDamagedTitle => 'Lässt sich nicht öffnen';

  @override
  String get openErrorDamagedLine =>
      'Es könnte abgeschnitten, zu alt oder für jemand anderen sein. Bitte die Person, es noch mal zu verschließen.';

  @override
  String get openErrorOldTitle => 'Zu alt zum Öffnen';

  @override
  String openErrorOldLine(String name) {
    return 'Bitte $name, es noch mal zu verschließen.';
  }

  @override
  String get openErrorNewerTitle => 'Braucht ein neueres Fuzzzy Ink';

  @override
  String get openErrorNewerLine =>
      'Aktualisiere die App und versuch es noch mal.';

  @override
  String get openErrorOwnTitle => 'Das ist deine eigene Einladung';

  @override
  String get openErrorOwnLine => 'Sende sie an die andere Person.';

  @override
  String get openErrorConnectedTitle => 'Schon verbunden';

  @override
  String openErrorConnectedLine(String name) {
    return 'Du bist mit $name schon verbunden.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Das ist nicht von Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Öffne verschlossenen Text, eine Einladung oder eine Zusage.';

  @override
  String get openErrorArrivingTitle => 'Kommt noch an';

  @override
  String get openErrorArrivingLine =>
      'Warte, bis die Datei vollständig angekommen ist, und versuch es dann noch mal.';

  @override
  String get openErrorResendTitle => 'Diese Datei ließ sich nicht öffnen';

  @override
  String get openErrorResendLine =>
      'Sie lässt sich auf diesem Handy nicht mehr öffnen. Bitte die Person, sie noch mal zu senden.';

  @override
  String openErrorGoToName(String name) {
    return 'Zu $name';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Konnte nicht geöffnet werden. Versuch es noch mal.';

  @override
  String get shareTitleInvite => 'Einladung teilen';

  @override
  String get shareTitleReply => 'Zusage teilen';

  @override
  String get shareTitleMessage => 'Verschlossene Nachricht teilen';

  @override
  String get shareTitleFile => 'Verschlossene Datei teilen';

  @override
  String get shareLineInvite => 'Egal wie. Sogar öffentlich.';

  @override
  String get shareLineReply => 'Ganz wie du willst.';

  @override
  String shareLineForName(String name) {
    return 'Nur $name kann sie öffnen.';
  }

  @override
  String get shareLinePassword => 'Die andere Person braucht das Passwort.';

  @override
  String get shareSendLink => 'Link senden';

  @override
  String get shareSendLinkHint => 'Öffnet sich in der App';

  @override
  String get shareShowQr => 'QR-Code zeigen';

  @override
  String get shareShowQrHint => 'Scannen lassen';

  @override
  String get shareSendFile => 'Als Datei senden';

  @override
  String get shareSendFileHint => 'Eine kleine Datei';

  @override
  String get shareCopyText => 'Als Text kopieren';

  @override
  String get shareCopyTextHint => 'Bleibt überall verschlossen';

  @override
  String get shareCopiedStaysLocked => 'Kopiert. Bleibt verschlossen.';

  @override
  String get qrLabelInvite => 'Deine Einladung';

  @override
  String get qrLabelReply => 'Deine Zusage';

  @override
  String get qrLabelMessage => 'Verschlossene Nachricht';

  @override
  String qrLetNameScan(String name) {
    return 'Lass $name das scannen.';
  }

  @override
  String get qrLetThemScan => 'Lass die andere Person das scannen.';

  @override
  String get qrSafeToShowAnyone =>
      'Kannst du bedenkenlos allen zeigen. Nur die Zusage der anderen Person verbindet euch.';

  @override
  String get qrOnlyRightPerson => 'Zeig das nur der richtigen Person.';

  @override
  String get historyYouLockedMessage => 'Du hast eine Nachricht verschlossen';

  @override
  String get historyYouOpenedMessage => 'Du hast eine Nachricht geöffnet';

  @override
  String historyYouLockedFile(String file) {
    return 'Du hast $file verschlossen';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Du hast $file geöffnet';
  }

  @override
  String get historyTapToRead => 'zum Lesen tippen';

  @override
  String get historyTapToSee => 'zum Ansehen tippen';

  @override
  String get fileCardLocked => 'Verschlossen';

  @override
  String get fileCardKeptInSafe => 'Verschlossen im Tresor';

  @override
  String get lockedPreviewLabel => 'Verschlossene Version · sicher zum Senden';

  @override
  String get confirmCopied => 'Kopiert';

  @override
  String get confirmHandedOver => 'Übergeben';

  @override
  String get safetyGridLabel => 'Sicherheitsnummern';

  @override
  String lockoutWaitLeft(String time) {
    return '$time warten';
  }

  @override
  String get settingsLookAndLanguage => 'Aussehen und Sprache';

  @override
  String get settingsLook => 'Aussehen';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get lookLikeMyPhone => 'Wie mein Handy';

  @override
  String get lookLight => 'Hell';

  @override
  String get lookDark => 'Dunkel';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Kleine Figuren bewachen deinen Tresor und deine Schlösser. Nur zum Spaß.';

  @override
  String get fuzzzyCastOn => 'Fuzzzy Cast ist an. Deine Wächter halten Wache.';

  @override
  String get softSounds => 'Sanfte Töne';

  @override
  String get safeLockedTitle => 'Mein Tresor ist gesperrt';

  @override
  String get safeLockButton => 'Tresor sperren';

  @override
  String get safeOpensWithMaster => 'Öffnet sich mit deinem Hauptpasswort.';

  @override
  String get safeOpensWithOwn => 'Öffnet sich mit deinem Tresor-Passwort.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Mit Face ID öffnen',
        'touchId': 'Mit Touch ID öffnen',
        'fingerprint': 'Mit Fingerabdruck öffnen',
        'face': 'Mit Gesichtserkennung öffnen',
        'other': 'Mit Fingerabdruck oder Gesicht öffnen',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Hauptpasswort nutzen';

  @override
  String get safeUseSafePassword => 'Tresor-Passwort nutzen';

  @override
  String get safePasswordField => 'Tresor-Passwort';

  @override
  String get safeOpenButton => 'Tresor öffnen';

  @override
  String get safeUseRecoveryKey => 'Notfallschlüssel nutzen';

  @override
  String get safeWrongPassword => 'Stimmt nicht. Versuch es noch mal.';

  @override
  String get safeTooManyTries => 'Zu viele Versuche.';

  @override
  String get safeCouldNotOpen =>
      'Dein Tresor ließ sich nicht öffnen. Versuch es noch mal.';

  @override
  String get safeRecoveryTitle => 'Notfallschlüssel eingeben';

  @override
  String get safeRecoveryLine => 'Leerzeichen und Großschreibung sind egal.';

  @override
  String get safeRecoveryNoKey =>
      'Kein Schlüssel? Dann kann ihn nichts öffnen.';

  @override
  String get safeRecoveryNewPassword => 'Neues Tresor-Passwort';

  @override
  String get safeSearch => 'Suchen';

  @override
  String get safeAllGroups => 'Alle Gruppen';

  @override
  String get safeNewGroup => 'Neue Gruppe';

  @override
  String get safeEmptyTitle => 'Hier ist noch nichts';

  @override
  String get safeEmptyLine => 'Tipp auf „Hinzufügen“.';

  @override
  String get safeNothingFound => 'Nichts gefunden';

  @override
  String get safeTryAnotherWord => 'Versuch ein anderes Wort.';

  @override
  String get safeLoadError =>
      'Dein Tresor ließ sich nicht laden. Sperr ihn und öffne ihn noch mal.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Sperrt sich nach $minutes Minuten ohne Nutzung';
  }

  @override
  String get safeAdd => 'Hinzufügen';

  @override
  String get safeAddTitle => 'Zum Tresor hinzufügen';

  @override
  String get safeUsername => 'Nutzername oder E-Mail';

  @override
  String get safeWebsite => 'Website';

  @override
  String get safeNotes => 'Notizen';

  @override
  String get safeShowPassword => 'Passwort anzeigen';

  @override
  String get safeHidePassword => 'Passwort verbergen';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Kopiert · wird in $seconds s entfernt';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Kopierte Passwörter werden nach $seconds Sekunden entfernt.';
  }

  @override
  String get safeCleared => 'Entfernt.';

  @override
  String get safeCopyOff => 'Kopieren ist in den Einstellungen aus.';

  @override
  String get safeGroup => 'Gruppe';

  @override
  String get safeNoGroup => 'Keine Gruppe';

  @override
  String get safeMove => 'Verschieben';

  @override
  String get safeEdit => 'Bearbeiten';

  @override
  String safeMoreFor(String title) {
    return 'Mehr zu $title';
  }

  @override
  String get safeSaveTip =>
      'Speichern erstellt eine normale Kopie. Danach gehört sie dir.';

  @override
  String get safeMoveToGroup => 'In eine Gruppe verschieben';

  @override
  String safeDeleteTitle(String title) {
    return '$title löschen?';
  }

  @override
  String get safeDeleteLine =>
      'Wird endgültig aus dem Tresor gelöscht. Kein Zurück.';

  @override
  String get safeDeleted => 'Aus dem Tresor gelöscht.';

  @override
  String safeMovedTo(String group) {
    return 'In „$group“ verschoben.';
  }

  @override
  String get safeMovedOut => 'Aus der Gruppe entfernt.';

  @override
  String get safeSaved => 'Im Tresor gespeichert.';

  @override
  String get safeItemLoadFailed =>
      'Ließ sich nicht öffnen. Versuch es noch mal.';

  @override
  String get safeSaveFailed =>
      'Ließ sich nicht speichern. Versuch es noch mal.';

  @override
  String get safeGroupName => 'Gruppenname';

  @override
  String get safeGroupHint => 'z. B. Familie';

  @override
  String get safeAddGroup => 'Gruppe hinzufügen';

  @override
  String get safeNewPasswordTitle => 'Neues Passwort';

  @override
  String get safeNewNoteTitle => 'Neue Notiz';

  @override
  String get safeNewFileTitle => 'Neue Datei';

  @override
  String get safeTitle => 'Titel';

  @override
  String get safeTitleHintPassword => 'z. B. Bank-App';

  @override
  String get safeTitleHintNote => 'z. B. Passnummer';

  @override
  String get safeTitleHintFile => 'z. B. Hausratversicherung';

  @override
  String get safeOptional => 'optional';

  @override
  String get safeNoteHint => 'Alles, was sicher bleiben soll';

  @override
  String get safeChooseFile => 'Datei wählen';

  @override
  String get safeOriginalStays => 'Dein Original bleibt, wo es ist.';

  @override
  String get safeChangeFile => 'Ändern';

  @override
  String get safeChooseFileFirst => 'Wähl zuerst eine Datei.';

  @override
  String get accessWelcomeLine =>
      'Verschließ es. Nur die andere Person kann es öffnen.';

  @override
  String get accessWelcomeTag => 'Keine Konten · nichts geht online';

  @override
  String get accessStart => 'Starten';

  @override
  String get accessHowItWorks => 'So funktioniert es';

  @override
  String get accessHowAddPerson => 'Neue Person';

  @override
  String get accessHowLockForThem => 'Für sie sichern';

  @override
  String get accessHowTheyOpenOnce => 'Sie öffnet es, einmal';

  @override
  String get accessWhyOnce => 'Warum nur einmal?';

  @override
  String get accessHowTip =>
      'Ein Hauptpasswort schützt alles. Als Nächstes legst du es fest.';

  @override
  String get accessContinue => 'Weiter';

  @override
  String get accessStepPassword => 'Passwort';

  @override
  String get accessMakeMasterPassword => 'Hauptpasswort festlegen';

  @override
  String get accessTypeItAgain => 'Noch mal eingeben';

  @override
  String get accessNoResetBold => 'Kein Zurücksetzen.';

  @override
  String get accessNoResetLine =>
      'Verlierst du es und deinen Notfallschlüssel, ist alles weg.';

  @override
  String get accessUnderstandNoAccess =>
      'Ich verstehe: Ohne Passwort und ohne Schlüssel kein Zugang.';

  @override
  String get accessPasswordsDontMatch => 'Sie stimmen noch nicht überein.';

  @override
  String get accessStrengthWeak => 'Schwach';

  @override
  String get accessStrengthFair => 'Mittel';

  @override
  String get accessStrengthGood => 'Gut';

  @override
  String get accessStrengthStrong => 'Stark';

  @override
  String get accessStrengthHintEmpty => 'Tipp: ein paar zufällige Wörter.';

  @override
  String get accessStrengthHintWeak => 'Mach es länger.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Leicht zu erraten. Ein paar zufällige Wörter sind stärker. Du kannst es trotzdem nutzen.';

  @override
  String get accessStrengthHintFair => 'Füg noch ein paar Wörter hinzu.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Könnte stärker sein. Füg noch ein paar Wörter hinzu. Du kannst es trotzdem nutzen.';

  @override
  String get accessStrengthHintGood => 'Schwer zu erraten.';

  @override
  String get accessStrengthHintStrong => 'Sehr schwer zu erraten.';

  @override
  String accessStrengthLabel(String level) {
    return 'Passwortstärke: $level';
  }

  @override
  String get accessShowPassword => 'Passwort anzeigen';

  @override
  String get accessHidePassword => 'Passwort verbergen';

  @override
  String get accessYourRecoveryKey => 'Dein Notfallschlüssel';

  @override
  String get accessRecoverySpare =>
      'Dein Ersatzschlüssel, falls du das Passwort vergisst.';

  @override
  String get accessPrint => 'Drucken';

  @override
  String get accessSaveAsFile => 'Speichern';

  @override
  String get accessSaved => 'Gespeichert';

  @override
  String get accessKeepOffPhone =>
      'Bewahr ihn nicht auf diesem Handy auf. Wer ihn hat, kann alles öffnen.';

  @override
  String get accessKeptItSafe => 'Ich habe ihn sicher aufbewahrt';

  @override
  String get accessSkipForNow => 'Erst mal überspringen';

  @override
  String get accessSkipKeyTitle => 'Notfallschlüssel überspringen?';

  @override
  String get accessSkipKeyMessage =>
      'Vergisst du dein Passwort ohne ihn, ist alles verloren. Du kannst später in den Einstellungen einen erstellen.';

  @override
  String get accessSkipKeyKeep => 'Jetzt aufbewahren';

  @override
  String get accessSkipKeyAnyway => 'Trotzdem überspringen';

  @override
  String get accessPrintPreview => 'Druckvorschau';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · Notfallschlüssel';

  @override
  String get accessPrintLine1 =>
      'Öffnet Fuzzzy Ink und deinen Tresor, falls du dein Passwort vergisst.';

  @override
  String get accessPrintLine2 =>
      'Wer diesen Schlüssel und dein Handy hat, kann alles öffnen. Bewahr ihn getrennt von deinem Handy auf.';

  @override
  String get accessPrintLine3 =>
      'Verlierst du dein Passwort und diesen Schlüssel, lässt sich nichts wiederherstellen.';

  @override
  String accessPrintMade(String date) {
    return 'Erstellt am $date. Ein neuer Schlüssel aus den Einstellungen macht diesen ungültig.';
  }

  @override
  String get accessPrintHint =>
      'Das Teilen-Menü deines Handys öffnet sich. Wähl dort „Drucken“, nicht „In Fotos speichern“ oder eine Cloud-App.';

  @override
  String get accessPrintHintIos =>
      'Wähl einen Drucker. Der Schlüssel geht direkt dorthin, es wird keine Kopie gespeichert.';

  @override
  String get accessPrintHintMac =>
      'Das Druckfenster öffnet sich. Wähl deinen Drucker, nicht „Als PDF sichern“.';

  @override
  String get accessPrintFailed =>
      'Die Druckseite konnte nicht erstellt werden. Versuch „Speichern“.';

  @override
  String get accessStepQuickUnlock => 'Schnell entsperren';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Mit Face ID entsperren?',
        'touchId': 'Mit Touch ID entsperren?',
        'fingerprint': 'Mit Fingerabdruck entsperren?',
        'face': 'Mit Gesichtserkennung entsperren?',
        'other': 'Mit Fingerabdruck oder Gesichtserkennung entsperren?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Dein Passwort funktioniert auch immer.';

  @override
  String get accessBioTip => 'Sperrt sich nach 5 Minuten Abwesenheit';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID nutzen',
        'touchId': 'Touch ID nutzen',
        'fingerprint': 'Fingerabdruck nutzen',
        'face': 'Gesichtserkennung nutzen',
        'other': 'Fingerabdruck oder Gesichtserkennung nutzen',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Nicht jetzt';

  @override
  String get accessReadyTitle => 'Du bist startklar';

  @override
  String get accessAddFirstPerson => 'Erste Person hinzufügen';

  @override
  String get accessLookAround => 'Erst mal umschauen';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink ist gesperrt';

  @override
  String get accessWrongPassword => 'Stimmt nicht. Versuch es noch mal.';

  @override
  String get accessTooManyTries => 'Zu viele Versuche.';

  @override
  String get accessForgotPassword => 'Passwort vergessen?';

  @override
  String get accessLinkWaiting => 'Ein Link wartet. Zum Öffnen entsperren.';

  @override
  String get accessFileWaiting => 'Eine Datei wartet. Zum Öffnen entsperren.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID wurde geändert, deshalb ist Schnellentsperren aus. Schalt es in den Einstellungen wieder ein.',
        'touchId':
            'Touch ID wurde geändert, deshalb ist Schnellentsperren aus. Schalt es in den Einstellungen wieder ein.',
        'fingerprint':
            'Deine Fingerabdrücke wurden geändert, deshalb ist Schnellentsperren aus. Schalt es in den Einstellungen wieder ein.',
        'face':
            'Deine Gesichtserkennung wurde geändert, deshalb ist Schnellentsperren aus. Schalt es in den Einstellungen wieder ein.',
        'other':
            'Dein Fingerabdruck oder deine Gesichtserkennung wurde geändert, deshalb ist Schnellentsperren aus. Schalt es in den Einstellungen wieder ein.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Ein Update hat Schnellentsperren ausgeschaltet, um es sicherer zu machen. Schalt es in den Einstellungen wieder ein.';

  @override
  String get accessRecoveryKeyHeader => 'Notfallschlüssel';

  @override
  String get accessTypeRecoveryKey => 'Notfallschlüssel eingeben';

  @override
  String get accessSpacesDontMatter =>
      'Leerzeichen sowie Groß- und Kleinschreibung sind egal.';

  @override
  String get accessNoKeyNothing =>
      'Kein Schlüssel? Dann kann nichts die App öffnen.';

  @override
  String get accessKeyTooShort =>
      'Ein Notfallschlüssel hat 8 Gruppen mit je 4 Zeichen.';

  @override
  String get accessKeyDoesntMatch =>
      'Dieser Schlüssel stimmt nicht. Prüf jede Gruppe.';

  @override
  String get accessNewMasterPassword => 'Neues Hauptpasswort';

  @override
  String get accessKeyAccepted => 'Schlüssel angenommen.';

  @override
  String get accessSaveNewPassword => 'Neues Passwort speichern';

  @override
  String get accessNewPasswordSaved => 'Neues Hauptpasswort gespeichert.';

  @override
  String get accessSettingsKeepingSafe => 'App schützen';

  @override
  String get accessChangeIt => 'Ändern';

  @override
  String get accessMakeNewOne => 'Neuen erstellen';

  @override
  String get accessNoKeyYet => 'Noch keiner';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Fingerabdruck',
        'face': 'Gesichtserkennung',
        'other': 'Fingerabdruck oder Gesichtserkennung',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Nicht auf diesem Gerät';

  @override
  String get accessLockTheApp => 'App sperren';

  @override
  String accessLockAfter(String time) {
    return 'Nach $time';
  }

  @override
  String get accessLockNow => 'Jetzt sperren';

  @override
  String get accessLockAfterTitle => 'App sperren nach';

  @override
  String get accessRightAway => 'Sofort';

  @override
  String get accessOneMinute => '1 Minute';

  @override
  String get accessFiveMinutes => '5 Minuten';

  @override
  String get accessFifteenMinutes => '15 Minuten';

  @override
  String get accessOneHour => '1 Stunde';

  @override
  String get accessRecommended => 'empfohlen';

  @override
  String get accessOpensWith => 'Öffnet sich mit';

  @override
  String get accessItsOwnPassword => 'Eigenes Passwort';

  @override
  String get accessCopyPasswords => 'Passwörter kopieren';

  @override
  String get accessClearsAfter30 => 'Nach 30 Sekunden gelöscht';

  @override
  String get accessOff => 'Aus';

  @override
  String get accessSoftSoundsSoon => 'Kommt mit einem Update';

  @override
  String get accessHelp => 'Hilfe';

  @override
  String get accessHowFuzzzyInkWorks => 'So funktioniert Fuzzzy Ink';

  @override
  String get accessPrivacyTermsSupport => 'Datenschutz, AGB & Hilfe';

  @override
  String get accessOpensYourBrowser => 'Öffnet deinen Browser';

  @override
  String get accessBrowserTip =>
      'Öffnet deinen Browser. Die App selbst geht nie online.';

  @override
  String get accessDeveloper => 'Entwickler';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · Version $version (Build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID einschalten',
        'touchId': 'Touch ID einschalten',
        'fingerprint': 'Fingerabdruck einschalten',
        'face': 'Gesichtserkennung einschalten',
        'other': 'Fingerabdruck oder Gesichtserkennung einschalten',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Gib dein Hauptpasswort einmal ein.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID für deinen Tresor',
        'touchId': 'Touch ID für deinen Tresor',
        'fingerprint': 'Fingerabdruck für deinen Tresor',
        'face': 'Gesichtserkennung für deinen Tresor',
        'other': 'Fingerabdruck oder Gesichtserkennung für deinen Tresor',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Gib das eigene Tresor-Passwort einmal ein.';

  @override
  String get accessTurnOn => 'Einschalten';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID ist an.',
        'touchId': 'Touch ID ist an.',
        'fingerprint': 'Fingerabdruck ist an.',
        'face': 'Gesichtserkennung ist an.',
        'other': 'Fingerabdruck oder Gesichtserkennung ist an.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Passwort für deinen Tresor';

  @override
  String get accessChangeMasterPassword => 'Hauptpasswort ändern';

  @override
  String get accessCurrentPassword => 'Aktuelles Passwort';

  @override
  String get accessNewPassword => 'Neues Passwort';

  @override
  String get accessRecoveryKeepsWorking =>
      'Dein Notfallschlüssel funktioniert weiter.';

  @override
  String get accessChangePassword => 'Passwort ändern';

  @override
  String get accessMasterPasswordChanged => 'Hauptpasswort geändert.';

  @override
  String get accessMakeNewKey => 'Neuen Schlüssel erstellen';

  @override
  String get accessOldKeyStops => 'Der alte Schlüssel funktioniert nicht mehr.';

  @override
  String get accessSafePasswordToo =>
      'Mein Tresor hat ein eigenes Passwort. Gib es auch ein, damit der neue Schlüssel deinen Tresor öffnet.';

  @override
  String get accessYourNewKey => 'Dein neuer Schlüssel';

  @override
  String get accessNoPasswordNoKey =>
      'Ohne Passwort und ohne Schlüssel kein Zugang.';

  @override
  String get accessNewKeyKept =>
      'Dein neuer Notfallschlüssel ist eingerichtet.';

  @override
  String get accessSafeOpensWith => 'Mein Tresor öffnet sich mit';

  @override
  String get accessSimplestRecommended => 'Am einfachsten. Empfohlen.';

  @override
  String get accessOneMoreToRemember => 'Noch eins zum Merken';

  @override
  String get accessSafePassword => 'Tresor-Passwort';

  @override
  String get accessSaveSafePassword => 'Tresor-Passwort speichern';

  @override
  String get accessSafeHasOwnPassword =>
      'Mein Tresor hat jetzt ein eigenes Passwort.';

  @override
  String get accessSafeGetsNewKey =>
      'Als Nächstes bekommst du einen neuen Notfallschlüssel. Er öffnet deinen Tresor, und der alte Schlüssel funktioniert nicht mehr.';

  @override
  String get accessUseMasterPassword => 'Hauptpasswort nutzen';

  @override
  String get accessSafeUsesMaster =>
      'Mein Tresor öffnet sich wieder mit deinem Hauptpasswort.';

  @override
  String get accessSafeNotMadeYet =>
      'Mein Tresor ist noch nicht eingerichtet. Öffne ihn einmal über seinen Tab.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Dein Hauptpasswort zur Bestätigung';

  @override
  String get accessHowOnceTitle => 'Alles lässt sich nur einmal öffnen';

  @override
  String get accessHowOnceBody =>
      'Beim Öffnen wird der Schlüssel verbraucht. Eine Kopie bleibt in deinem Verlauf.';

  @override
  String get accessHowHistoryTitle => 'Der Verlauf bleibt auf diesem Handy';

  @override
  String get accessHowHistoryBody =>
      'Mit deinem Hauptpasswort verschlossen. Ein neues Handy kann ihn nicht lesen. Speichere den Verlauf einer Person als Datei, um eine Kopie zu behalten.';

  @override
  String get accessHowOrderTitle => 'Der Reihe nach öffnen';

  @override
  String get accessHowOrderBody =>
      'Eine sehr alte Nachricht kann zu alt zum Öffnen sein. Bitte die Person dann, sie noch mal zu verschließen.';

  @override
  String get accessHowCheckTitle => 'Eine Person prüfen';

  @override
  String get accessHowCheckBody =>
      'Gleiche Bilder auf beiden Handys: Niemand sitzt dazwischen. „Geprüft“ ist deine eigene Notiz.';

  @override
  String get accessHowLinksTitle => 'Links';

  @override
  String get accessHowLinksBody =>
      'Was nach dem # kommt, erreicht unsere Website nie.';

  @override
  String get accessHowFilesTitle => 'Dateien, die du speicherst';

  @override
  String get accessHowFilesBody =>
      'Die App behält nur verschlossene Dateien. Eine gespeicherte Kopie musst du selbst schützen.';

  @override
  String get accessHowHoodTitle => 'Unter der Haube';

  @override
  String get accessHowHoodBody =>
      'Nachrichten nutzen Olm Double Ratchet (vodozemac, unabhängig geprüft): ein neuer Schlüssel für jede Nachricht. Dateien werden stückweise mit XChaCha20-Poly1305 versiegelt. Passwörter laufen durch Argon2id. Schlüssel bleiben im nativen Kern der App und werden nie irgendwohin gesendet.';

  @override
  String get accessMoreAboutEncryption => 'Mehr über Verschlüsselung';

  @override
  String personMoreFor(String name) {
    return 'Mehr für $name';
  }

  @override
  String get personNotCheckedLead => 'Noch nicht geprüft.';

  @override
  String get personNotCheckedAction => 'Bilder prüfen.';

  @override
  String get historyFilterAll => 'Alle';

  @override
  String get historyFilterLocked => 'Verschlossen';

  @override
  String get historyFilterOpened => 'Geöffnet';

  @override
  String get historyToday => 'Heute';

  @override
  String get historyYesterday => 'Gestern';

  @override
  String get historyEmpty => 'Hier ist noch nichts.';

  @override
  String get historyEmptyLocked => 'Noch nichts verschlossen.';

  @override
  String get historyEmptyOpened => 'Noch nichts geöffnet.';

  @override
  String get historyStaysLocked =>
      'Der Verlauf bleibt auf diesem Handy verschlossen.';

  @override
  String get historyLoadError => 'Verlauf konnte nicht geladen werden.';

  @override
  String waitingCardTitle(String name) {
    return 'Warten auf die Zusage von $name';
  }

  @override
  String get waitingShareInviteAgain => 'Einladung noch mal teilen';

  @override
  String get waitingGotReply => 'Ich habe die Zusage';

  @override
  String get personMenuCheckNumbers => 'Bilder prüfen';

  @override
  String get personMenuNotCheckedYet => 'Noch nicht geprüft';

  @override
  String get personMenuSendReplyAgain => 'Meine Zusage noch mal senden';

  @override
  String get personMenuSaveHistory => 'Verlauf als Datei speichern';

  @override
  String get personMenuSaveHistoryHint => 'Mit Passwort verschlossen';

  @override
  String personMenuRemove(String name) {
    return '$name entfernen';
  }

  @override
  String removePersonTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get removePersonBody =>
      'Verlauf und Dateien werden von diesem Handy gelöscht. Nicht rückgängig zu machen.';

  @override
  String get removePersonConfirm => 'Entfernen';

  @override
  String removePersonDone(String name) {
    return '$name wurde entfernt.';
  }

  @override
  String removePersonFailed(String name) {
    return '$name konnte nicht entfernt werden. Versuch es noch mal.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Verlauf von $name speichern';
  }

  @override
  String get exportHistoryLine =>
      'Eine Datei, mit diesem Passwort verschlossen.';

  @override
  String get exportHistoryPassword => 'Passwort für die Datei';

  @override
  String get exportHistorySave => 'Datei speichern';

  @override
  String get exportHistorySaved => 'Verlauf als Datei gespeichert.';

  @override
  String itemForName(String name) {
    return 'Für $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Von dir verschlossen · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Geöffnet $day · $time';
  }

  @override
  String get itemShareAgain => 'Noch mal teilen';

  @override
  String get itemCopyLocked => 'Verschlossen kopieren';

  @override
  String get itemOnlyLockedKept => 'Es bleibt nur die verschlossene Kopie.';

  @override
  String get itemSave => 'Speichern';

  @override
  String get itemUnreadable =>
      'Diese Nachricht lässt sich auf diesem Handy nicht lesen.';

  @override
  String get itemDone => 'Fertig';

  @override
  String get inviteStepName => 'Name';

  @override
  String get inviteStepSend => 'Senden';

  @override
  String get inviteWhoFor => 'Für wen?';

  @override
  String get inviteTheirName => 'Name der Person';

  @override
  String get inviteNameHint => 'z. B. Tamar';

  @override
  String get inviteOnlyYouSee => 'Das siehst nur du.';

  @override
  String get inviteMake => 'Einladung erstellen';

  @override
  String get inviteNameTaken => 'Du hast schon jemanden mit diesem Namen.';

  @override
  String get inviteMakeFailed =>
      'Einladung konnte nicht erstellt werden. Versuch es noch mal.';

  @override
  String inviteSendTo(String name) {
    return 'An $name senden';
  }

  @override
  String get inviteDoneForNow => 'Erst mal fertig';

  @override
  String inviteGotNameReply(String name) {
    return 'Ich habe die Zusage von $name';
  }

  @override
  String get inviteSharedLine => 'An dein Teilen-Menü gesendet.';

  @override
  String get inviteConnecting => 'Verbinde…';

  @override
  String get inviteLoadFailed =>
      'Einladung konnte nicht gelesen werden. Schließ sie und öffne sie noch mal.';

  @override
  String get replyOpenTitle => 'Zusage öffnen';

  @override
  String get pasteItHint => 'Kopierter Text oder Link';

  @override
  String get chooseFile => 'Datei wählen';

  @override
  String get chooseFileHint => 'Die empfangene Datei';

  @override
  String get replyNothingToPaste =>
      'Nichts zum Einfügen. Kopiere zuerst die Zusage.';

  @override
  String get inviteNothingToPaste =>
      'Nichts zum Einfügen. Kopiere zuerst die Einladung.';

  @override
  String get notAReply => 'Das ist keine Zusage. Prüfe, was du eingefügt hast.';

  @override
  String get couldNotReadFile => 'Diese Datei konnte nicht gelesen werden.';

  @override
  String get replyNotConnected =>
      'Diese Zusage hat euch nicht verbunden. Bitte noch mal darum.';

  @override
  String get gotStepOpen => 'Öffnen';

  @override
  String get gotStepReply => 'Zusage';

  @override
  String get gotOpenTitle => 'Einladung öffnen';

  @override
  String get gotInviteGood => 'Die Einladung ist in Ordnung.';

  @override
  String get gotInviteOlderApp =>
      'Diese Einladung stammt aus einer älteren Version von Fuzzzy Ink. Du kannst diese Person nur mit der vollständigen Nummer prüfen.';

  @override
  String get gotWhoSent => 'Wer hat das geschickt?';

  @override
  String get gotAccept => 'Annehmen';

  @override
  String get gotOwnInviteTitle => 'Das ist deine eigene Einladung';

  @override
  String get gotOwnInviteLine => 'Schick sie an die andere Person.';

  @override
  String get gotAlreadyTitle => 'Du bist schon verbunden';

  @override
  String get gotAlreadyLine =>
      'Diese Einladung ist auf diesem Handy schon geöffnet.';

  @override
  String get gotDamagedTitle => 'Lässt sich nicht öffnen';

  @override
  String get gotDamagedLine =>
      'Es könnte abgeschnitten oder für jemand anderen sein. Bitte die Person, es noch mal zu schicken.';

  @override
  String get gotAcceptFailed =>
      'Die Einladung konnte nicht angenommen werden. Versuch es noch mal.';

  @override
  String replySendTo(String name) {
    return 'Schick deine Zusage an $name';
  }

  @override
  String get replySameWay => 'Auf demselben Weg wie die Einladung.';

  @override
  String get replyCheckTip => 'Prüft danach zusammen die Bilder.';

  @override
  String get stepInviteOpened => 'Einladung geöffnet';

  @override
  String get stepYouReply => 'Du nimmst an';

  @override
  String connectedWith(String name) {
    return 'Verbunden mit $name';
  }

  @override
  String isItReally(String name) {
    return 'Ist es wirklich $name?';
  }

  @override
  String get checkTogether => 'Prüft zusammen die Bilder.';

  @override
  String get checkNow => 'Jetzt prüfen';

  @override
  String get checkLater => 'Später';

  @override
  String get twiceTitle => 'Vielleicht hat jemand anderes angenommen';

  @override
  String twiceLine(String name) {
    return 'Deine Einladung an $name wurde zweimal angenommen.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Verschließ noch nichts für $name.';
  }

  @override
  String get twiceNoteRest => 'Prüf erst die Bilder.';

  @override
  String twiceRemove(String name) {
    return '$name entfernen, neu einladen';
  }

  @override
  String get safetyCompare => 'Vergleicht am Telefon oder nebeneinander.';

  @override
  String get safetySame => 'Gleiche Nummern';

  @override
  String get safetyDifferent => 'Verschiedene Nummern';

  @override
  String get safetyMarkNotChecked => 'Als nicht geprüft markieren';

  @override
  String safetyCheckedBefore(String name) {
    return 'Du hast $name schon mal geprüft.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return '$name ist jetzt „Nicht geprüft“.';
  }

  @override
  String get safetyLoadFailed =>
      'Die Nummern konnten nicht gelesen werden. Schließ die Ansicht und öffne sie noch mal.';

  @override
  String get safetySaveFailed =>
      'Das konnte nicht gespeichert werden. Versuch es noch mal.';

  @override
  String get infoCheckPicturesTitle => 'Warum Bilder prüfen?';

  @override
  String get infoCheckPicturesLine2 =>
      'Gleiche Bilder auf beiden Handys: Niemand sitzt dazwischen.';

  @override
  String get picturesCompare => 'Sagt euch am Telefon die vier Bilder.';

  @override
  String get picturesSame => 'Gleiche Bilder';

  @override
  String get picturesDifferent => 'Verschiedene Bilder';

  @override
  String picturesWaiting(String name) {
    return 'Bilder erscheinen nach der ersten Nachricht von $name.';
  }

  @override
  String get picturesBothPhones =>
      'Nur gleich, wenn beide Handys vier Bilder zeigen.';

  @override
  String picturesWaitingSent(String name) {
    return 'Hat $name schon eine Nachricht geschickt?';
  }

  @override
  String get picturesHeldBackLead => 'Dann sollten die Bilder schon da sein.';

  @override
  String get picturesHeldBackRest =>
      'Jemand könnte dazwischen sitzen. Vergleicht die ganze Nummer.';

  @override
  String get picturesFullNumberLink =>
      'Sehr privat? Vergleicht die ganze Nummer.';

  @override
  String get picturesFullNumber => 'Ganze Nummer vergleichen';

  @override
  String get picturesGridLabel => 'Sicherheitsbilder';

  @override
  String pictureLabel(int number, String name) {
    return 'Bild $number: $name';
  }

  @override
  String get picturesNone =>
      'Für diese Verbindung gibt es keine Bilder. Vergleicht stattdessen die Nummern.';

  @override
  String get picturesMismatchTitle => 'Jemand könnte dazwischen sitzen';

  @override
  String picturesMismatchLine(String name) {
    return 'Die Nachrichten von $name passen nicht zu der Einladung, die du angenommen hast.';
  }

  @override
  String get picturesCompareAgain => 'Noch mal vergleichen';

  @override
  String get picturesLoadFailed =>
      'Die Bilder konnten nicht geladen werden. Schließ die Ansicht und öffne sie noch mal.';

  @override
  String mismatchLead(String name) {
    return 'Schick $name nichts.';
  }

  @override
  String get mismatchRest =>
      'Jemand könnte dazwischen sitzen. Entferne die Person und füge sie neu hinzu, am besten persönlich.';

  @override
  String checkedTitle(String name) {
    return 'Es ist wirklich $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Diese Datei konnte nicht gelesen werden. Öffne sie noch mal dort, wo sie liegt.';

  @override
  String get protectionFromStart =>
      'Von der ersten Nachricht an quantengeschützt.';

  @override
  String get protectionOnLead => 'Quantengeschützt.';

  @override
  String get protectionOnRest => 'Frühere Nachrichten bleiben, wie sie waren.';

  @override
  String get protectionSendingLead =>
      'Deine Nachrichten sind quantengeschützt.';

  @override
  String protectionSendingRest(String name) {
    return 'Die von $name sind es, sobald die Person eine von deinen öffnet.';
  }

  @override
  String get protectionUpgradingLead => 'Quantenschutz schaltet sich ein.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Er ist an, sobald du eine Nachricht schickst und $name antwortet.';
  }

  @override
  String get protectionNotYetLead => 'Noch nicht quantengeschützt.';

  @override
  String protectionNotYetRest(String name) {
    return 'Alles funktioniert weiter. Der Quantenschutz schaltet sich von selbst ein, sobald $name das neueste Fuzzzy Ink hat und ihr beide eine Nachricht schickt.';
  }

  @override
  String get quantumCheckOfferLead => 'Quantenschutz ist an.';

  @override
  String get quantumCheckOfferAction =>
      'Vergleicht die neue Nummer zur Bestätigung.';

  @override
  String get quantumCheckOfferDismiss => 'Nicht jetzt';

  @override
  String get safetyNumberV1 =>
      'Version 1. Wenn das andere Handy Version 3 zeigt, schickt beide eine Nachricht und vergleicht noch mal. Zeigt es keine Version, aktualisiert erst beide Apps.';

  @override
  String get safetyNumberV3FromStart =>
      'Version 3. Das andere Handy muss auch Version 3 zeigen. Zeigt es Version 1, markiere die Person nicht als geprüft: Jemand könnte dazwischen sitzen. Entferne sie und füge sie neu hinzu.';

  @override
  String get safetyNumberV3Upgraded =>
      'Version 3. Wenn das andere Handy noch Version 1 zeigt, schickt beide eine Nachricht und vergleicht noch mal. Markiere die Person nur dann als geprüft, wenn beide Version 3 und die gleichen Nummern zeigen.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Du hast $name geprüft, bevor der Quantenschutz an war. Vergleicht diese Nummern noch einmal zur Bestätigung.';
  }

  @override
  String picturesVersion(int version) {
    return 'Version $version. Beide Handys müssen die gleiche Version zeigen.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Du hast $name geprüft, bevor der Quantenschutz an war. Vergleicht die ganze Nummer zur Bestätigung.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Nicht quantengeschützt';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Nachrichten mit $name sind jetzt quantengeschützt, deshalb wurde diese nicht geöffnet. Bitte $name, sie noch mal zu verschließen.';
  }

  @override
  String get fileUnprotected =>
      'Diese Datei ist nicht quantengeschützt und wurde deshalb nicht geöffnet. Bitte die Person, sie noch mal zu verschließen.';

  @override
  String get gotInviteNotProtected =>
      'Diese Einladung ist von einem älteren Fuzzzy Ink. Du startest ohne Quantenschutz; er schaltet sich von selbst ein, sobald die Person aktualisiert.';

  @override
  String get itemNotQuantumProtected => 'Nicht quantengeschützt';

  @override
  String get accessKeysMissing =>
      'Die Schlüssel von Fuzzzy Ink fehlen im sicheren Schlüsselspeicher dieses Geräts, aber deine Chats oder dein Tresor sind noch da. Nichts wurde gelöscht. Versuch es noch mal oder starte das Gerät neu. Wenn die Schlüssel weiterhin fehlen, lässt sich hier nichts öffnen, und du kannst dich entscheiden, alles zu löschen und neu anzufangen.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Verwende mindestens $count Zeichen. Ein paar zufällige Wörter eignen sich gut.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Stärker mit $count oder mehr Zeichen. Ein paar zufällige Wörter eignen sich gut. Du kannst es trotzdem verwenden.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Das Handy von $name zeigt die neue Nummer erst, nachdem es eine deiner neuen Nachrichten geöffnet hat. Vergleicht dann; bis dahin würde ein Vergleich verschiedene Nummern zeigen.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Es konnte nicht gelesen werden, wie dieser Chat geschützt ist, deshalb kann er jetzt nicht als geprüft markiert werden. Geh zurück und öffne diese Ansicht noch mal.';

  @override
  String get replyDowngraded =>
      'Diese Zusage hat nicht den Schutz, den deine Einladung angefordert hat. Jemand könnte dazwischen sitzen. Verwende sie nicht; erstelle eine neue Einladung, am besten persönlich.';

  @override
  String get openErrorDowngradedTitle =>
      'Nicht die geschützte Zusage, die deine Einladung angefordert hat';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Jemand könnte dazwischen sitzen. Verwende sie nicht. Wenn du dir bei $name unsicher bist, vergleicht eure Nummern, am besten persönlich.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Vielleicht ist es zu alt, auf diesem Handy schon geöffnet oder für jemand anderen gedacht.';

  @override
  String get historyNotSavedYet =>
      'Das konnte gerade nicht zum Verlauf hinzugefügt werden. Es wird sicher aufbewahrt und beim nächsten Entsperren hinzugefügt.';

  @override
  String get openErrorKeptTitle => 'Noch nicht geöffnet';

  @override
  String get fileKeptInHistory =>
      'Die Datei wird sicher aufbewahrt. Öffne sie im Verlauf der Person.';

  @override
  String get eraseFailed =>
      'Es konnte nicht alles gelöscht werden. Um neu anzufangen, leere den Speicher von Fuzzzy Ink in den Geräteeinstellungen oder lösch die App und installiere sie neu.';

  @override
  String get lockTextTooLong =>
      'Dieser Text ist zu lang, um ihn als Nachricht zu verschließen. Kürze ihn oder speichere ihn als Datei und verschließ die Datei.';

  @override
  String get openErrorTooLongLine =>
      'Dieser Text ist länger, als eine verschlossene Nachricht sein kann. Wenn du mehr als die Nachricht kopiert hast, kopier nur die Nachricht. Wenn es wirklich eine lange Nachricht ist, bitte die andere Person, den Text als Datei zu speichern und diese Datei zu verschließen.';

  @override
  String get historyTooLargeToKeep =>
      'Diese Nachricht war zu groß, um sie im Verlauf zu behalten.';

  @override
  String dropForName(String name) {
    return 'Zum Verschließen für $name oder zum Öffnen.';
  }

  @override
  String get dropUnreadable =>
      'Das ließ sich nicht lesen. Speichere es erst auf diesem Computer und zieh es dann hierher.';

  @override
  String get filesTitle => 'Deine Dateien';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien zum Verschließen',
      one: '1 Datei zum Verschließen',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien zum Öffnen',
      one: '1 Datei zum Öffnen',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Nicht nutzbar';

  @override
  String get filesNotOpened => 'Nicht geöffnet';

  @override
  String get filesNotLocked => 'Nicht verschlossen';

  @override
  String get filesAdd => 'Dateien hinzufügen';

  @override
  String filesRemove(String file) {
    return '$file entfernen';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien waren schon in der Liste.',
      one: '1 Datei war schon in der Liste.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Verschließ oder öffne erst die anderen Dateien, oder entferne sie.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Du kannst für $name verschließen, sobald ihr verbunden seid.';
  }

  @override
  String fileFromOther(String name) {
    return 'Von $name, kommt also in den Verlauf von $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Eine Nachricht von $name';
  }

  @override
  String get fileInvite => 'Eine Einladung';

  @override
  String fileReplyFor(String name) {
    return 'Eine Zusage auf deine Einladung an $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Es gibt zwei verschiedene Zusagen auf deine Einladung an $name, also könnte jemand anderes sie angenommen haben. Frag $name, welche davon die eigene ist, und entferne die andere.';
  }

  @override
  String get fileIsFolder =>
      'Das ist ein Ordner. Füge die Dateien darin hinzu.';

  @override
  String get fileMissing =>
      'Die Datei ist nicht mehr da. Vielleicht wurde sie verschoben oder gelöscht.';

  @override
  String get fileOnlyNamedLocked =>
      'Endet auf .fuzz, wurde aber nicht von Fuzzzy Ink verschlossen.';

  @override
  String get fileStopped => 'Vor dem Öffnen gestoppt.';

  @override
  String get fileNotLocked =>
      'Ließ sich nicht verschließen. Versuch es noch mal.';

  @override
  String get fileRead => 'Lesen';

  @override
  String fileOpenNamed(String file) {
    return '$file öffnen';
  }

  @override
  String fileSaveNamed(String file) {
    return '$file speichern';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Datei $position von $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Diese $count Dateien gehören zu „Öffnen“, nicht zu „Verschließen“',
      one: 'Diese Datei gehört zu „Öffnen“, nicht zu „Verschließen“',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Trotzdem verschließen';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien für $name verschlossen',
      one: '1 Datei für $name verschlossen',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien mit Passwort verschlossen',
      one: '1 Datei mit Passwort verschlossen',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Nichts wurde verschlossen';

  @override
  String lockedOpenTogether(String name) {
    return 'Bitte $name, alle zusammen zu öffnen oder die ältesten zuerst. Wer die neuesten zuerst öffnet, kann die ältesten nicht mehr öffnen.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verschlossene Dateien teilen',
      one: '1 verschlossene Datei teilen',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Als Dateien senden';

  @override
  String get shareSendFilesHint => 'Alle zusammen';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien brauchen ein Passwort',
      one: '1 Datei braucht ihr Passwort',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Damit wurden einige geöffnet. $count Dateien brauchen ein anderes Passwort.',
      one:
          'Damit wurden die anderen geöffnet. 1 Datei braucht ein anderes Passwort.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Noch nicht geöffnet. Eine ältere von $name muss zuerst geöffnet werden.';
  }

  @override
  String get openOlderTitle => 'Etwas Älteres fehlt';

  @override
  String openOlderMissing(String name) {
    return 'Älteres von $name ist nicht dabei. Falls du noch mehr bekommen hast, öffne es zuerst: Nach dem hier lässt es sich vielleicht nicht mehr öffnen.';
  }

  @override
  String get openAnyway => 'Trotzdem öffnen';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Einige Dateien hatten denselben Namen, deshalb kamen $count davon nicht an. Wähle sie einzeln noch mal aus.',
      one:
          'Zwei Dateien hatten denselben Namen, deshalb kam nur eine an. Wähle die andere noch mal aus.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die App wurde gesperrt, bevor $count Dateien fertig waren. Wähle sie noch mal aus.',
      one:
          'Die App wurde gesperrt, bevor 1 Datei fertig war. Wähle sie noch mal aus.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Sende sie jetzt.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Nur $name kann sie öffnen, jede einmal.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Nur $name kann sie öffnen.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Für $name verschließen';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Dateien von $name öffnen';
  }

  @override
  String get queueLockingWithPassword => 'Mit Passwort verschließen';

  @override
  String get queueOpeningWithPassword => 'Mit Passwort öffnen';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count übrig',
      one: '1 übrig',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'Wartet';

  @override
  String get queueGoesOn =>
      'Du kannst diese Seite verlassen. Alles läuft weiter.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien verschlossen',
      one: '1 Datei verschlossen',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien geöffnet',
      one: '1 Datei geöffnet',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nicht erledigt',
      one: '1 nicht erledigt',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Diese Ergebnisse ausblenden';

  @override
  String get queueStoppedBeforeLock => 'Vor dem Verschließen gestoppt.';

  @override
  String get queueTakeOffTitle => 'Von der Liste nehmen?';

  @override
  String queueTakeOffLine(String name) {
    return 'Von $name wartet noch mehr aufs Öffnen. Danach könnte sich das hier oder etwas Älteres, das nicht hier ist, nicht mehr öffnen lassen.';
  }

  @override
  String get queueKeepOnList => 'Behalten';

  @override
  String get queueTakeOff => 'Entfernen';
}
