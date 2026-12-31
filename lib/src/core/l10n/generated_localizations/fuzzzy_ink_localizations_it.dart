// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class FuzzzyInkLocalizationsIt extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Indietro';

  @override
  String get failedToCreateChat =>
      'Impossibile aggiungere la persona. Riprova.';

  @override
  String get failedToReadAcceptance => 'Impossibile leggere la conferma.';

  @override
  String get deleteChat => 'Rimuovi persona';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get copiedToTheClipboard => 'Copiato negli appunti.';

  @override
  String get copy => 'Copia';

  @override
  String get share => 'Condividi';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Vuoi rimuovere $personName?';
  }

  @override
  String get failedToGetAcceptance => 'Impossibile ottenere la conferma.';

  @override
  String get errorPickingFiles => 'Errore nella selezione dei file.';

  @override
  String get loading => 'Caricamento';

  @override
  String get failedToProcessFiles => 'Impossibile elaborare i file';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Hai già qualcuno con questo nome.';

  @override
  String get open => 'Apri';

  @override
  String get dropFilesHere => 'Trascina i file qui';

  @override
  String get basicEncryption => 'Crittografia di base';

  @override
  String get customKey => 'Chiave personalizzata';

  @override
  String get enterYourSecretKey => 'Inserisci la tua chiave segreta';

  @override
  String get textToEncryptDecrypt => 'Testo da cifrare o decifrare';

  @override
  String get encryptText => 'Cifra testo';

  @override
  String get decryptText => 'Decifra testo';

  @override
  String get result => 'Risultato';

  @override
  String get processSelectedFiles => 'Elabora i file selezionati';

  @override
  String get pleaseEnterAKey => 'Inserisci una chiave';

  @override
  String get pleaseSelectFilesToProcess => 'Seleziona i file da elaborare';

  @override
  String get anUnknownErrorOccurred => 'Si è verificato un errore sconosciuto';

  @override
  String get textAndKeyCannotBeEmpty =>
      'Testo e chiave non possono essere vuoti';

  @override
  String get encryptionFailed => 'Cifratura non riuscita';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Testo cifrato e chiave non possono essere vuoti';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Decifratura non riuscita. Controlla la chiave o il testo cifrato.';

  @override
  String get next => 'Avanti';

  @override
  String get settings => 'Impostazioni';

  @override
  String get invalidLink => 'Questo link non è valido o è danneggiato.';

  @override
  String get alreadyConnected => 'Già collegati!';

  @override
  String get cantAcceptOwnInvitation =>
      'Non puoi accettare il tuo stesso invito.';

  @override
  String get chatNotFoundForAcceptance =>
      'Questa conferma non corrisponde a nessun invito che hai inviato.';

  @override
  String get failedToProcessAcceptance =>
      'Impossibile leggere questo link di conferma.';

  @override
  String get vaultUntitled => 'Senza titolo';

  @override
  String get vaultSave => 'Salva';

  @override
  String get vaultPasswords => 'Password';

  @override
  String get vaultNotes => 'Note';

  @override
  String get vaultFiles => 'File';

  @override
  String get vaultFileLabel => 'File';

  @override
  String get vaultAll => 'Tutto';

  @override
  String get vaultPasswordLabel => 'Password';

  @override
  String get vaultNoteLabel => 'Nota';

  @override
  String get vaultIncorrectPassword => 'Password errata';

  @override
  String get vaultForgotPassword =>
      'Hai dimenticato la password? I tuoi dati sono cifrati e non possono essere recuperati.';

  @override
  String get unknownError => 'Errore sconosciuto';

  @override
  String get keyStrengthWeak => 'Debole (troppo corta)';

  @override
  String get keyStrengthModerate =>
      'Media (prova ad aggiungere numeri o lettere)';

  @override
  String get keyStrengthStrong => 'Forte';

  @override
  String get keyStrengthGood => 'Buona';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Elaborazione: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Elaborazione non riuscita';

  @override
  String get chatUnlockTitle => 'Sblocca Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Password errata';

  @override
  String get chatAuthUnlock => 'Sblocca';

  @override
  String get chatAuthResecuringKeys =>
      'Aggiornamento della protezione delle chiavi…';

  @override
  String get benchmarkFileEncryption => 'Benchmark sigillo file (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Sigilla e apre un file di prova da 64 MiB e mostra i MB/s';

  @override
  String get benchmarkResult => 'Risultato del benchmark';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Cifratura: $encrypt MB/s · Decifratura: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (non inclusi nei MB/s)\n$device · build $buildMode';
  }

  @override
  String get close => 'Chiudi';

  @override
  String get chatAuthPasswordTooWeak =>
      'La password è troppo debole. Usane una più lunga con lettere, numeri e simboli.';

  @override
  String get accessPasswordFirst => 'Scrivi prima una password.';

  @override
  String get biometricNotStrongEnough =>
      'L\'impronta o lo sblocco col volto su questo dispositivo non sono abbastanza sicuri per proteggere la tua password. Continua a sbloccare con la password.';

  @override
  String get biometricNotTurnedOn => 'Lo sblocco rapido non è stato attivato.';

  @override
  String get vaultBiometricInvalidated =>
      'L\'impronta o il volto sono cambiati, quindi lo sblocco rapido è stato disattivato. Riattivalo in Impostazioni.';

  @override
  String get invitationAlreadyUsed => 'Questo invito è già stato usato.';

  @override
  String get invalidInvitation => 'Questo invito non è valido o è danneggiato.';

  @override
  String get invalidAcceptance =>
      'Questa conferma non è valida o è danneggiata.';

  @override
  String get wrongChatBlob => 'Questo appartiene a un\'altra persona.';

  @override
  String get corruptBlob => 'Questo non è un messaggio sigillato valido.';

  @override
  String get safetyNumberTitle => 'Numero di sicurezza';

  @override
  String safetyNumberVersion(int version) {
    return 'Versione $version. Se l\'altra persona vede un\'altra versione, o nessuna, aggiornate entrambe le app prima di confrontare.';
  }

  @override
  String get wrongPasswordFile => 'Password errata: non apre questo file.';

  @override
  String get fileStillArriving =>
      'Questo file è ancora in scrittura: aspetta che arrivi del tutto, poi riprova.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Questo file non si può aprire; chiedi a chi l\'ha inviato di inviarlo di nuovo.';

  @override
  String get basicsWrongPassword => 'Chiave errata: non apre questo testo.';

  @override
  String get forwardSecrecyTitle =>
      'Si apre una sola volta, su questo dispositivo';

  @override
  String get forwardSecrecyNotice =>
      'Ogni messaggio sigillato può essere aperto una sola volta, solo su questo dispositivo. La tua cronologia resta nell\'app: esporta un archivio per farne un backup. Un nuovo dispositivo non può leggere i vecchi messaggi.';

  @override
  String get aboutEncryptionTitle => 'Informazioni sulla crittografia';

  @override
  String get aboutEncryptionHistoryTitle =>
      'La tua cronologia su questo dispositivo';

  @override
  String get aboutEncryptionBodyHistory =>
      'Ogni testo che sigilli o apri è conservato nell\'app, sigillato per ogni persona con una chiave che ha solo questo dispositivo. La tua password principale protegge ogni chiave: senza di essa o la tua chiave di recupero, niente di ciò che è conservato qui può essere aperto. La mia cassaforte si apre con la password principale o con una password propria; darle una password propria le assegna anche una nuova chiave e una nuova chiave di recupero. I file sono conservati allo stesso modo: l\'app tiene solo il file sigillato e lo sblocca per il momento in cui lo apri, lo salvi o lo condividi. Un file che salvi o condividi è tuo: esce dall\'app come un normale file, quindi proteggilo come qualsiasi altro file. L\'app si blocca da sola dopo il tempo di inattività che scegli e quando resta in background per un po\'. Se attivi l\'impronta o lo sblocco col volto, la tua password viene salvata su questo dispositivo così che l\'impronta o il volto possano sbloccarla.';

  @override
  String get aboutEncryptionWindowTitle => 'Apri in ordine';

  @override
  String get aboutEncryptionBodyWindow =>
      'L\'app conserva le chiavi dei messaggi saltati, ma non senza limiti. Un messaggio indietro di oltre 63 messaggi rispetto al più recente di quella persona che hai già aperto non può più essere aperto (l\'app dice che è troppo vecchio), e non vengono conservati più di 40 messaggi saltati alla volta. Non puoi aprire nemmeno i messaggi che hai inviato tu; per questo l\'app conserva ciò che hai inviato.';

  @override
  String get aboutEncryptionLinksTitle => 'Link dei messaggi';

  @override
  String get aboutEncryptionBodyLinks =>
      'Un link contiene solo il messaggio sigillato, dopo il simbolo #, la parte che un browser non invia mai a nessun server. Un link non apre mai nulla da solo: l\'app mostra da chi arriva e lo apre solo quando tocchi Apri. Un link di conferma ti collega solo quando tocchi Collega.';

  @override
  String get aboutEncryptionErrorsTitle => 'Cosa significano gli errori';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Già aperto”: questo messaggio è già stato aperto su questo dispositivo, oppure la sua chiave monouso non c\'è più (sono stati saltati più di 40 messaggi prima di questo, oppure la conversazione è andata avanti di diversi scambi da allora), quindi non potrà mai essere letto qui. “Non è un messaggio sigillato valido”: è danneggiato, incompleto o appartiene a un\'altra persona; l\'app non può distinguere tra questi casi. “Troppo vecchio”: è indietro di oltre 63 messaggi rispetto al più recente di quella persona che hai già aperto. “Chiave errata” / “Password errata” (Crittografia di base): la chiave o la password non corrisponde, oppure il testo o il file è danneggiato; l\'app non può distinguere neanche questi casi. Per i file, una ricezione che fallisce o viene annullata dopo essere iniziata ha già usato la chiave monouso del file: chiedi a chi l\'ha inviato di inviarlo di nuovo.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Ogni persona con cui ti colleghi ha quattro immagini di sicurezza e un numero di sicurezza di 60 cifre, ricavati entrambi dalle chiavi di identità dei due dispositivi. Ditevi le immagini al telefono o confrontate il numero a voce o di persona: se corrispondono, nessuno si è messo in mezzo quando vi siete collegati. Chi ha accettato l\'invito vede le immagini dopo il primo messaggio di chi l\'ha inviato. “Controllo fatto” è un tuo promemoria per ricordare che l\'hai fatto: l\'app non può controllarlo al posto tuo.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Sotto il cofano';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'I messaggi usano il double ratchet di Olm (vodozemac, verificato in modo indipendente): una chiave nuova per ogni messaggio, ed è per questo che un messaggio sigillato si apre una sola volta. I file vengono sigillati a blocchi con XChaCha20-Poly1305; un file danneggiato viene rifiutato e non resta nulla sul disco. Le password passano da Argon2id. Le tue chiavi segrete restano nel nucleo nativo dell\'app e non vengono mai inviate da nessuna parte. Non c\'è una versione web: il nucleo è codice nativo.';

  @override
  String get alreadyReceived =>
      'Questo file è già stato ricevuto su questo dispositivo: non può essere aperto una seconda volta.';

  @override
  String get fileTooOld =>
      'Questo file è troppo vecchio per essere aperto: prima sono stati aperti molti messaggi più recenti.';

  @override
  String get fileCorrupt =>
      'Questo non è un file sigillato valido: è danneggiato, incompleto o arriva da un\'altra persona.';

  @override
  String get fileCancelled =>
      'La ricezione è stata annullata: ora questo file non può essere aperto su questo dispositivo; chiedi a chi l\'ha inviato di mandarlo di nuovo.';

  @override
  String get exportChatArchiveFailed =>
      'Impossibile salvare la cronologia come file.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Non c\'è ancora nessuna cronologia da salvare.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Sblocca prima Fuzzzy Ink: la tua cronologia non può essere letta finché l\'app è bloccata.';

  @override
  String get couldNotOpenFile => 'Impossibile aprire il file.';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get termsOfUse => 'Termini d\'uso';

  @override
  String get support => 'Assistenza';

  @override
  String get dataDeletion => 'Cancellare i tuoi dati';

  @override
  String get couldNotOpenLink => 'Impossibile aprire il link.';

  @override
  String get biometricUnlockChats =>
      'Conferma che sei tu per sbloccare Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Conferma che sei tu per aprire La mia cassaforte';

  @override
  String get biometricUnlockVaultTitle => 'Apri La mia cassaforte';

  @override
  String get biometricSavePassword =>
      'Conferma che sei tu per attivare lo sblocco rapido';

  @override
  String get vaultMoveUnfinishedTitle =>
      'La mia cassaforte non è stata spostata';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Non è stato possibile spostare La mia cassaforte nel suo spazio protetto nell\'app. Non è stato cancellato nulla. Chiudi e riapri l\'app per riprovare.';

  @override
  String get copyRefused => 'Si può copiare solo testo sigillato.';

  @override
  String get vaultCopyPassword => 'Copia password';

  @override
  String get saveFile => 'Salva';

  @override
  String get fileSaved => 'Salvato.';

  @override
  String get couldNotSaveFile => 'Impossibile salvare il file.';

  @override
  String get unfuzzingFile => 'Apertura…';

  @override
  String get fileNoPreview =>
      'Questo file non può essere mostrato nell\'app. Salvalo per aprirlo con un\'altra app.';

  @override
  String get basicsFuzzedFilesTitle => 'File sigillati conservati nell\'app';

  @override
  String get masterPassword => 'Password principale';

  @override
  String get masterPasswordPreviousData =>
      'Questa versione usa una password principale. Persone, cronologia e La mia cassaforte della precedente versione di prova non possono essere aperte con questa password, quindi verranno rimosse. I file che hai salvato restano dove sono.';

  @override
  String get accessSetupInterrupted =>
      'L\'ultima volta la configurazione non si è conclusa. Se hai visto una chiave di recupero allora, non funzionerà. Ne riceverai una nuova.';

  @override
  String get masterPasswordFailed =>
      'Impossibile creare le tue chiavi. Riprova.';

  @override
  String get recoveryKeyTitle => 'Chiave di recupero';

  @override
  String get recoveryKeySaveFailed =>
      'La chiave di recupero non è stata salvata.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Chiave di recupero di Fuzzzy Ink\n\n$key\n\nSe dimentichi la password principale, questa chiave ti permette di impostarne una nuova. Conservala in un posto sicuro, lontano dal dispositivo. Senza la tua password o questa chiave di recupero, nessuno, nemmeno noi, può recuperare i tuoi dati.\n';
  }

  @override
  String get recoveryKeyField => 'Chiave di recupero';

  @override
  String get recoveryKeyTypo =>
      'Questa chiave di recupero ha un errore di battitura. Controlla ogni gruppo di quattro.';

  @override
  String get recoveryKeyWrong =>
      'Questa chiave di recupero non apre questa app.';

  @override
  String get chatUnlockErase => 'Cancella tutto e ricomincia';

  @override
  String get eraseTitle => 'Cancellare tutto?';

  @override
  String get eraseMessage =>
      'Le tue persone, la cronologia, La mia cassaforte e le impostazioni vengono rimosse per sempre da questo dispositivo. Non si può tornare indietro. I file che hai salvato restano dove sono.';

  @override
  String get eraseConfirm => 'Cancella tutto';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink non riesce a leggere l\'archivio sicuro delle chiavi di questo dispositivo, quindi l\'app resta bloccata. Riprova; se succede ancora, riavvia il dispositivo.';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get appLockNow => 'Blocca Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'L\'impostazione non è stata salvata.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Apri La mia cassaforte con la password principale';

  @override
  String get vaultRecoverySubmit => 'Apri La mia cassaforte';

  @override
  String get tabHome => 'Home';

  @override
  String get tabMySafe => 'La mia cassaforte';

  @override
  String get tabSettings => 'Impostazioni';

  @override
  String get homeLockTitle => 'Sigilla';

  @override
  String get homeLockSubtitle => 'Per una persona';

  @override
  String get homeOpenTitle => 'Apri';

  @override
  String get homeOpenSubtitle => 'Quello che hai ricevuto';

  @override
  String get homePeople => 'Persone';

  @override
  String homePeopleCount(int count) {
    return 'Persone · $count';
  }

  @override
  String get homeAdd => 'Aggiungi';

  @override
  String get homeAddPerson => 'Aggiungi una persona';

  @override
  String get homeNoOneYet => 'Ancora nessuno';

  @override
  String get homeLoadError =>
      'Impossibile caricare le tue persone. Chiudi e riapri l\'app.';

  @override
  String get stepYouSendInvite => 'Tu invii un invito';

  @override
  String get stepTheyReply => 'L\'altra persona accetta';

  @override
  String get stepInviteSent => 'Invito inviato';

  @override
  String stepNameReplies(String name) {
    return '$name accetta';
  }

  @override
  String get stepLockForEachOther => 'Sigillate tra di voi';

  @override
  String stepsProgress(int step, int total) {
    return 'Passo $step di $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Passo $step di $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Fatto: $step';
  }

  @override
  String stepNext(String step) {
    return 'Prossimo: $step';
  }

  @override
  String get addSendInvite => 'Invia un invito';

  @override
  String get addYouStart => 'Inizi tu';

  @override
  String get addGotInvite => 'Ho ricevuto un invito';

  @override
  String get addTheyStarted => 'Ha iniziato l\'altra persona';

  @override
  String get chipWaitingForReply => 'In attesa di conferma';

  @override
  String get chipChecked => 'Controllo fatto';

  @override
  String get chipNotChecked => 'Controllo non fatto';

  @override
  String get personRowWaitingLine => 'Poi potrete sigillare tra di voi';

  @override
  String waitNoteReply(String name) {
    return 'Appena $name accetta, potrete sigillare messaggi tra di voi.';
  }

  @override
  String get waitNoteAnyWay =>
      'Invia l\'invito come preferisci, anche in pubblico. Rimane sicuro.';

  @override
  String get linkWhy => 'Perché?';

  @override
  String get linkHow => 'Come?';

  @override
  String get linkMore => 'Di più';

  @override
  String get linkOpensExplanation => 'Apre una spiegazione';

  @override
  String get gotIt => 'Capito';

  @override
  String get infoNoResetTitle => 'Perché non si può reimpostare?';

  @override
  String get infoNoResetLine1 =>
      'La tua password non lascia mai questo telefono.';

  @override
  String get infoNoResetLine2 =>
      'Noi non possiamo vederla, quindi nessuno può reimpostarla.';

  @override
  String get infoNoResetLine3 =>
      'La tua chiave di recupero è l\'unica chiave di riserva.';

  @override
  String get infoRecoveryKeyTitle => 'La tua chiave di recupero';

  @override
  String get infoRecoveryKeyLine1 =>
      'La tua chiave di riserva se dimentichi la password.';

  @override
  String get infoRecoveryKeyLine2 =>
      'Apre Fuzzzy Ink, e anche La mia cassaforte.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Stampala o salvala fuori da questo telefono. Chi ha questa chiave e il tuo telefono può aprire tutto.';

  @override
  String get infoOpensOnceTitle => 'Perché una sola volta?';

  @override
  String get infoOpensOnceLine1 => 'Ogni contenuto sigillato ha la sua chiave.';

  @override
  String get infoOpensOnceLine2 =>
      'Aprirlo consuma la chiave, su qualsiasi telefono.';

  @override
  String get infoOpensOnceLine3 =>
      'Una copia resta nella tua cronologia, sigillata.';

  @override
  String get infoSafeAnywhereTitle => 'Sicuro da inviare ovunque';

  @override
  String get infoSafeAnywhereLine1 => 'Un invito non può aprire nulla.';

  @override
  String get infoSafeAnywhereLine2 => 'Solo la sua conferma vi collega.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Poi controllate le immagini insieme, così sai che è davvero la persona giusta.';

  @override
  String get infoCheckNumbersTitle => 'Perché controllare i numeri?';

  @override
  String get infoCheckNumbersLine1 =>
      'Chiunque abbia visto il tuo invito potrebbe accettarlo.';

  @override
  String get infoCheckNumbersLine2 =>
      'Stessi numeri su entrambi i telefoni: nessuno si è messo in mezzo.';

  @override
  String get infoFilesTitle => 'Dove vanno i file?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink conserva solo la copia sigillata.';

  @override
  String get infoFilesLine2 =>
      'Apri mostra il file qui. Non viene salvato nulla.';

  @override
  String get infoFilesLine3 =>
      'Salva ti dà una copia normale. Da quel momento tocca a te proteggerla.';

  @override
  String get infoNoCopyingTitle => 'Perché non si può copiare?';

  @override
  String get infoNoCopyingLine1 => 'Quello che apri resta dentro Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Puoi copiare solo il testo sigillato. È al sicuro ovunque.';

  @override
  String get infoPasswordLockingTitle => 'Sigillare con password';

  @override
  String get infoPasswordLockingLine1 =>
      'Chiunque abbia la password può aprirlo.';

  @override
  String get infoPasswordLockingLine2 =>
      'Di\' la password a voce. Non inviarla mai insieme al contenuto sigillato.';

  @override
  String get infoSafePasswordTitle => 'Una password solo per la cassaforte';

  @override
  String get infoSafePasswordLine1 => 'Una password in più da ricordare.';

  @override
  String get infoSafePasswordLine2 =>
      'Dimenticata? La tua chiave di recupero apre anche La mia cassaforte.';

  @override
  String get tagNoCopyNoScreenshots => 'Niente copia · niente screenshot';

  @override
  String get tagNoCopy => 'Niente copia';

  @override
  String get lockWhoTitle => 'Per chi è?';

  @override
  String get lockWithPassword => 'Sigilla con password';

  @override
  String get lockNoInviteNeeded => 'Non serve un invito';

  @override
  String get lockAddPersonFirst => 'Aggiungi prima una persona';

  @override
  String get orDivider => 'oppure';

  @override
  String get openWhatYouGot => 'Apri quello che hai ricevuto';

  @override
  String get openPasteIt => 'Incolla';

  @override
  String get openPasteItHint => 'Testo sigillato, invito o conferma';

  @override
  String get openLinksTip =>
      'I link e i codici QR arrivano qui. Non si apre nulla finché non tocchi Apri.';

  @override
  String get openNothingToPaste =>
      'Niente da incollare. Copia prima il testo sigillato.';

  @override
  String get openLockedWithPassword => 'Sigillato con password';

  @override
  String get lockStepWho => 'Chi';

  @override
  String get lockStepWhat => 'Cosa';

  @override
  String lockForName(String name) {
    return 'Sigilla per $name';
  }

  @override
  String get lockKindMessage => 'Messaggio';

  @override
  String get lockKindFile => 'File';

  @override
  String get lockWriteMessageHint => 'Scrivi il tuo messaggio…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Solo $name può aprirlo, una sola volta.';
  }

  @override
  String get lockChooseFile => 'Scegli file';

  @override
  String get lockDropHint => 'O trascinali qui su un computer';

  @override
  String get lockChangeFile => 'Cambia';

  @override
  String get lockPasswordLabel => 'Password per questo';

  @override
  String get lockSayPassword => 'Di\' la password a voce. Non inviarla.';

  @override
  String get lockAction => 'Sigilla';

  @override
  String get lockWriteSomethingFirst => 'Scrivi prima qualcosa.';

  @override
  String get lockChooseFileFirst => 'Scegli prima un file.';

  @override
  String get lockPasswordNotGood => 'Deve raggiungere Buona.';

  @override
  String get lockFailed => 'Impossibile sigillarlo. Riprova.';

  @override
  String get lockStoppedNothingKept => 'Interrotto. Non è stato salvato nulla.';

  @override
  String get workingLocking => 'Sto sigillando';

  @override
  String get workingOpening => 'Sto aprendo';

  @override
  String get workingStarting => 'Avvio…';

  @override
  String get workingPause => 'Metti in pausa';

  @override
  String get workingGoOn => 'Continua';

  @override
  String get workingPaused => 'In pausa';

  @override
  String lockedForName(String name) {
    return 'Sigillato per $name';
  }

  @override
  String get lockedWithPassword => 'Sigillato con password';

  @override
  String get lockedNowSendIt => 'Ora invialo.';

  @override
  String get lockedSentToShareMenu => 'Inviato al tuo menu di condivisione.';

  @override
  String get lockedShareAgain => 'Condividi di nuovo';

  @override
  String get lockedCopyText => 'Copia il testo sigillato';

  @override
  String get lockedSaveFile => 'Salva il file sigillato';

  @override
  String get flowDone => 'Fatto';

  @override
  String get openChooseFile => 'Scegli file';

  @override
  String get openChooseFileHint => 'Uno o più file .fuzz';

  @override
  String get openReading => 'Lettura…';

  @override
  String openLinkTitle(String name) {
    return 'Vuoi aprire il messaggio di $name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Vuoi aprire il file di $name?';
  }

  @override
  String get openLinkLine =>
      'Si apre una sola volta, poi resta nella tua cronologia con questa persona.';

  @override
  String get openLinkOpen => 'Apri';

  @override
  String get openLinkNotNow => 'Non ora';

  @override
  String replyLinkTitle(String name) {
    return 'Vuoi collegarti con $name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Collegati solo se $name ti ha inviato questa conferma.';
  }

  @override
  String get replyLinkConnect => 'Collega';

  @override
  String get linkWaitsForSafe =>
      'C\'è un link in attesa. Si apre quando esci da questo elemento della cassaforte.';

  @override
  String get fileWaitsForSafe =>
      'C\'è un file in attesa. Si apre quando esci da questo elemento della cassaforte.';

  @override
  String openedFromName(String name) {
    return 'Da $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Adesso · salvato nella cronologia con $name';
  }

  @override
  String get openedWithPassword => 'Aperto con password';

  @override
  String get openedNotKept => 'Adesso · non salvato';

  @override
  String openedInHistoryNow(String name) {
    return 'Ora è nella cronologia con $name.';
  }

  @override
  String get openedSaveTip => 'Salva crea una copia normale. Poi è tua.';

  @override
  String get openPasswordTitle => 'Qual è la password?';

  @override
  String get openPasswordLabel => 'Password';

  @override
  String get openPasswordWrong =>
      'Con questa non si apre. Controllala e riprova.';

  @override
  String get openErrorAlreadyTitle => 'Già aperto';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Ogni contenuto sigillato si apre una sola volta. È nella cronologia con $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Non viene dalle tue persone';

  @override
  String get openErrorNotYoursLine => 'Chiedi prima un invito.';

  @override
  String get openErrorDamagedTitle => 'Non si può aprire';

  @override
  String get openErrorDamagedLine =>
      'Potrebbe essere incompleto, troppo vecchio o per qualcun altro. Chiedi di sigillarlo di nuovo.';

  @override
  String get openErrorOldTitle => 'Troppo vecchio per aprirlo';

  @override
  String openErrorOldLine(String name) {
    return 'Chiedi a $name di sigillarlo di nuovo.';
  }

  @override
  String get openErrorNewerTitle =>
      'Serve una versione più recente di Fuzzzy Ink';

  @override
  String get openErrorNewerLine => 'Aggiorna l\'app, poi riprova.';

  @override
  String get openErrorOwnTitle => 'Questo è il tuo invito';

  @override
  String get openErrorOwnLine => 'Invialo all\'altra persona.';

  @override
  String get openErrorConnectedTitle => 'Già collegati';

  @override
  String openErrorConnectedLine(String name) {
    return 'Tu e $name siete già collegati.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Questo non è di Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Apri un testo sigillato, un invito o una conferma.';

  @override
  String get openErrorArrivingTitle => 'Ancora in arrivo';

  @override
  String get openErrorArrivingLine =>
      'Aspetta che il file sia arrivato del tutto, poi riprova.';

  @override
  String get openErrorResendTitle => 'Questo file non si è aperto';

  @override
  String get openErrorResendLine =>
      'Ora non può aprirsi su questo telefono. Chiedi di inviartelo di nuovo.';

  @override
  String openErrorGoToName(String name) {
    return 'Vai da $name';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Impossibile aprirlo. Riprova.';

  @override
  String get shareTitleInvite => 'Condividi l\'invito';

  @override
  String get shareTitleReply => 'Condividi la conferma';

  @override
  String get shareTitleMessage => 'Condividi il messaggio sigillato';

  @override
  String get shareTitleFile => 'Condividi il file sigillato';

  @override
  String get shareLineInvite => 'Come vuoi. Anche in pubblico.';

  @override
  String get shareLineReply => 'Come preferisci.';

  @override
  String shareLineForName(String name) {
    return 'Solo $name può aprirlo.';
  }

  @override
  String get shareLinePassword => 'Serve la password.';

  @override
  String get shareSendLink => 'Invia un link';

  @override
  String get shareSendLinkHint => 'Si apre nell\'app';

  @override
  String get shareShowQr => 'Mostra un codice QR';

  @override
  String get shareShowQrHint => 'L\'altra persona lo scansiona';

  @override
  String get shareSendFile => 'Invia come file';

  @override
  String get shareSendFileHint => 'Un piccolo file';

  @override
  String get shareCopyText => 'Copia come testo';

  @override
  String get shareCopyTextHint => 'Resta sigillato ovunque';

  @override
  String get shareCopiedStaysLocked => 'Copiato. Resta sigillato.';

  @override
  String get qrLabelInvite => 'Il tuo invito';

  @override
  String get qrLabelReply => 'La tua conferma';

  @override
  String get qrLabelMessage => 'Messaggio sigillato';

  @override
  String qrLetNameScan(String name) {
    return 'Fallo scansionare a $name.';
  }

  @override
  String get qrLetThemScan => 'Fallo scansionare all\'altra persona.';

  @override
  String get qrSafeToShowAnyone =>
      'È sicuro mostrarlo a chiunque. Solo la sua conferma vi collega.';

  @override
  String get qrOnlyRightPerson => 'Mostralo solo alla persona giusta.';

  @override
  String get historyYouLockedMessage => 'Hai sigillato un messaggio';

  @override
  String get historyYouOpenedMessage => 'Hai aperto un messaggio';

  @override
  String historyYouLockedFile(String file) {
    return 'Hai sigillato $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Hai aperto $file';
  }

  @override
  String get historyTapToRead => 'tocca per leggere';

  @override
  String get historyTapToSee => 'tocca per vedere';

  @override
  String get fileCardLocked => 'Sigillato';

  @override
  String get fileCardKeptInSafe => 'Conservato sigillato nella cassaforte';

  @override
  String get lockedPreviewLabel => 'Versione sigillata · sicura da inviare';

  @override
  String get confirmCopied => 'Copiato';

  @override
  String get confirmHandedOver => 'Passato a un\'altra app';

  @override
  String get safetyGridLabel => 'Numeri di sicurezza';

  @override
  String lockoutWaitLeft(String time) {
    return 'Aspetta $time';
  }

  @override
  String get settingsLookAndLanguage => 'Aspetto e lingua';

  @override
  String get settingsLook => 'Aspetto';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get lookLikeMyPhone => 'Come il mio telefono';

  @override
  String get lookLight => 'Chiaro';

  @override
  String get lookDark => 'Scuro';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Piccoli personaggi fanno la guardia alla tua cassaforte e ai tuoi sigilli. Solo per gioco.';

  @override
  String get fuzzzyCastOn =>
      'Fuzzzy Cast è attivo. Le tue guardie sono di vedetta.';

  @override
  String get softSounds => 'Suoni delicati';

  @override
  String get safeLockedTitle => 'La mia cassaforte è bloccata';

  @override
  String get safeLockButton => 'Blocca La mia cassaforte';

  @override
  String get safeOpensWithMaster => 'Si apre con la password principale.';

  @override
  String get safeOpensWithOwn => 'Si apre con la password della cassaforte.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Apri con Face ID',
        'touchId': 'Apri con Touch ID',
        'fingerprint': 'Apri con l\'impronta',
        'face': 'Apri con lo sblocco col volto',
        'other': 'Apri con l\'impronta o il volto',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Usa la password principale';

  @override
  String get safeUseSafePassword => 'Usa la password della cassaforte';

  @override
  String get safePasswordField => 'Password della cassaforte';

  @override
  String get safeOpenButton => 'Apri La mia cassaforte';

  @override
  String get safeUseRecoveryKey => 'Usa la chiave di recupero';

  @override
  String get safeWrongPassword => 'Non è giusta. Riprova.';

  @override
  String get safeTooManyTries => 'Troppi tentativi.';

  @override
  String get safeCouldNotOpen =>
      'Impossibile aprire La mia cassaforte. Riprova.';

  @override
  String get safeRecoveryTitle => 'Digita la tua chiave di recupero';

  @override
  String get safeRecoveryLine => 'Spazi e maiuscole non contano.';

  @override
  String get safeRecoveryNoKey => 'Niente chiave? Allora nulla può aprirla.';

  @override
  String get safeRecoveryNewPassword => 'Nuova password della cassaforte';

  @override
  String get safeSearch => 'Cerca';

  @override
  String get safeAllGroups => 'Tutti i gruppi';

  @override
  String get safeNewGroup => 'Nuovo gruppo';

  @override
  String get safeEmptyTitle => 'Ancora niente qui';

  @override
  String get safeEmptyLine => 'Tocca Aggiungi.';

  @override
  String get safeNothingFound => 'Nessun risultato';

  @override
  String get safeTryAnotherWord => 'Prova un\'altra parola.';

  @override
  String get safeLoadError =>
      'Impossibile caricare La mia cassaforte. Bloccala e aprila di nuovo.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Si blocca da sola dopo $minutes minuti di inattività';
  }

  @override
  String get safeAdd => 'Aggiungi';

  @override
  String get safeAddTitle => 'Aggiungi alla cassaforte';

  @override
  String get safeUsername => 'Nome utente o email';

  @override
  String get safeWebsite => 'Sito web';

  @override
  String get safeNotes => 'Note';

  @override
  String get safeShowPassword => 'Mostra password';

  @override
  String get safeHidePassword => 'Nascondi password';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Copiato · si cancella tra $seconds s';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Le password copiate si cancellano dopo $seconds secondi.';
  }

  @override
  String get safeCleared => 'Cancellato.';

  @override
  String get safeCopyOff => 'La copia è disattivata in Impostazioni.';

  @override
  String get safeGroup => 'Gruppo';

  @override
  String get safeNoGroup => 'Nessun gruppo';

  @override
  String get safeMove => 'Sposta';

  @override
  String get safeEdit => 'Modifica';

  @override
  String safeMoreFor(String title) {
    return 'Altro per $title';
  }

  @override
  String get safeSaveTip => 'Salva crea una copia normale. Poi è tua.';

  @override
  String get safeMoveToGroup => 'Sposta in un gruppo';

  @override
  String safeDeleteTitle(String title) {
    return 'Vuoi eliminare $title?';
  }

  @override
  String get safeDeleteLine =>
      'Sparisce dalla cassaforte per sempre. Non si può annullare.';

  @override
  String get safeDeleted => 'Eliminato dalla cassaforte.';

  @override
  String safeMovedTo(String group) {
    return 'Spostato in $group.';
  }

  @override
  String get safeMovedOut => 'Rimosso dal gruppo.';

  @override
  String get safeSaved => 'Salvato nella cassaforte.';

  @override
  String get safeItemLoadFailed => 'Impossibile aprire. Riprova.';

  @override
  String get safeSaveFailed => 'Impossibile salvare. Riprova.';

  @override
  String get safeGroupName => 'Nome del gruppo';

  @override
  String get safeGroupHint => 'es. Famiglia';

  @override
  String get safeAddGroup => 'Aggiungi gruppo';

  @override
  String get safeNewPasswordTitle => 'Nuova password';

  @override
  String get safeNewNoteTitle => 'Nuova nota';

  @override
  String get safeNewFileTitle => 'Nuovo file';

  @override
  String get safeTitle => 'Titolo';

  @override
  String get safeTitleHintPassword => 'es. App della banca';

  @override
  String get safeTitleHintNote => 'es. Numero di passaporto';

  @override
  String get safeTitleHintFile => 'es. Assicurazione casa';

  @override
  String get safeOptional => 'facoltativo';

  @override
  String get safeNoteHint => 'Qualsiasi cosa da tenere al sicuro';

  @override
  String get safeChooseFile => 'Scegli un file';

  @override
  String get safeOriginalStays => 'L\'originale resta dov\'è.';

  @override
  String get safeChangeFile => 'Cambia';

  @override
  String get safeChooseFileFirst => 'Prima scegli un file.';

  @override
  String get accessWelcomeLine =>
      'Sigillalo. Solo l\'altra persona può aprirlo.';

  @override
  String get accessWelcomeTag => 'Nessun account · nulla va online';

  @override
  String get accessStart => 'Inizia';

  @override
  String get accessHowItWorks => 'Come funziona';

  @override
  String get accessHowAddPerson => 'Aggiungi una persona';

  @override
  String get accessHowLockForThem => 'Sigilla per lei';

  @override
  String get accessHowTheyOpenOnce => 'Lo apre, una sola volta';

  @override
  String get accessWhyOnce => 'Perché una sola volta?';

  @override
  String get accessHowTip =>
      'Una sola password principale protegge tutto. La crei subito dopo.';

  @override
  String get accessContinue => 'Continua';

  @override
  String get accessStepPassword => 'Password';

  @override
  String get accessMakeMasterPassword => 'Crea una password principale';

  @override
  String get accessTypeItAgain => 'Scrivila di nuovo';

  @override
  String get accessNoResetBold => 'Non si può reimpostare.';

  @override
  String get accessNoResetLine =>
      'Se perdi la password e la chiave di recupero, perdi tutto.';

  @override
  String get accessUnderstandNoAccess =>
      'Ho capito: senza password e senza chiave non posso accedere.';

  @override
  String get accessPasswordsDontMatch => 'Non coincidono ancora.';

  @override
  String get accessStrengthWeak => 'Debole';

  @override
  String get accessStrengthFair => 'Discreta';

  @override
  String get accessStrengthGood => 'Buona';

  @override
  String get accessStrengthStrong => 'Forte';

  @override
  String get accessStrengthHintEmpty => 'Consiglio: qualche parola a caso.';

  @override
  String get accessStrengthHintWeak => 'Falla più lunga.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Facile da indovinare. Qualche parola a caso è più sicura. Puoi comunque usarla.';

  @override
  String get accessStrengthHintFair => 'Aggiungi qualche altra parola.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Potrebbe essere più sicura. Aggiungi qualche altra parola. Puoi comunque usarla.';

  @override
  String get accessStrengthHintGood => 'Difficile da indovinare.';

  @override
  String get accessStrengthHintStrong => 'Molto difficile da indovinare.';

  @override
  String accessStrengthLabel(String level) {
    return 'Sicurezza della password: $level';
  }

  @override
  String get accessShowPassword => 'Mostra password';

  @override
  String get accessHidePassword => 'Nascondi password';

  @override
  String get accessYourRecoveryKey => 'La tua chiave di recupero';

  @override
  String get accessRecoverySpare =>
      'La tua chiave di riserva, se dimentichi la password.';

  @override
  String get accessPrint => 'Stampa';

  @override
  String get accessSaveAsFile => 'Salva su file';

  @override
  String get accessSaved => 'Salvato';

  @override
  String get accessKeepOffPhone =>
      'Tienila fuori da questo telefono. Chiunque l\'abbia può aprire tutto.';

  @override
  String get accessKeptItSafe => 'L\'ho messa al sicuro';

  @override
  String get accessSkipForNow => 'Salta per ora';

  @override
  String get accessSkipKeyTitle => 'Saltare la chiave di recupero?';

  @override
  String get accessSkipKeyMessage =>
      'Senza questa chiave, se dimentichi la password perdi tutto. Puoi crearne una più tardi in Impostazioni.';

  @override
  String get accessSkipKeyKeep => 'Conservala ora';

  @override
  String get accessSkipKeyAnyway => 'Salta comunque';

  @override
  String get accessPrintPreview => 'Anteprima di stampa';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · chiave di recupero';

  @override
  String get accessPrintLine1 =>
      'Apre Fuzzzy Ink e La mia cassaforte se dimentichi la password.';

  @override
  String get accessPrintLine2 =>
      'Chiunque abbia questa chiave e il tuo telefono può aprire tutto. Tienila lontana dal telefono.';

  @override
  String get accessPrintLine3 =>
      'Se perdi la password e questa chiave, non si può recuperare nulla.';

  @override
  String accessPrintMade(String date) {
    return 'Creata: $date. Una nuova chiave da Impostazioni disattiva questa.';
  }

  @override
  String get accessPrintHint =>
      'Si apre il menu di condivisione del telefono. Lì scegli “Stampa”, non “Salva in Foto” o un\'app cloud.';

  @override
  String get accessPrintHintIos =>
      'Scegli una stampante. La chiave va direttamente lì, senza salvare copie.';

  @override
  String get accessPrintHintMac =>
      'Si apre la finestra di stampa. Scegli la stampante, non “Salva come PDF”.';

  @override
  String get accessPrintFailed =>
      'Impossibile creare il foglio di stampa. Prova “Salva su file”.';

  @override
  String get accessStepQuickUnlock => 'Sblocco rapido';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Sbloccare con Face ID?',
        'touchId': 'Sbloccare con Touch ID?',
        'fingerprint': 'Sbloccare con l\'impronta?',
        'face': 'Sbloccare col volto?',
        'other': 'Sbloccare con l\'impronta o col volto?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Anche la tua password funziona sempre.';

  @override
  String get accessBioTip => 'Si blocca da sola dopo 5 minuti fuori dall\'app';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Usa Face ID',
        'touchId': 'Usa Touch ID',
        'fingerprint': 'Usa l\'impronta',
        'face': 'Usa lo sblocco col volto',
        'other': 'Usa impronta o volto',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Non ora';

  @override
  String get accessReadyTitle => 'Tutto pronto';

  @override
  String get accessAddFirstPerson => 'Aggiungi la prima persona';

  @override
  String get accessLookAround => 'Dai prima un\'occhiata';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink è bloccata';

  @override
  String get accessWrongPassword => 'Non è corretta. Riprova.';

  @override
  String get accessTooManyTries => 'Troppi tentativi.';

  @override
  String get accessForgotPassword => 'Password dimenticata?';

  @override
  String get accessLinkWaiting =>
      'C\'è un link in attesa. Sblocca per aprirlo.';

  @override
  String get accessFileWaiting =>
      'C\'è un file in attesa. Sblocca per aprirlo.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID è cambiato, quindi lo sblocco rapido è disattivato. Riattivalo in Impostazioni.',
        'touchId':
            'Touch ID è cambiato, quindi lo sblocco rapido è disattivato. Riattivalo in Impostazioni.',
        'fingerprint':
            'Le tue impronte sono cambiate, quindi lo sblocco rapido è disattivato. Riattivalo in Impostazioni.',
        'face':
            'Lo sblocco col volto è cambiato, quindi lo sblocco rapido è disattivato. Riattivalo in Impostazioni.',
        'other':
            'L\'impronta o il volto sono cambiati, quindi lo sblocco rapido è disattivato. Riattivalo in Impostazioni.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Un aggiornamento ha disattivato lo sblocco rapido per renderlo più sicuro. Riattivalo in Impostazioni.';

  @override
  String get accessRecoveryKeyHeader => 'Chiave di recupero';

  @override
  String get accessTypeRecoveryKey => 'Scrivi la chiave di recupero';

  @override
  String get accessSpacesDontMatter => 'Spazi e maiuscole non contano.';

  @override
  String get accessNoKeyNothing =>
      'Niente chiave? Allora nulla può aprire l\'app.';

  @override
  String get accessKeyTooShort => 'Una chiave di recupero ha 8 gruppi da 4.';

  @override
  String get accessKeyDoesntMatch =>
      'La chiave non corrisponde. Controlla ogni gruppo.';

  @override
  String get accessNewMasterPassword => 'Nuova password principale';

  @override
  String get accessKeyAccepted => 'Chiave accettata.';

  @override
  String get accessSaveNewPassword => 'Salva la nuova password';

  @override
  String get accessNewPasswordSaved => 'Nuova password principale salvata.';

  @override
  String get accessSettingsKeepingSafe => 'Tenere tutto al sicuro';

  @override
  String get accessChangeIt => 'Cambiala';

  @override
  String get accessMakeNewOne => 'Creane una nuova';

  @override
  String get accessNoKeyYet => 'Ancora nessuna';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Impronta',
        'face': 'Sblocco col volto',
        'other': 'Impronta o volto',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Non su questo dispositivo';

  @override
  String get accessLockTheApp => 'Blocca l\'app';

  @override
  String accessLockAfter(String time) {
    return 'Dopo $time';
  }

  @override
  String get accessLockNow => 'Blocca ora';

  @override
  String get accessLockAfterTitle => 'Blocca l\'app dopo';

  @override
  String get accessRightAway => 'Subito';

  @override
  String get accessOneMinute => '1 minuto';

  @override
  String get accessFiveMinutes => '5 minuti';

  @override
  String get accessFifteenMinutes => '15 minuti';

  @override
  String get accessOneHour => '1 ora';

  @override
  String get accessRecommended => 'consigliato';

  @override
  String get accessOpensWith => 'Si apre con';

  @override
  String get accessItsOwnPassword => 'La sua password';

  @override
  String get accessCopyPasswords => 'Copia password';

  @override
  String get accessClearsAfter30 => 'Si cancella dopo 30 secondi';

  @override
  String get accessOff => 'Disattivato';

  @override
  String get accessSoftSoundsSoon => 'In arrivo con un aggiornamento';

  @override
  String get accessHelp => 'Aiuto';

  @override
  String get accessHowFuzzzyInkWorks => 'Come funziona Fuzzzy Ink';

  @override
  String get accessPrivacyTermsSupport => 'Privacy, termini e supporto';

  @override
  String get accessOpensYourBrowser => 'Apre il browser';

  @override
  String get accessBrowserTip =>
      'Apre il browser. L\'app in sé non va mai online.';

  @override
  String get accessDeveloper => 'Sviluppatore';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · versione $version (build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Attiva Face ID',
        'touchId': 'Attiva Touch ID',
        'fingerprint': 'Attiva l\'impronta',
        'face': 'Attiva lo sblocco col volto',
        'other': 'Attiva impronta o volto',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Scrivi la password principale una volta.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID per La mia cassaforte',
        'touchId': 'Touch ID per La mia cassaforte',
        'fingerprint': 'Impronta per La mia cassaforte',
        'face': 'Sblocco col volto per La mia cassaforte',
        'other': 'Impronta o volto per La mia cassaforte',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Scrivi la password della cassaforte una volta.';

  @override
  String get accessTurnOn => 'Attiva';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID è attivo.',
        'touchId': 'Touch ID è attivo.',
        'fingerprint': 'L\'impronta è attiva.',
        'face': 'Lo sblocco col volto è attivo.',
        'other': 'Impronta o volto attivi.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Password della mia cassaforte';

  @override
  String get accessChangeMasterPassword => 'Cambia password principale';

  @override
  String get accessCurrentPassword => 'Password attuale';

  @override
  String get accessNewPassword => 'Nuova password';

  @override
  String get accessRecoveryKeepsWorking =>
      'La tua chiave di recupero continua a funzionare.';

  @override
  String get accessChangePassword => 'Cambia la password';

  @override
  String get accessMasterPasswordChanged => 'Password principale cambiata.';

  @override
  String get accessMakeNewKey => 'Crea una nuova chiave';

  @override
  String get accessOldKeyStops => 'La vecchia chiave smette di funzionare.';

  @override
  String get accessSafePasswordToo =>
      'La mia cassaforte ha una sua password. Inserisci anche quella, così la nuova chiave apre La mia cassaforte.';

  @override
  String get accessYourNewKey => 'La tua nuova chiave';

  @override
  String get accessNoPasswordNoKey =>
      'Senza password e senza chiave, niente accesso.';

  @override
  String get accessNewKeyKept => 'La tua nuova chiave di recupero è impostata.';

  @override
  String get accessSafeOpensWith => 'La mia cassaforte si apre con';

  @override
  String get accessSimplestRecommended => 'La più semplice. Consigliata.';

  @override
  String get accessOneMoreToRemember => 'Una in più da ricordare';

  @override
  String get accessSafePassword => 'Password della cassaforte';

  @override
  String get accessSaveSafePassword => 'Salva la password della cassaforte';

  @override
  String get accessSafeHasOwnPassword =>
      'La mia cassaforte ora ha una sua password.';

  @override
  String get accessSafeGetsNewKey =>
      'Poi ricevi una nuova chiave di recupero. Apre La mia cassaforte e la vecchia chiave smette di funzionare.';

  @override
  String get accessUseMasterPassword => 'Usa la password principale';

  @override
  String get accessSafeUsesMaster =>
      'La mia cassaforte si apre di nuovo con la tua password principale.';

  @override
  String get accessSafeNotMadeYet =>
      'La mia cassaforte non è ancora stata creata. Aprila una volta dalla sua scheda.';

  @override
  String get accessMasterPasswordToConfirm =>
      'La tua password principale, per confermare';

  @override
  String get accessHowOnceTitle => 'Ogni cosa si apre una sola volta';

  @override
  String get accessHowOnceBody =>
      'Aprirla consuma la sua chiave. Una copia resta nella tua cronologia.';

  @override
  String get accessHowHistoryTitle => 'La cronologia resta su questo telefono';

  @override
  String get accessHowHistoryBody =>
      'Sigillata con la tua password principale. Un nuovo telefono non può leggerla. Salva la cronologia di una persona come file per tenerne una copia.';

  @override
  String get accessHowOrderTitle => 'Apri le cose in ordine';

  @override
  String get accessHowOrderBody =>
      'Un messaggio molto vecchio potrebbe essere troppo vecchio per essere aperto. In quel caso, chiedi di sigillarlo di nuovo.';

  @override
  String get accessHowCheckTitle => 'Controllare una persona';

  @override
  String get accessHowCheckBody =>
      'Stesse immagini su entrambi i telefoni: nessuno si è messo in mezzo. “Controllo fatto” è una tua nota.';

  @override
  String get accessHowLinksTitle => 'Link';

  @override
  String get accessHowLinksBody =>
      'Quello che viene dopo il # non arriva mai al nostro sito.';

  @override
  String get accessHowFilesTitle => 'I file che salvi';

  @override
  String get accessHowFilesBody =>
      'L\'app conserva solo file sigillati. Una copia salvata devi proteggerla tu.';

  @override
  String get accessHowHoodTitle => 'Sotto il cofano';

  @override
  String get accessHowHoodBody =>
      'I messaggi usano il double ratchet Olm (vodozemac, con audit indipendente): una chiave nuova per ogni messaggio. I file sono sigillati a blocchi con XChaCha20-Poly1305. Le password passano per Argon2id. Le chiavi restano nel nucleo nativo dell\'app e non vengono mai inviate da nessuna parte.';

  @override
  String get accessMoreAboutEncryption => 'Altro sulla crittografia';

  @override
  String personMoreFor(String name) {
    return 'Altro per $name';
  }

  @override
  String get personNotCheckedLead => 'Controllo non ancora fatto.';

  @override
  String get personNotCheckedAction => 'Controlla le immagini.';

  @override
  String get historyFilterAll => 'Tutti';

  @override
  String get historyFilterLocked => 'Sigillati';

  @override
  String get historyFilterOpened => 'Aperti';

  @override
  String get historyToday => 'Oggi';

  @override
  String get historyYesterday => 'Ieri';

  @override
  String get historyEmpty => 'Ancora niente qui.';

  @override
  String get historyEmptyLocked => 'Ancora niente di sigillato.';

  @override
  String get historyEmptyOpened => 'Ancora niente di aperto.';

  @override
  String get historyStaysLocked =>
      'La cronologia resta sigillata su questo telefono.';

  @override
  String get historyLoadError => 'Impossibile caricare la cronologia.';

  @override
  String waitingCardTitle(String name) {
    return 'In attesa della conferma di $name';
  }

  @override
  String get waitingShareInviteAgain => 'Condividi di nuovo l\'invito';

  @override
  String get waitingGotReply => 'Ho ricevuto la conferma';

  @override
  String get personMenuCheckNumbers => 'Controlla le immagini';

  @override
  String get personMenuNotCheckedYet => 'Controllo non ancora fatto';

  @override
  String get personMenuSendReplyAgain => 'Invia di nuovo la mia conferma';

  @override
  String get personMenuSaveHistory => 'Salva la cronologia come file';

  @override
  String get personMenuSaveHistoryHint => 'Sigillato con una password';

  @override
  String personMenuRemove(String name) {
    return 'Rimuovi $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get removePersonBody =>
      'La sua cronologia e i suoi file vengono rimossi da questo telefono. Non si può annullare.';

  @override
  String get removePersonConfirm => 'Rimuovi';

  @override
  String removePersonDone(String name) {
    return 'Hai rimosso $name.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Impossibile rimuovere $name. Riprova.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Salva la cronologia di $name';
  }

  @override
  String get exportHistoryLine =>
      'Un solo file, sigillato con questa password.';

  @override
  String get exportHistoryPassword => 'Password per il file';

  @override
  String get exportHistorySave => 'Salva il file';

  @override
  String get exportHistorySaved => 'Cronologia salvata come file.';

  @override
  String itemForName(String name) {
    return 'Per $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Sigillato da te · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Aperto $day · $time';
  }

  @override
  String get itemShareAgain => 'Condividi di nuovo';

  @override
  String get itemCopyLocked => 'Copia testo sigillato';

  @override
  String get itemOnlyLockedKept => 'Viene conservata solo la copia sigillata.';

  @override
  String get itemSave => 'Salva';

  @override
  String get itemUnreadable =>
      'Questo messaggio non si può leggere su questo telefono.';

  @override
  String get itemDone => 'Fatto';

  @override
  String get inviteStepName => 'Nome';

  @override
  String get inviteStepSend => 'Invia';

  @override
  String get inviteWhoFor => 'Per chi è?';

  @override
  String get inviteTheirName => 'Il suo nome';

  @override
  String get inviteNameHint => 'es. Tamar';

  @override
  String get inviteOnlyYouSee => 'Lo vedi solo tu.';

  @override
  String get inviteMake => 'Crea l\'invito';

  @override
  String get inviteNameTaken => 'Hai già qualcuno con questo nome.';

  @override
  String get inviteMakeFailed => 'Impossibile creare l\'invito. Riprova.';

  @override
  String inviteSendTo(String name) {
    return 'Invialo a $name';
  }

  @override
  String get inviteDoneForNow => 'Fatto per ora';

  @override
  String inviteGotNameReply(String name) {
    return 'Ho ricevuto la conferma di $name';
  }

  @override
  String get inviteSharedLine => 'Inviato al tuo menu di condivisione.';

  @override
  String get inviteConnecting => 'Collegamento in corso…';

  @override
  String get inviteLoadFailed =>
      'Impossibile leggere l\'invito. Chiudi e riaprilo.';

  @override
  String get replyOpenTitle => 'Apri la conferma';

  @override
  String get pasteItHint => 'Testo o link copiato';

  @override
  String get chooseFile => 'Scegli un file';

  @override
  String get chooseFileHint => 'Il file che ti ha inviato';

  @override
  String get replyNothingToPaste =>
      'Niente da incollare. Copia prima la conferma.';

  @override
  String get inviteNothingToPaste =>
      'Niente da incollare. Copia prima l\'invito.';

  @override
  String get notAReply =>
      'Non è una conferma. Controlla quello che hai incollato.';

  @override
  String get couldNotReadFile => 'Impossibile leggere quel file.';

  @override
  String get replyNotConnected =>
      'Quella conferma non vi ha collegati. Chiedila di nuovo.';

  @override
  String get gotStepOpen => 'Aprilo';

  @override
  String get gotStepReply => 'Conferma';

  @override
  String get gotOpenTitle => 'Apri l\'invito';

  @override
  String get gotInviteGood => 'L\'invito è valido.';

  @override
  String get gotInviteOlderApp =>
      'Questo invito viene da una versione precedente di Fuzzzy Ink. Puoi controllare questa persona solo con il numero completo.';

  @override
  String get gotWhoSent => 'Chi l\'ha inviato?';

  @override
  String get gotAccept => 'Accetta';

  @override
  String get gotOwnInviteTitle => 'È il tuo invito';

  @override
  String get gotOwnInviteLine => 'Invialo all\'altra persona.';

  @override
  String get gotAlreadyTitle => 'Siete già collegati';

  @override
  String get gotAlreadyLine => 'Questo invito è già aperto su questo telefono.';

  @override
  String get gotDamagedTitle => 'Non si può aprire';

  @override
  String get gotDamagedLine =>
      'Potrebbe essere tagliato o per qualcun altro. Chiedi di inviarlo di nuovo.';

  @override
  String get gotAcceptFailed => 'Impossibile accettare l\'invito. Riprova.';

  @override
  String replySendTo(String name) {
    return 'Invia la tua conferma a $name';
  }

  @override
  String get replySameWay => 'Nello stesso modo in cui è arrivato l\'invito.';

  @override
  String get replyCheckTip => 'Poi controllate le immagini insieme.';

  @override
  String get stepInviteOpened => 'Invito aperto';

  @override
  String get stepYouReply => 'Tu accetti';

  @override
  String connectedWith(String name) {
    return 'Collegamento attivo con $name';
  }

  @override
  String isItReally(String name) {
    return 'È davvero $name?';
  }

  @override
  String get checkTogether => 'Controllate le immagini insieme.';

  @override
  String get checkNow => 'Controlla ora';

  @override
  String get checkLater => 'Più tardi';

  @override
  String get twiceTitle => 'Potrebbe aver accettato qualcun altro';

  @override
  String twiceLine(String name) {
    return 'Il tuo invito per $name è stato accettato due volte.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Non sigillare ancora nulla per $name.';
  }

  @override
  String get twiceNoteRest => 'Prima controlla le immagini.';

  @override
  String twiceRemove(String name) {
    return 'Rimuovi $name, invita di nuovo';
  }

  @override
  String get safetyCompare => 'Confrontali in chiamata o fianco a fianco.';

  @override
  String get safetySame => 'Numeri uguali';

  @override
  String get safetyDifferent => 'Numeri diversi';

  @override
  String get safetyMarkNotChecked => 'Segna come controllo non fatto';

  @override
  String safetyCheckedBefore(String name) {
    return 'Avevi già controllato $name.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return 'Per $name ora lo stato è “Controllo non fatto”.';
  }

  @override
  String get safetyLoadFailed =>
      'Impossibile leggere i numeri. Chiudi e riaprili.';

  @override
  String get safetySaveFailed => 'Impossibile salvare. Riprova.';

  @override
  String get infoCheckPicturesTitle => 'Perché controllare le immagini?';

  @override
  String get infoCheckPicturesLine2 =>
      'Stesse immagini su entrambi i telefoni: nessuno si è messo in mezzo.';

  @override
  String get picturesCompare =>
      'In chiamata, ditevi a vicenda le quattro immagini.';

  @override
  String get picturesSame => 'Immagini uguali';

  @override
  String get picturesDifferent => 'Immagini diverse';

  @override
  String picturesWaiting(String name) {
    return 'Le immagini compaiono dopo il primo messaggio di $name.';
  }

  @override
  String get picturesBothPhones =>
      'Uguali solo se entrambi i telefoni mostrano quattro immagini.';

  @override
  String picturesWaitingSent(String name) {
    return '$name ha già inviato un messaggio?';
  }

  @override
  String get picturesHeldBackLead =>
      'Allora le immagini dovrebbero essere qui.';

  @override
  String get picturesHeldBackRest =>
      'Potrebbe esserci qualcuno in mezzo. Confronta il numero completo.';

  @override
  String get picturesFullNumberLink =>
      'Massima riservatezza? Confronta il numero completo.';

  @override
  String get picturesFullNumber => 'Confronta il numero completo';

  @override
  String get picturesGridLabel => 'Immagini di sicurezza';

  @override
  String pictureLabel(int number, String name) {
    return 'Immagine $number: $name';
  }

  @override
  String get picturesNone =>
      'Nessuna immagine per questo collegamento. Confronta invece i numeri.';

  @override
  String get picturesMismatchTitle => 'Potrebbe esserci qualcuno in mezzo';

  @override
  String picturesMismatchLine(String name) {
    return 'I messaggi di $name non corrispondono all\'invito che hai accettato.';
  }

  @override
  String get picturesCompareAgain => 'Confronta di nuovo';

  @override
  String get picturesLoadFailed =>
      'Impossibile caricare le immagini. Chiudi e riaprile.';

  @override
  String mismatchLead(String name) {
    return 'Non inviare nulla a $name.';
  }

  @override
  String get mismatchRest =>
      'Potrebbe esserci qualcuno in mezzo. Rimuovi questa persona e aggiungila di nuovo, meglio di persona.';

  @override
  String checkedTitle(String name) {
    return 'È davvero $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Impossibile leggere quel file. Aprilo di nuovo da dove si trova.';

  @override
  String get protectionFromStart =>
      'Con protezione quantistica dal primo messaggio.';

  @override
  String get protectionOnLead => 'Con protezione quantistica.';

  @override
  String get protectionOnRest => 'I messaggi precedenti restano com\'erano.';

  @override
  String get protectionSendingLead =>
      'I tuoi messaggi hanno la protezione quantistica.';

  @override
  String protectionSendingRest(String name) {
    return 'Quelli di $name l\'avranno non appena aprirà uno dei tuoi.';
  }

  @override
  String get protectionUpgradingLead =>
      'La protezione quantistica si sta attivando.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Sarà attiva non appena invii un messaggio e $name risponde.';
  }

  @override
  String get protectionNotYetLead => 'Ancora senza protezione quantistica.';

  @override
  String protectionNotYetRest(String name) {
    return 'Tutto funziona comunque. Si attiva da sola non appena $name ha l\'ultima versione di Fuzzzy Ink e vi inviate un messaggio a testa.';
  }

  @override
  String get quantumCheckOfferLead => 'La protezione quantistica è attiva.';

  @override
  String get quantumCheckOfferAction =>
      'Confronta il nuovo numero per confermarla.';

  @override
  String get quantumCheckOfferDismiss => 'Non ora';

  @override
  String get safetyNumberV1 =>
      'Versione 1. Se l\'altro telefono mostra la versione 3, inviate un messaggio a testa, poi confrontate di nuovo. Se non mostra nessuna versione, aggiornate prima entrambe le app.';

  @override
  String get safetyNumberV3FromStart =>
      'Versione 3. Anche l\'altro telefono deve mostrare la versione 3. Se mostra la versione 1, non segnare il controllo come fatto: potrebbe esserci qualcuno in mezzo. Rimuovi questa persona e aggiungila di nuovo.';

  @override
  String get safetyNumberV3Upgraded =>
      'Versione 3. Se l\'altro telefono mostra ancora la versione 1, inviate un messaggio a testa, poi confrontate di nuovo. Segna il controllo come fatto solo quando entrambi mostrano la versione 3 e gli stessi numeri.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Hai controllato $name prima che la protezione quantistica fosse attiva. Confronta questi numeri ancora una volta per confermarla.';
  }

  @override
  String picturesVersion(int version) {
    return 'Versione $version. Entrambi i telefoni devono mostrare la stessa versione.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Hai controllato $name prima che la protezione quantistica fosse attiva. Confronta il numero completo per confermarla.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Senza protezione quantistica';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Ora i messaggi con $name hanno la protezione quantistica, quindi questo non è stato aperto. Chiedi a $name di sigillarlo di nuovo.';
  }

  @override
  String get fileUnprotected =>
      'Questo file è senza protezione quantistica, quindi non è stato aperto. Chiedi di sigillarlo di nuovo.';

  @override
  String get gotInviteNotProtected =>
      'Questo invito arriva da una versione più vecchia di Fuzzzy Ink. Inizi senza protezione quantistica; si attiva da sola non appena l\'altra persona aggiorna.';

  @override
  String get itemNotQuantumProtected => 'Senza protezione quantistica';

  @override
  String get accessKeysMissing =>
      'Mancano le chiavi di Fuzzzy Ink nell\'archivio sicuro delle chiavi di questo dispositivo, ma le tue chat o la tua cassaforte sono ancora qui. Non è stato cancellato nulla. Riprova oppure riavvia il dispositivo. Se le chiavi continuano a mancare, qui non si può aprire nulla e puoi scegliere di cancellare tutto e ricominciare da capo.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Usa almeno $count caratteri. Qualche parola a caso funziona bene.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Più sicura con $count o più caratteri. Qualche parola a caso funziona bene. Puoi usarla comunque.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Il telefono di $name mostra il nuovo numero solo dopo aver aperto uno dei tuoi nuovi messaggi. Confronta in quel momento; fino ad allora, il confronto mostrerebbe numeri diversi.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Impossibile leggere come è protetta questa chat, quindi ora non si può segnare il controllo come fatto. Torna indietro e apri di nuovo questa schermata.';

  @override
  String get replyDowngraded =>
      'Questa conferma non è del tipo protetto richiesto dal tuo invito. Potrebbe esserci qualcuno in mezzo. Non usarla; crea un nuovo invito, meglio di persona.';

  @override
  String get openErrorDowngradedTitle =>
      'Non è la conferma protetta richiesta dal tuo invito';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Potrebbe esserci qualcuno in mezzo. Non usarla. Se hai dubbi su $name, confrontate i vostri numeri, meglio di persona.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Potrebbe essere troppo vecchio, già aperto su questo telefono o destinato a qualcun altro.';

  @override
  String get historyNotSavedYet =>
      'Impossibile aggiungerlo alla cronologia ora. È al sicuro e verrà aggiunto al prossimo sblocco.';

  @override
  String get openErrorKeptTitle => 'Non ancora aperto';

  @override
  String get fileKeptInHistory =>
      'È al sicuro. Aprilo dalla cronologia della persona.';

  @override
  String get eraseFailed =>
      'Impossibile cancellare tutto. Per ricominciare da capo, cancella i dati di Fuzzzy Ink nelle impostazioni del dispositivo oppure elimina l\'app e installala di nuovo.';

  @override
  String get lockTextTooLong =>
      'Questo testo è troppo lungo per sigillarlo come messaggio. Accorcialo oppure salvalo come file e sigilla il file.';

  @override
  String get openErrorTooLongLine =>
      'Questo testo supera la lunghezza massima di un messaggio sigillato. Se hai copiato più del messaggio, copia solo il messaggio. Se è davvero un unico messaggio lungo, chiedi a chi l\'ha inviato di salvare il testo come file e sigillare quel file.';

  @override
  String get historyTooLargeToKeep =>
      'Questo messaggio era troppo grande per tenerlo nella cronologia.';

  @override
  String dropForName(String name) {
    return 'Da sigillare per $name, o da aprire.';
  }

  @override
  String get dropUnreadable =>
      'Impossibile leggere quello che hai trascinato. Salvalo prima su questo computer, poi trascinalo qui.';

  @override
  String get filesTitle => 'I tuoi file';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file da sigillare',
      one: '1 file da sigillare',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file da aprire',
      one: '1 file da aprire',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Non si possono usare';

  @override
  String get filesNotOpened => 'Non aperti';

  @override
  String get filesNotLocked => 'Non sigillati';

  @override
  String get filesAdd => 'Aggiungi file';

  @override
  String filesRemove(String file) {
    return 'Rimuovi $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file erano già nella lista.',
      one: '1 file era già nella lista.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Prima sigilla o apri gli altri file, oppure rimuovili.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Potrai sigillare per $name appena sarete collegati.';
  }

  @override
  String fileFromOther(String name) {
    return 'Arriva da $name, quindi va nella cronologia di $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Un messaggio da $name';
  }

  @override
  String get fileInvite => 'Un invito';

  @override
  String fileReplyFor(String name) {
    return 'Una conferma per il tuo invito a $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Ci sono due conferme diverse per il tuo invito a $name, quindi potrebbe averlo accettato qualcun altro. Chiedi a $name qual è la sua e rimuovi l\'altra.';
  }

  @override
  String get fileIsFolder =>
      'Questa è una cartella. Aggiungi i file che contiene.';

  @override
  String get fileMissing =>
      'Non c\'è più. Potrebbe essere stato spostato o eliminato.';

  @override
  String get fileOnlyNamedLocked =>
      'Finisce con .fuzz, ma non l\'ha sigillato Fuzzzy Ink.';

  @override
  String get fileStopped => 'Interrotto prima che venisse aperto.';

  @override
  String get fileNotLocked => 'Impossibile sigillare questo file. Riprova.';

  @override
  String get fileRead => 'Leggi';

  @override
  String fileOpenNamed(String file) {
    return 'Apri $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Salva $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'File $position di $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Questi $count file vanno in Apri, non in Sigilla',
      one: 'Questo file va in Apri, non in Sigilla',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Sigilla comunque';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file sigillati per $name',
      one: '1 file sigillato per $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file sigillati con password',
      one: '1 file sigillato con password',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Non è stato sigillato nulla';

  @override
  String lockedOpenTogether(String name) {
    return 'Chiedi a $name di aprirli tutti insieme, oppure prima i più vecchi. Chi apre prima i più recenti non può più aprire i più vecchi.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Condividi $count file sigillati',
      one: 'Condividi 1 file sigillato',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Invia come file';

  @override
  String get shareSendFilesHint => 'Tutti insieme';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file richiedono una password',
      one: '1 file richiede la sua password',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alcuni si sono aperti. $count file richiedono un\'altra password.',
      one: 'Gli altri si sono aperti. 1 file richiede un\'altra password.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Non ancora aperto. Prima ne va aperto uno più vecchio inviato da $name.';
  }

  @override
  String get openOlderTitle => 'Manca qualcosa di più vecchio';

  @override
  String openOlderMissing(String name) {
    return 'Qui mancano cose più vecchie inviate da $name. Se ti ha mandato altro, aprilo prima: dopo questi, potrebbe non aprirsi più.';
  }

  @override
  String get openAnyway => 'Apri comunque';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alcuni file avevano lo stesso nome, quindi $count non sono arrivati. Sceglili di nuovo, uno alla volta.',
      one:
          'Due file avevano lo stesso nome, quindi ne è arrivato solo uno. Scegli di nuovo l\'altro.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'L\'app si è bloccata prima di completare $count file. Sceglili di nuovo.',
      one:
          'L\'app si è bloccata prima di completare 1 file. Sceglilo di nuovo.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Ora inviali.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Solo $name può aprirli, ognuno una sola volta.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Solo $name può aprirli.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Sigillatura per $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Apertura file da $name';
  }

  @override
  String get queueLockingWithPassword => 'Sigillatura con password';

  @override
  String get queueOpeningWithPassword => 'Apertura con password';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rimasti',
      one: '1 rimasto',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'In attesa';

  @override
  String get queueGoesOn =>
      'Puoi uscire da questa pagina. L\'operazione continua.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file sigillati',
      one: '1 file sigillato',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file aperti',
      one: '1 file aperto',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non completati',
      one: '1 non completato',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Rimuovi questi risultati';

  @override
  String get queueStoppedBeforeLock => 'Interrotto prima di essere sigillato.';

  @override
  String get queueTakeOffTitle => 'Vuoi toglierlo dalla lista?';

  @override
  String queueTakeOffLine(String name) {
    return 'C\'è altro di $name in attesa di essere aperto. Dopo, questo, o uno più vecchio che non è qui, potrebbe non aprirsi più.';
  }

  @override
  String get queueKeepOnList => 'Tienilo';

  @override
  String get queueTakeOff => 'Toglilo';
}
