// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class FuzzzyInkLocalizationsFr extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Retour';

  @override
  String get failedToCreateChat =>
      'Impossible d’ajouter cette personne. Réessaie.';

  @override
  String get failedToReadAcceptance => 'Impossible de lire la confirmation.';

  @override
  String get deleteChat => 'Retirer la personne';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get copiedToTheClipboard => 'Copié dans le presse-papiers.';

  @override
  String get copy => 'Copier';

  @override
  String get share => 'Partager';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Retirer $personName ?';
  }

  @override
  String get failedToGetAcceptance =>
      'Impossible de récupérer la confirmation.';

  @override
  String get errorPickingFiles => 'Erreur lors de la sélection des fichiers.';

  @override
  String get loading => 'Chargement';

  @override
  String get failedToProcessFiles => 'Échec du traitement des fichiers';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Tu as déjà quelqu’un avec ce nom.';

  @override
  String get open => 'Ouvrir';

  @override
  String get dropFilesHere => 'Dépose des fichiers ici';

  @override
  String get basicEncryption => 'Chiffrement basique';

  @override
  String get customKey => 'Clé personnalisée';

  @override
  String get enterYourSecretKey => 'Entre ta clé secrète';

  @override
  String get textToEncryptDecrypt => 'Texte à chiffrer ou déchiffrer';

  @override
  String get encryptText => 'Chiffrer le texte';

  @override
  String get decryptText => 'Déchiffrer le texte';

  @override
  String get result => 'Résultat';

  @override
  String get processSelectedFiles => 'Traiter les fichiers sélectionnés';

  @override
  String get pleaseEnterAKey => 'Entre une clé';

  @override
  String get pleaseSelectFilesToProcess => 'Sélectionne des fichiers à traiter';

  @override
  String get anUnknownErrorOccurred => 'Une erreur inconnue est survenue';

  @override
  String get textAndKeyCannotBeEmpty =>
      'Le texte et la clé ne peuvent pas être vides';

  @override
  String get encryptionFailed => 'Échec du chiffrement';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'Le texte chiffré et la clé ne peuvent pas être vides';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Échec du déchiffrement. Vérifie ta clé ou le texte chiffré.';

  @override
  String get next => 'Suivant';

  @override
  String get settings => 'Réglages';

  @override
  String get invalidLink => 'Ce lien n’est pas valide ou est endommagé.';

  @override
  String get alreadyConnected => 'Déjà connectés !';

  @override
  String get cantAcceptOwnInvitation =>
      'Tu ne peux pas accepter ta propre invitation.';

  @override
  String get chatNotFoundForAcceptance =>
      'Cette confirmation ne correspond à aucune invitation que tu as envoyée.';

  @override
  String get failedToProcessAcceptance =>
      'Impossible de lire ce lien de confirmation.';

  @override
  String get vaultUntitled => 'Sans titre';

  @override
  String get vaultSave => 'Enregistrer';

  @override
  String get vaultPasswords => 'Mots de passe';

  @override
  String get vaultNotes => 'Notes';

  @override
  String get vaultFiles => 'Fichiers';

  @override
  String get vaultFileLabel => 'Fichier';

  @override
  String get vaultAll => 'Tout';

  @override
  String get vaultPasswordLabel => 'Mot de passe';

  @override
  String get vaultNoteLabel => 'Note';

  @override
  String get vaultIncorrectPassword => 'Mot de passe incorrect';

  @override
  String get vaultForgotPassword =>
      'Mot de passe oublié ? Tes données sont chiffrées et ne peuvent pas être récupérées.';

  @override
  String get unknownError => 'Erreur inconnue';

  @override
  String get keyStrengthWeak => 'Faible (trop court)';

  @override
  String get keyStrengthModerate =>
      'Moyen (pense à ajouter des chiffres ou des lettres)';

  @override
  String get keyStrengthStrong => 'Fort';

  @override
  String get keyStrengthGood => 'Bon';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Traitement : $fileName -> $progress %';
  }

  @override
  String get processingFailed => 'Échec du traitement';

  @override
  String get chatUnlockTitle => 'Déverrouiller Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Mot de passe incorrect';

  @override
  String get chatAuthUnlock => 'Déverrouiller';

  @override
  String get chatAuthResecuringKeys => 'Nouvelle sécurisation de tes clés…';

  @override
  String get benchmarkFileEncryption =>
      'Benchmark du verrouillage de fichiers (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Verrouille et ouvre un fichier test de 64 MiB et affiche les MB/s';

  @override
  String get benchmarkResult => 'Résultat du benchmark';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Chiffrement : $encrypt MB/s · Déchiffrement : $decrypt MB/s ($sizeMiB MiB)\nArgon2id : $encryptKdf s / $decryptKdf s (non inclus dans les MB/s)\n$device · build $buildMode';
  }

  @override
  String get close => 'Fermer';

  @override
  String get chatAuthPasswordTooWeak =>
      'Ce mot de passe est trop faible. Choisis-en un plus long avec des lettres, des chiffres et des symboles.';

  @override
  String get accessPasswordFirst => 'Entre d’abord un mot de passe.';

  @override
  String get biometricNotStrongEnough =>
      'L’empreinte digitale ou le déverrouillage facial de cet appareil n’est pas assez sûr pour protéger ton mot de passe. Continue à déverrouiller avec ton mot de passe.';

  @override
  String get biometricNotTurnedOn =>
      'Le déverrouillage rapide n’a pas été activé.';

  @override
  String get vaultBiometricInvalidated =>
      'Comme ton empreinte digitale ou ton visage a changé, le déverrouillage rapide a été désactivé. Réactive-le dans Réglages.';

  @override
  String get invitationAlreadyUsed => 'Cette invitation a déjà été utilisée.';

  @override
  String get invalidInvitation =>
      'Cette invitation n’est pas valide ou est endommagée.';

  @override
  String get invalidAcceptance =>
      'Cette confirmation n’est pas valide ou est endommagée.';

  @override
  String get wrongChatBlob => 'Ceci appartient à une autre personne.';

  @override
  String get corruptBlob => 'Ce n’est pas un message verrouillé valide.';

  @override
  String get safetyNumberTitle => 'Numéro de sécurité';

  @override
  String safetyNumberVersion(int version) {
    return 'Version $version. Si l’autre personne voit une autre version, ou aucune, mettez à jour vos deux applis avant de comparer.';
  }

  @override
  String get wrongPasswordFile =>
      'Mauvais mot de passe : ce fichier ne s’ouvre pas avec.';

  @override
  String get fileStillArriving =>
      'Ce fichier est encore en cours d’écriture : attends qu’il soit complètement arrivé, puis réessaie.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Ce fichier ne peut pas être ouvert ; demande à la personne qui l’a envoyé de le renvoyer.';

  @override
  String get basicsWrongPassword =>
      'Clé incorrecte : ce texte ne s’ouvre pas avec.';

  @override
  String get forwardSecrecyTitle => 'Ouvert une seule fois, sur cet appareil';

  @override
  String get forwardSecrecyNotice =>
      'Chaque message verrouillé ne peut être ouvert qu’une seule fois, uniquement sur cet appareil. Ton historique reste dans l’appli : exporte une archive pour le sauvegarder. Un nouvel appareil ne peut pas lire les anciens messages.';

  @override
  String get aboutEncryptionTitle => 'À propos du chiffrement';

  @override
  String get aboutEncryptionHistoryTitle => 'Ton historique sur cet appareil';

  @override
  String get aboutEncryptionBodyHistory =>
      'Chaque texte que tu verrouilles ou ouvres est conservé dans l’appli, scellé séparément pour chaque personne sous une clé que seul cet appareil détient. Ton mot de passe principal protège chaque clé : si tu n’as ni ce mot de passe ni ta clé de récupération, rien de ce qui est conservé ici ne peut être ouvert. Mon coffre s’ouvre avec le mot de passe principal ou avec son propre mot de passe ; lui donner son propre mot de passe lui attribue aussi une nouvelle clé et une nouvelle clé de récupération. Les fichiers sont conservés de la même façon : l’appli ne garde que le fichier scellé et le déverrouille le temps que tu l’ouvres, l’enregistres ou le partages. Un fichier que tu enregistres ou partages t’appartient : il quitte l’appli comme un fichier ordinaire, protège-le donc comme n’importe quel autre fichier. L’appli se verrouille après le délai d’inactivité que tu choisis, et lorsqu’elle reste un moment en arrière-plan. Si tu actives l’empreinte digitale ou le déverrouillage facial, ton mot de passe est stocké sur cet appareil pour que ton empreinte digitale ou ton visage puisse le libérer.';

  @override
  String get aboutEncryptionWindowTitle => 'Ouvrir dans l’ordre';

  @override
  String get aboutEncryptionBodyWindow =>
      'L’appli garde les clés des messages sautés, mais pas sans limite. Un message qui a plus de 63 messages de retard sur le plus récent que tu as déjà ouvert de cette personne ne peut plus être ouvert (l’appli indique qu’il est trop ancien), et pas plus de 40 messages sautés ne sont conservés à la fois. Tu ne peux pas non plus ouvrir tes propres messages envoyés ; c’est pour cela que l’appli garde ce que tu as envoyé.';

  @override
  String get aboutEncryptionLinksTitle => 'Liens de messages';

  @override
  String get aboutEncryptionBodyLinks =>
      'Un lien ne transporte que le message verrouillé, après le # (la partie qu’un navigateur n’envoie jamais à un serveur). Un lien n’ouvre jamais rien tout seul : l’appli indique de qui il vient et ne l’ouvre que lorsque tu appuies sur Ouvrir. Un lien de confirmation ne vous connecte que lorsque tu appuies sur Se connecter.';

  @override
  String get aboutEncryptionErrorsTitle => 'Ce que signifient les erreurs';

  @override
  String get aboutEncryptionBodyErrors =>
      '« Déjà ouvert » : ce message a déjà été ouvert sur cet appareil, ou sa clé à usage unique a disparu (plus de 40 messages avant lui ont été sautés, ou la conversation a avancé de plusieurs échanges depuis) ; il ne peut donc jamais être lu ici. « Message verrouillé non valide » : il est endommagé, incomplet ou appartient à une autre personne ; l’appli ne peut pas faire la différence. « Trop ancien » : il a plus de 63 messages de retard sur le plus récent que tu as déjà ouvert de cette personne. « Clé incorrecte » / « Mauvais mot de passe » (Chiffrement basique) : la clé ou le mot de passe ne correspond pas, ou le texte ou le fichier est endommagé ; l’appli ne peut pas faire la différence non plus. Pour les fichiers, une réception qui échoue ou est annulée après avoir commencé a déjà utilisé la clé à usage unique du fichier : demande à la personne qui l’a envoyé de le renvoyer.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Chaque personne avec qui tu te connectes a quatre images de sécurité et un numéro de sécurité à 60 chiffres, tous deux calculés à partir des clés d’identité des deux appareils. Dites-vous les images lors d’un appel, ou comparez le numéro de vive voix ou en personne : s’ils correspondent, personne ne s’est mis entre vous quand vous vous êtes connectés. La personne qui a accepté l’invitation voit les images après le premier message de celle qui l’a envoyée. « Vérifié » est ta propre note pour indiquer que tu l’as fait : l’appli ne peut pas le vérifier à ta place.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Sous le capot';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Les messages utilisent le double ratchet Olm (vodozemac, audité de façon indépendante) : une nouvelle clé par message, ce qui rend un message verrouillé à usage unique. Les fichiers sont scellés par blocs avec XChaCha20-Poly1305 ; un fichier endommagé est refusé et rien ne reste sur le disque. Les mots de passe passent par Argon2id. Tes clés secrètes restent dans le cœur natif de l’appli et ne sont jamais envoyées où que ce soit. Il n’y a pas de version web : le cœur est du code natif.';

  @override
  String get alreadyReceived =>
      'Ce fichier a déjà été reçu sur cet appareil : il ne peut pas être ouvert une deuxième fois.';

  @override
  String get fileTooOld =>
      'Ce fichier est trop ancien pour être ouvert : beaucoup de messages plus récents ont été ouverts avant lui.';

  @override
  String get fileCorrupt =>
      'Ce fichier verrouillé n’est pas valide : il est endommagé, incomplet ou provient d’une autre personne.';

  @override
  String get fileCancelled =>
      'La réception a été annulée : ce fichier ne peut plus être ouvert sur cet appareil ; demande à la personne qui l’a envoyé de le renvoyer.';

  @override
  String get exportChatArchiveFailed =>
      'Impossible d’enregistrer l’historique dans un fichier.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Il n’y a pas encore d’historique à enregistrer.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Déverrouille d’abord Fuzzzy Ink : impossible de lire ton historique tant que l’appli est verrouillée.';

  @override
  String get couldNotOpenFile => 'Impossible d’ouvrir le fichier.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get termsOfUse => 'Conditions d’utilisation';

  @override
  String get support => 'Assistance';

  @override
  String get dataDeletion => 'Supprimer tes données';

  @override
  String get couldNotOpenLink => 'Impossible d’ouvrir le lien.';

  @override
  String get biometricUnlockChats =>
      'Confirme que c’est toi pour déverrouiller Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Confirme que c’est toi pour ouvrir Mon coffre';

  @override
  String get biometricUnlockVaultTitle => 'Ouvrir Mon coffre';

  @override
  String get biometricSavePassword =>
      'Confirme que c’est toi pour activer le déverrouillage rapide';

  @override
  String get vaultMoveUnfinishedTitle => 'Mon coffre n’a pas été déplacé';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Mon coffre n’a pas pu être déplacé vers son espace protégé dans l’appli. Rien n’a été supprimé. Ferme et rouvre l’appli pour réessayer.';

  @override
  String get copyRefused => 'Seul le texte scellé peut être copié.';

  @override
  String get vaultCopyPassword => 'Copier le mot de passe';

  @override
  String get saveFile => 'Enregistrer';

  @override
  String get fileSaved => 'Enregistré.';

  @override
  String get couldNotSaveFile => 'Impossible d’enregistrer le fichier.';

  @override
  String get unfuzzingFile => 'Ouverture…';

  @override
  String get fileNoPreview =>
      'Ce fichier ne peut pas s’afficher dans l’appli. Enregistre-le pour l’ouvrir avec une autre appli.';

  @override
  String get basicsFuzzedFilesTitle =>
      'Fichiers verrouillés gardés dans l’appli';

  @override
  String get masterPassword => 'Mot de passe principal';

  @override
  String get masterPasswordPreviousData =>
      'Cette version utilise un mot de passe principal. Il ne permet pas d’ouvrir les personnes, l’historique et Mon coffre de la version de test précédente : ils seront donc supprimés. Les fichiers que tu as enregistrés restent à leur place.';

  @override
  String get accessSetupInterrupted =>
      'La configuration ne s’est pas terminée la dernière fois. Si tu as vu une clé de récupération à ce moment-là, elle ne fonctionnera pas. Tu vas en obtenir une nouvelle.';

  @override
  String get masterPasswordFailed => 'Impossible de créer tes clés. Réessaie.';

  @override
  String get recoveryKeyTitle => 'Clé de récupération';

  @override
  String get recoveryKeySaveFailed =>
      'La clé de récupération n’a pas été enregistrée.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Clé de récupération Fuzzzy Ink\n\n$key\n\nSi tu oublies ton mot de passe principal, cette clé te permet d’en définir un nouveau. Garde-la en lieu sûr, loin de l’appareil. Sans ton mot de passe ni cette clé de récupération, personne, pas même nous, ne peut récupérer tes données.\n';
  }

  @override
  String get recoveryKeyField => 'Clé de récupération';

  @override
  String get recoveryKeyTypo =>
      'Cette clé de récupération contient une faute de frappe. Vérifie chaque groupe de quatre.';

  @override
  String get recoveryKeyWrong =>
      'Cette clé de récupération n’ouvre pas cette appli.';

  @override
  String get chatUnlockErase => 'Tout effacer et recommencer';

  @override
  String get eraseTitle => 'Tout effacer ?';

  @override
  String get eraseMessage =>
      'Tes personnes, ton historique, Mon coffre et tes réglages seront définitivement effacés de cet appareil. Impossible d’annuler. Les fichiers que tu as enregistrés restent à leur place.';

  @override
  String get eraseConfirm => 'Tout effacer';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink ne peut pas lire le stockage sécurisé des clés de cet appareil et reste donc verrouillé. Réessaie ; si le problème persiste, redémarre l’appareil.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get appLockNow => 'Verrouiller Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'Le réglage n’a pas été enregistré.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Ouvrir Mon coffre avec mon mot de passe principal';

  @override
  String get vaultRecoverySubmit => 'Ouvrir Mon coffre';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabMySafe => 'Mon coffre';

  @override
  String get tabSettings => 'Réglages';

  @override
  String get homeLockTitle => 'Verrouiller';

  @override
  String get homeLockSubtitle => 'Pour une personne';

  @override
  String get homeOpenTitle => 'Ouvrir';

  @override
  String get homeOpenSubtitle => 'Ce que tu as reçu';

  @override
  String get homePeople => 'Personnes';

  @override
  String homePeopleCount(int count) {
    return 'Personnes · $count';
  }

  @override
  String get homeAdd => 'Ajouter';

  @override
  String get homeAddPerson => 'Ajouter une personne';

  @override
  String get homeNoOneYet => 'Personne pour l’instant';

  @override
  String get homeLoadError =>
      'Impossible de charger tes personnes. Ferme et rouvre l’appli.';

  @override
  String get stepYouSendInvite => 'Tu envoies une invitation';

  @override
  String get stepTheyReply => 'L’autre personne accepte';

  @override
  String get stepInviteSent => 'Invitation envoyée';

  @override
  String stepNameReplies(String name) {
    return '$name accepte';
  }

  @override
  String get stepLockForEachOther => 'Sécuriser entre vous';

  @override
  String stepsProgress(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Étape $step sur $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Terminé : $step';
  }

  @override
  String stepNext(String step) {
    return 'Ensuite : $step';
  }

  @override
  String get addSendInvite => 'Envoyer une invitation';

  @override
  String get addYouStart => 'Tu commences';

  @override
  String get addGotInvite => 'J’ai reçu une invitation';

  @override
  String get addTheyStarted => 'L’autre personne a commencé';

  @override
  String get chipWaitingForReply => 'En attente de confirmation';

  @override
  String get chipChecked => 'Vérifié';

  @override
  String get chipNotChecked => 'Non vérifié';

  @override
  String get personRowWaitingLine =>
      'Ensuite, vous pourrez verrouiller entre vous';

  @override
  String waitNoteReply(String name) {
    return 'Dès que $name accepte, vous pouvez verrouiller des messages entre vous.';
  }

  @override
  String get waitNoteAnyWay =>
      'Envoie l’invitation comme tu veux, même publiquement. Elle reste sûre.';

  @override
  String get linkWhy => 'Pourquoi ?';

  @override
  String get linkHow => 'Comment ?';

  @override
  String get linkMore => 'En savoir plus';

  @override
  String get linkOpensExplanation => 'Ouvre une explication';

  @override
  String get gotIt => 'Compris';

  @override
  String get infoNoResetTitle => 'Pourquoi pas de réinitialisation ?';

  @override
  String get infoNoResetLine1 =>
      'Ton mot de passe ne quitte jamais ce téléphone.';

  @override
  String get infoNoResetLine2 =>
      'Nous ne pouvons pas le voir, donc personne ne peut le réinitialiser.';

  @override
  String get infoNoResetLine3 =>
      'Ta clé de récupération est ta seule clé de secours.';

  @override
  String get infoRecoveryKeyTitle => 'Ta clé de récupération';

  @override
  String get infoRecoveryKeyLine1 =>
      'Ta clé de secours si tu oublies le mot de passe.';

  @override
  String get infoRecoveryKeyLine2 =>
      'Elle ouvre Fuzzzy Ink, et Mon coffre aussi.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Imprime-la ou enregistre-la hors de ce téléphone. Toute personne ayant cette clé et ton téléphone peut tout ouvrir.';

  @override
  String get infoOpensOnceTitle => 'Pourquoi une seule fois ?';

  @override
  String get infoOpensOnceLine1 => 'Chaque élément verrouillé a sa propre clé.';

  @override
  String get infoOpensOnceLine2 =>
      'L’ouvrir consomme la clé, sur n’importe quel téléphone.';

  @override
  String get infoOpensOnceLine3 =>
      'Une copie reste dans ton historique, verrouillée.';

  @override
  String get infoSafeAnywhereTitle => 'Envoi sans risque partout';

  @override
  String get infoSafeAnywhereLine1 => 'Une invitation ne peut rien ouvrir.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Seule la confirmation de l’autre personne vous connecte.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Ensuite, vous vérifiez les images ensemble, pour savoir que c’est bien cette personne.';

  @override
  String get infoCheckNumbersTitle => 'Pourquoi vérifier les numéros ?';

  @override
  String get infoCheckNumbersLine1 =>
      'Toute personne ayant vu ton invitation pourrait l’accepter.';

  @override
  String get infoCheckNumbersLine2 =>
      'Mêmes numéros sur les deux téléphones : personne ne s’est mis entre vous.';

  @override
  String get infoFilesTitle => 'Où vont les fichiers ?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink ne garde que la copie verrouillée.';

  @override
  String get infoFilesLine2 => 'Ouvrir l’affiche ici. Rien n’est enregistré.';

  @override
  String get infoFilesLine3 =>
      'Enregistrer te donne une copie normale. À partir de là, c’est à toi de la protéger.';

  @override
  String get infoNoCopyingTitle => 'Pourquoi pas de copie ?';

  @override
  String get infoNoCopyingLine1 => 'Ce que tu ouvres reste dans Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Seul le texte verrouillé peut être copié. Il est en sécurité partout.';

  @override
  String get infoPasswordLockingTitle => 'Verrouiller avec un mot de passe';

  @override
  String get infoPasswordLockingLine1 =>
      'Toute personne qui a le mot de passe peut l’ouvrir.';

  @override
  String get infoPasswordLockingLine2 =>
      'Dis le mot de passe à l’oral. Ne l’envoie jamais avec le contenu verrouillé.';

  @override
  String get infoSafePasswordTitle => 'Le mot de passe propre à Mon coffre';

  @override
  String get infoSafePasswordLine1 => 'Un mot de passe de plus à retenir.';

  @override
  String get infoSafePasswordLine2 =>
      'Tu l’as oublié ? Ta clé de récupération ouvre aussi Mon coffre.';

  @override
  String get tagNoCopyNoScreenshots => 'Pas de copie · pas de capture d’écran';

  @override
  String get tagNoCopy => 'Pas de copie';

  @override
  String get lockWhoTitle => 'C’est pour qui ?';

  @override
  String get lockWithPassword => 'Protéger par mot de passe';

  @override
  String get lockNoInviteNeeded => 'Pas besoin d’invitation';

  @override
  String get lockAddPersonFirst => 'Ajouter d’abord une personne';

  @override
  String get orDivider => 'ou';

  @override
  String get openWhatYouGot => 'Ouvrir ce que tu as reçu';

  @override
  String get openPasteIt => 'Coller';

  @override
  String get openPasteItHint => 'Texte verrouillé, invitation ou confirmation';

  @override
  String get openLinksTip =>
      'Les liens et les codes QR arrivent ici. Rien ne s’ouvre tant que tu n’appuies pas sur Ouvrir.';

  @override
  String get openNothingToPaste =>
      'Rien à coller. Copie d’abord le texte verrouillé.';

  @override
  String get openLockedWithPassword => 'Protégé par mot de passe';

  @override
  String get lockStepWho => 'Qui';

  @override
  String get lockStepWhat => 'Quoi';

  @override
  String lockForName(String name) {
    return 'Verrouiller pour $name';
  }

  @override
  String get lockKindMessage => 'Message';

  @override
  String get lockKindFile => 'Fichier';

  @override
  String get lockWriteMessageHint => 'Écris ton message…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'C’est uniquement $name qui peut l’ouvrir, une seule fois.';
  }

  @override
  String get lockChooseFile => 'Choisir des fichiers';

  @override
  String get lockDropHint => 'Ou dépose-les ici sur ordinateur';

  @override
  String get lockChangeFile => 'Changer';

  @override
  String get lockPasswordLabel => 'Mot de passe pour ce contenu';

  @override
  String get lockSayPassword =>
      'Dis le mot de passe à l’oral. Ne l’envoie pas.';

  @override
  String get lockAction => 'Verrouiller';

  @override
  String get lockWriteSomethingFirst => 'Écris d’abord quelque chose.';

  @override
  String get lockChooseFileFirst => 'Choisis d’abord un fichier.';

  @override
  String get lockPasswordNotGood => 'Il doit atteindre le niveau Bon.';

  @override
  String get lockFailed => 'Impossible de le verrouiller. Réessaie.';

  @override
  String get lockStoppedNothingKept => 'Arrêté. Rien n’a été conservé.';

  @override
  String get workingLocking => 'Verrouillage';

  @override
  String get workingOpening => 'Ouverture';

  @override
  String get workingStarting => 'Démarrage…';

  @override
  String get workingPause => 'Pause';

  @override
  String get workingGoOn => 'Continuer';

  @override
  String get workingPaused => 'En pause';

  @override
  String lockedForName(String name) {
    return 'Verrouillé pour $name';
  }

  @override
  String get lockedWithPassword => 'Verrouillé avec un mot de passe';

  @override
  String get lockedNowSendIt => 'Maintenant, envoie-le.';

  @override
  String get lockedSentToShareMenu => 'Envoyé vers ton menu de partage.';

  @override
  String get lockedShareAgain => 'Partager à nouveau';

  @override
  String get lockedCopyText => 'Copier le texte verrouillé';

  @override
  String get lockedSaveFile => 'Enregistrer le fichier verrouillé';

  @override
  String get flowDone => 'Terminé';

  @override
  String get openChooseFile => 'Choisir des fichiers';

  @override
  String get openChooseFileHint => 'Un ou plusieurs fichiers .fuzz';

  @override
  String get openReading => 'Lecture…';

  @override
  String openLinkTitle(String name) {
    return 'Ouvrir le message envoyé par $name ?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Ouvrir le fichier envoyé par $name ?';
  }

  @override
  String get openLinkLine =>
      'Il ne s’ouvre qu’une fois, puis il reste dans ton historique avec cette personne.';

  @override
  String get openLinkOpen => 'Ouvrir';

  @override
  String get openLinkNotNow => 'Pas maintenant';

  @override
  String replyLinkTitle(String name) {
    return 'Se connecter avec $name ?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Connecte-toi uniquement si $name t’a envoyé cette confirmation.';
  }

  @override
  String get replyLinkConnect => 'Se connecter';

  @override
  String get linkWaitsForSafe =>
      'Un lien est en attente. Il s’ouvrira quand tu quitteras cet élément de Mon coffre.';

  @override
  String get fileWaitsForSafe =>
      'Un fichier est en attente. Il s’ouvrira quand tu quitteras cet élément de Mon coffre.';

  @override
  String openedFromName(String name) {
    return 'Envoyé par $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'À l’instant · conservé dans l’historique avec $name';
  }

  @override
  String get openedWithPassword => 'Ouvert avec un mot de passe';

  @override
  String get openedNotKept => 'À l’instant · non conservé';

  @override
  String openedInHistoryNow(String name) {
    return 'Maintenant dans l’historique avec $name.';
  }

  @override
  String get openedSaveTip =>
      'Enregistrer te donne une copie normale. Ensuite, elle est à toi.';

  @override
  String get openPasswordTitle => 'Quel est le mot de passe ?';

  @override
  String get openPasswordLabel => 'Mot de passe';

  @override
  String get openPasswordWrong => 'Ça ne l’ouvre pas. Vérifie-le et réessaie.';

  @override
  String get openErrorAlreadyTitle => 'Déjà ouvert';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Chaque contenu verrouillé ne s’ouvre qu’une fois. Il est dans l’historique avec $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Tu n’as pas ajouté cette personne';

  @override
  String get openErrorNotYoursLine => 'Demande-lui d’abord une invitation.';

  @override
  String get openErrorDamagedTitle => 'Impossible de l’ouvrir';

  @override
  String get openErrorDamagedLine =>
      'Il est peut-être incomplet, trop ancien ou pour quelqu’un d’autre. Demande à la personne de le verrouiller à nouveau.';

  @override
  String get openErrorOldTitle => 'Trop ancien pour être ouvert';

  @override
  String openErrorOldLine(String name) {
    return 'Demande à $name de le verrouiller à nouveau.';
  }

  @override
  String get openErrorNewerTitle =>
      'Il faut une version plus récente de Fuzzzy Ink';

  @override
  String get openErrorNewerLine => 'Mets l’appli à jour, puis réessaie.';

  @override
  String get openErrorOwnTitle => 'C’est ta propre invitation';

  @override
  String get openErrorOwnLine => 'Envoie-la à l’autre personne.';

  @override
  String get openErrorConnectedTitle => 'Déjà connectés';

  @override
  String openErrorConnectedLine(String name) {
    return 'Toi et $name, vous êtes déjà connectés.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Ça ne vient pas de Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Ouvre un texte verrouillé, une invitation ou une confirmation.';

  @override
  String get openErrorArrivingTitle => 'Encore en cours de réception';

  @override
  String get openErrorArrivingLine =>
      'Attends que le fichier soit complètement arrivé, puis réessaie.';

  @override
  String get openErrorResendTitle => 'Ce fichier ne s’est pas ouvert';

  @override
  String get openErrorResendLine =>
      'Il ne peut pas s’ouvrir sur ce téléphone maintenant. Demande-lui de le renvoyer.';

  @override
  String openErrorGoToName(String name) {
    return 'Voir $name';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Impossible de l’ouvrir. Réessaie.';

  @override
  String get shareTitleInvite => 'Partager l’invitation';

  @override
  String get shareTitleReply => 'Partager la confirmation';

  @override
  String get shareTitleMessage => 'Partager le message verrouillé';

  @override
  String get shareTitleFile => 'Partager le fichier verrouillé';

  @override
  String get shareLineInvite => 'Par n’importe quel moyen. Même en public.';

  @override
  String get shareLineReply => 'Comme tu veux.';

  @override
  String shareLineForName(String name) {
    return 'C’est uniquement $name qui peut l’ouvrir.';
  }

  @override
  String get shareLinePassword => 'Il faut le mot de passe.';

  @override
  String get shareSendLink => 'Envoyer un lien';

  @override
  String get shareSendLinkHint => 'S’ouvre dans l’appli';

  @override
  String get shareShowQr => 'Afficher un code QR';

  @override
  String get shareShowQrHint => 'À faire scanner';

  @override
  String get shareSendFile => 'Envoyer comme fichier';

  @override
  String get shareSendFileHint => 'Un petit fichier';

  @override
  String get shareCopyText => 'Copier comme texte';

  @override
  String get shareCopyTextHint => 'Reste verrouillé partout';

  @override
  String get shareCopiedStaysLocked => 'Copié. Ça reste verrouillé.';

  @override
  String get qrLabelInvite => 'Ton invitation';

  @override
  String get qrLabelReply => 'Ta confirmation';

  @override
  String get qrLabelMessage => 'Message verrouillé';

  @override
  String qrLetNameScan(String name) {
    return 'Fais scanner ceci à $name.';
  }

  @override
  String get qrLetThemScan => 'Fais-lui scanner ceci.';

  @override
  String get qrSafeToShowAnyone =>
      'Tu peux le montrer à n’importe qui sans risque. Seule sa confirmation vous connecte.';

  @override
  String get qrOnlyRightPerson => 'Montre-le uniquement à la bonne personne.';

  @override
  String get historyYouLockedMessage => 'Tu as verrouillé un message';

  @override
  String get historyYouOpenedMessage => 'Tu as ouvert un message';

  @override
  String historyYouLockedFile(String file) {
    return 'Tu as verrouillé $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Tu as ouvert $file';
  }

  @override
  String get historyTapToRead => 'appuie pour lire';

  @override
  String get historyTapToSee => 'appuie pour voir';

  @override
  String get fileCardLocked => 'Verrouillé';

  @override
  String get fileCardKeptInSafe => 'Gardé verrouillé dans Mon coffre';

  @override
  String get lockedPreviewLabel => 'Version verrouillée · envoi sans risque';

  @override
  String get confirmCopied => 'Copié';

  @override
  String get confirmHandedOver => 'Transmis';

  @override
  String get safetyGridLabel => 'Numéros de sécurité';

  @override
  String lockoutWaitLeft(String time) {
    return 'Attends $time';
  }

  @override
  String get settingsLookAndLanguage => 'Apparence et langue';

  @override
  String get settingsLook => 'Apparence';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get lookLikeMyPhone => 'Comme mon téléphone';

  @override
  String get lookLight => 'Clair';

  @override
  String get lookDark => 'Sombre';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'De petits personnages gardent ton coffre et tes verrouillages. Juste pour le plaisir.';

  @override
  String get fuzzzyCastOn => 'Fuzzzy Cast est activé. Tes gardiens veillent.';

  @override
  String get softSounds => 'Sons doux';

  @override
  String get safeLockedTitle => 'Mon coffre est verrouillé';

  @override
  String get safeLockButton => 'Verrouiller Mon coffre';

  @override
  String get safeOpensWithMaster => 'S’ouvre avec ton mot de passe principal.';

  @override
  String get safeOpensWithOwn => 'S’ouvre avec le mot de passe du coffre.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Ouvrir avec Face ID',
        'touchId': 'Ouvrir avec Touch ID',
        'fingerprint': 'Ouvrir par empreinte digitale',
        'face': 'Ouvrir par déverrouillage facial',
        'other': 'Ouvrir avec l’empreinte ou le visage',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Utiliser le mot de passe principal';

  @override
  String get safeUseSafePassword => 'Utiliser le mot de passe du coffre';

  @override
  String get safePasswordField => 'Mot de passe du coffre';

  @override
  String get safeOpenButton => 'Ouvrir Mon coffre';

  @override
  String get safeUseRecoveryKey => 'Utiliser la clé de récupération';

  @override
  String get safeWrongPassword => 'Incorrect. Réessaie.';

  @override
  String get safeTooManyTries => 'Trop d’essais.';

  @override
  String get safeCouldNotOpen => 'Impossible d’ouvrir Mon coffre. Réessaie.';

  @override
  String get safeRecoveryTitle => 'Entre ta clé de récupération';

  @override
  String get safeRecoveryLine =>
      'Les espaces et les majuscules ne comptent pas.';

  @override
  String get safeRecoveryNoKey => 'Pas de clé ? Alors rien ne peut l’ouvrir.';

  @override
  String get safeRecoveryNewPassword => 'Nouveau mot de passe du coffre';

  @override
  String get safeSearch => 'Rechercher';

  @override
  String get safeAllGroups => 'Tous les groupes';

  @override
  String get safeNewGroup => 'Nouveau groupe';

  @override
  String get safeEmptyTitle => 'Rien ici pour l’instant';

  @override
  String get safeEmptyLine => 'Appuie sur Ajouter.';

  @override
  String get safeNothingFound => 'Aucun résultat';

  @override
  String get safeTryAnotherWord => 'Essaie un autre mot.';

  @override
  String get safeLoadError =>
      'Impossible de charger Mon coffre. Verrouille-le et ouvre-le à nouveau.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Se verrouille tout seul après $minutes minutes d’absence';
  }

  @override
  String get safeAdd => 'Ajouter';

  @override
  String get safeAddTitle => 'Ajouter dans Mon coffre';

  @override
  String get safeUsername => 'Identifiant ou e-mail';

  @override
  String get safeWebsite => 'Site web';

  @override
  String get safeNotes => 'Notes';

  @override
  String get safeShowPassword => 'Afficher le mot de passe';

  @override
  String get safeHidePassword => 'Masquer le mot de passe';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Copié · s’efface dans $seconds s';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Les mots de passe copiés s’effacent après $seconds secondes.';
  }

  @override
  String get safeCleared => 'Effacé.';

  @override
  String get safeCopyOff => 'La copie est désactivée dans Réglages.';

  @override
  String get safeGroup => 'Groupe';

  @override
  String get safeNoGroup => 'Sans groupe';

  @override
  String get safeMove => 'Déplacer';

  @override
  String get safeEdit => 'Modifier';

  @override
  String safeMoreFor(String title) {
    return 'Plus pour $title';
  }

  @override
  String get safeSaveTip =>
      'Enregistrer te donne une copie normale. Ensuite, elle est à toi.';

  @override
  String get safeMoveToGroup => 'Déplacer dans un groupe';

  @override
  String safeDeleteTitle(String title) {
    return 'Supprimer $title ?';
  }

  @override
  String get safeDeleteLine =>
      'Cet élément quitte Mon coffre pour de bon. Impossible d’annuler.';

  @override
  String get safeDeleted => 'Supprimé de Mon coffre.';

  @override
  String safeMovedTo(String group) {
    return 'Déplacé dans $group.';
  }

  @override
  String get safeMovedOut => 'Retiré de son groupe.';

  @override
  String get safeSaved => 'Enregistré dans Mon coffre.';

  @override
  String get safeItemLoadFailed => 'Impossible de l’ouvrir. Réessaie.';

  @override
  String get safeSaveFailed => 'Impossible d’enregistrer. Réessaie.';

  @override
  String get safeGroupName => 'Nom du groupe';

  @override
  String get safeGroupHint => 'ex. Famille';

  @override
  String get safeAddGroup => 'Ajouter le groupe';

  @override
  String get safeNewPasswordTitle => 'Nouveau mot de passe';

  @override
  String get safeNewNoteTitle => 'Nouvelle note';

  @override
  String get safeNewFileTitle => 'Nouveau fichier';

  @override
  String get safeTitle => 'Titre';

  @override
  String get safeTitleHintPassword => 'ex. Appli bancaire';

  @override
  String get safeTitleHintNote => 'ex. Numéro de passeport';

  @override
  String get safeTitleHintFile => 'ex. Assurance habitation';

  @override
  String get safeOptional => 'facultatif';

  @override
  String get safeNoteHint => 'Tout ce que tu veux garder à l’abri';

  @override
  String get safeChooseFile => 'Choisir un fichier';

  @override
  String get safeOriginalStays => 'Ton fichier d’origine reste où il est.';

  @override
  String get safeChangeFile => 'Changer';

  @override
  String get safeChooseFileFirst => 'Choisis d’abord un fichier.';

  @override
  String get accessWelcomeLine =>
      'Verrouille-le. Seule la personne choisie peut l’ouvrir.';

  @override
  String get accessWelcomeTag => 'Sans compte · rien ne part en ligne';

  @override
  String get accessStart => 'Commencer';

  @override
  String get accessHowItWorks => 'Comment ça marche';

  @override
  String get accessHowAddPerson => 'Ajouter une personne';

  @override
  String get accessHowLockForThem => 'Sécuriser pour elle';

  @override
  String get accessHowTheyOpenOnce => 'Elle l’ouvre, une seule fois';

  @override
  String get accessWhyOnce => 'Pourquoi une seule fois ?';

  @override
  String get accessHowTip =>
      'Un seul mot de passe principal protège tout. Tu vas le créer juste après.';

  @override
  String get accessContinue => 'Continuer';

  @override
  String get accessStepPassword => 'Mot de passe';

  @override
  String get accessMakeMasterPassword => 'Créer un mot de passe principal';

  @override
  String get accessTypeItAgain => 'Retape-le';

  @override
  String get accessNoResetBold => 'Pas de réinitialisation.';

  @override
  String get accessNoResetLine =>
      'Si tu le perds ainsi que ta clé de récupération, tout est perdu.';

  @override
  String get accessUnderstandNoAccess =>
      'Je comprends : sans mot de passe ni clé, aucun accès possible.';

  @override
  String get accessPasswordsDontMatch => 'Ils ne correspondent pas encore.';

  @override
  String get accessStrengthWeak => 'Faible';

  @override
  String get accessStrengthFair => 'Moyen';

  @override
  String get accessStrengthGood => 'Bon';

  @override
  String get accessStrengthStrong => 'Fort';

  @override
  String get accessStrengthHintEmpty => 'Astuce : quelques mots au hasard.';

  @override
  String get accessStrengthHintWeak => 'Rends-le plus long.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Facile à deviner. Quelques mots au hasard sont plus solides. Tu peux quand même l’utiliser.';

  @override
  String get accessStrengthHintFair => 'Ajoute quelques mots de plus.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Il pourrait être plus solide. Ajoute quelques mots de plus. Tu peux quand même l’utiliser.';

  @override
  String get accessStrengthHintGood => 'Difficile à deviner.';

  @override
  String get accessStrengthHintStrong => 'Très difficile à deviner.';

  @override
  String accessStrengthLabel(String level) {
    return 'Force du mot de passe : $level';
  }

  @override
  String get accessShowPassword => 'Afficher le mot de passe';

  @override
  String get accessHidePassword => 'Masquer le mot de passe';

  @override
  String get accessYourRecoveryKey => 'Ta clé de récupération';

  @override
  String get accessRecoverySpare =>
      'Ta clé de secours, si tu oublies le mot de passe.';

  @override
  String get accessPrint => 'Imprimer';

  @override
  String get accessSaveAsFile => 'Enregistrer';

  @override
  String get accessSaved => 'Enregistré';

  @override
  String get accessKeepOffPhone =>
      'Garde-la hors de ce téléphone. Toute personne qui l’a peut tout ouvrir.';

  @override
  String get accessKeptItSafe => 'Je l’ai mise en lieu sûr';

  @override
  String get accessSkipForNow => 'Passer pour l’instant';

  @override
  String get accessSkipKeyTitle => 'Passer la clé de récupération ?';

  @override
  String get accessSkipKeyMessage =>
      'Si tu oublies ton mot de passe sans elle, tout est perdu. Tu pourras en créer une plus tard dans Réglages.';

  @override
  String get accessSkipKeyKeep => 'La garder maintenant';

  @override
  String get accessSkipKeyAnyway => 'Passer quand même';

  @override
  String get accessPrintPreview => 'Aperçu avant impression';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · clé de récupération';

  @override
  String get accessPrintLine1 =>
      'Ouvre Fuzzzy Ink et Mon coffre si tu oublies ton mot de passe.';

  @override
  String get accessPrintLine2 =>
      'Toute personne qui a cette clé et ton téléphone peut tout ouvrir. Garde-la loin de ton téléphone.';

  @override
  String get accessPrintLine3 =>
      'Si tu perds ton mot de passe et cette clé, rien ne peut être récupéré.';

  @override
  String accessPrintMade(String date) {
    return 'Créée le $date. Une nouvelle clé dans Réglages désactive celle-ci.';
  }

  @override
  String get accessPrintHint =>
      'Le menu de partage de ton téléphone s’ouvre. Choisis Imprimer, pas Enregistrer dans Photos ni une appli cloud.';

  @override
  String get accessPrintHintIos =>
      'Choisis une imprimante. La clé y est envoyée directement, sans copie enregistrée.';

  @override
  String get accessPrintHintMac =>
      'La fenêtre d’impression s’ouvre. Choisis ton imprimante, pas Enregistrer au format PDF.';

  @override
  String get accessPrintFailed =>
      'Impossible de créer la feuille d’impression. Essaie « Enregistrer ».';

  @override
  String get accessStepQuickUnlock => 'Déverrouillage rapide';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Déverrouiller avec Face ID ?',
        'touchId': 'Déverrouiller avec Touch ID ?',
        'fingerprint': 'Déverrouiller avec ton empreinte digitale ?',
        'face': 'Déverrouiller avec ton visage ?',
        'other': 'Déverrouiller avec ton empreinte ou ton visage ?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine =>
      'Ton mot de passe fonctionne toujours, lui aussi.';

  @override
  String get accessBioTip =>
      'Se verrouille automatiquement après 5 minutes d’absence';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Utiliser Face ID',
        'touchId': 'Utiliser Touch ID',
        'fingerprint': 'Utiliser l’empreinte digitale',
        'face': 'Utiliser le déverrouillage facial',
        'other': 'Utiliser l’empreinte ou le visage',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Pas maintenant';

  @override
  String get accessReadyTitle => 'Tout est prêt';

  @override
  String get accessAddFirstPerson => 'Ajouter ta première personne';

  @override
  String get accessLookAround => 'Jeter un œil d’abord';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink est verrouillé';

  @override
  String get accessWrongPassword => 'Ce n’est pas le bon. Réessaie.';

  @override
  String get accessTooManyTries => 'Trop d’essais.';

  @override
  String get accessForgotPassword => 'Mot de passe oublié ?';

  @override
  String get accessLinkWaiting =>
      'Un lien t’attend. Déverrouille pour l’ouvrir.';

  @override
  String get accessFileWaiting =>
      'Un fichier t’attend. Déverrouille pour l’ouvrir.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID a changé, le déverrouillage rapide est donc désactivé. Réactive-le dans Réglages.',
        'touchId':
            'Touch ID a changé, le déverrouillage rapide est donc désactivé. Réactive-le dans Réglages.',
        'fingerprint':
            'Tes empreintes digitales ont changé, le déverrouillage rapide est donc désactivé. Réactive-le dans Réglages.',
        'face':
            'Ton déverrouillage facial a changé, le déverrouillage rapide est donc désactivé. Réactive-le dans Réglages.',
        'other':
            'Ton empreinte ou ton visage a changé, le déverrouillage rapide est donc désactivé. Réactive-le dans Réglages.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Une mise à jour a désactivé le déverrouillage rapide pour le rendre plus sûr. Réactive-le dans Réglages.';

  @override
  String get accessRecoveryKeyHeader => 'Clé de récupération';

  @override
  String get accessTypeRecoveryKey => 'Tape ta clé de récupération';

  @override
  String get accessSpacesDontMatter =>
      'Les espaces et les majuscules n’ont pas d’importance.';

  @override
  String get accessNoKeyNothing => 'Pas de clé ? Alors rien ne peut l’ouvrir.';

  @override
  String get accessKeyTooShort =>
      'Une clé de récupération contient 8 groupes de 4.';

  @override
  String get accessKeyDoesntMatch =>
      'Cette clé ne correspond pas. Vérifie chaque groupe.';

  @override
  String get accessNewMasterPassword => 'Nouveau mot de passe principal';

  @override
  String get accessKeyAccepted => 'Clé acceptée.';

  @override
  String get accessSaveNewPassword => 'Enregistrer le nouveau mot de passe';

  @override
  String get accessNewPasswordSaved =>
      'Nouveau mot de passe principal enregistré.';

  @override
  String get accessSettingsKeepingSafe => 'Tout garder en sécurité';

  @override
  String get accessChangeIt => 'Le changer';

  @override
  String get accessMakeNewOne => 'En créer une nouvelle';

  @override
  String get accessNoKeyYet => 'Aucune pour l’instant';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Empreinte digitale',
        'face': 'Déverrouillage facial',
        'other': 'Empreinte ou visage',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Pas sur cet appareil';

  @override
  String get accessLockTheApp => 'Verrouiller l’appli';

  @override
  String accessLockAfter(String time) {
    return 'Après $time';
  }

  @override
  String get accessLockNow => 'Verrouiller maintenant';

  @override
  String get accessLockAfterTitle => 'Verrouiller l’appli après';

  @override
  String get accessRightAway => 'Tout de suite';

  @override
  String get accessOneMinute => '1 minute';

  @override
  String get accessFiveMinutes => '5 minutes';

  @override
  String get accessFifteenMinutes => '15 minutes';

  @override
  String get accessOneHour => '1 heure';

  @override
  String get accessRecommended => 'recommandé';

  @override
  String get accessOpensWith => 'S’ouvre avec';

  @override
  String get accessItsOwnPassword => 'Son propre mot de passe';

  @override
  String get accessCopyPasswords => 'Copier les mots de passe';

  @override
  String get accessClearsAfter30 => 'S’efface après 30 secondes';

  @override
  String get accessOff => 'Désactivé';

  @override
  String get accessSoftSoundsSoon => 'Bientôt dans une mise à jour';

  @override
  String get accessHelp => 'Aide';

  @override
  String get accessHowFuzzzyInkWorks => 'Comprendre Fuzzzy Ink';

  @override
  String get accessPrivacyTermsSupport => 'Vie privée, CGU et aide';

  @override
  String get accessOpensYourBrowser => 'Ouvre ton navigateur';

  @override
  String get accessBrowserTip =>
      'Ouvre ton navigateur. L’appli elle-même n’accède jamais à Internet.';

  @override
  String get accessDeveloper => 'Développeur';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · version $version (build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Activer Face ID',
        'touchId': 'Activer Touch ID',
        'fingerprint': 'Activer l’empreinte digitale',
        'face': 'Activer le déverrouillage facial',
        'other': 'Activer l’empreinte ou le visage',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Tape ton mot de passe principal une fois.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID pour Mon coffre',
        'touchId': 'Touch ID pour Mon coffre',
        'fingerprint': 'Empreinte digitale pour Mon coffre',
        'face': 'Déverrouillage facial pour Mon coffre',
        'other': 'Empreinte ou visage pour Mon coffre',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Tape le mot de passe propre à Mon coffre une fois.';

  @override
  String get accessTurnOn => 'Activer';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID est activé.',
        'touchId': 'Touch ID est activé.',
        'fingerprint': 'L’empreinte digitale est activée.',
        'face': 'Le déverrouillage facial est activé.',
        'other': 'Le déverrouillage par empreinte ou visage est activé.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Mot de passe de Mon coffre';

  @override
  String get accessChangeMasterPassword => 'Mot de passe principal';

  @override
  String get accessCurrentPassword => 'Mot de passe actuel';

  @override
  String get accessNewPassword => 'Nouveau mot de passe';

  @override
  String get accessRecoveryKeepsWorking =>
      'Ta clé de récupération continue de fonctionner.';

  @override
  String get accessChangePassword => 'Changer le mot de passe';

  @override
  String get accessMasterPasswordChanged => 'Mot de passe principal changé.';

  @override
  String get accessMakeNewKey => 'Créer une nouvelle clé';

  @override
  String get accessOldKeyStops => 'L’ancienne clé ne fonctionnera plus.';

  @override
  String get accessSafePasswordToo =>
      'Mon coffre a son propre mot de passe. Entre-le aussi pour que la nouvelle clé ouvre Mon coffre.';

  @override
  String get accessYourNewKey => 'Ta nouvelle clé';

  @override
  String get accessNoPasswordNoKey =>
      'Sans mot de passe ni clé, aucun accès possible.';

  @override
  String get accessNewKeyKept => 'Ta nouvelle clé de récupération est active.';

  @override
  String get accessSafeOpensWith => 'Mon coffre s’ouvre avec';

  @override
  String get accessSimplestRecommended => 'Le plus simple. Recommandé.';

  @override
  String get accessOneMoreToRemember => 'Un de plus à retenir';

  @override
  String get accessSafePassword => 'Mot de passe du coffre';

  @override
  String get accessSaveSafePassword => 'Enregistrer le mot de passe du coffre';

  @override
  String get accessSafeHasOwnPassword =>
      'Mon coffre a maintenant son propre mot de passe.';

  @override
  String get accessSafeGetsNewKey =>
      'Ensuite, tu auras une nouvelle clé de récupération. Elle ouvrira Mon coffre et l’ancienne clé ne fonctionnera plus.';

  @override
  String get accessUseMasterPassword => 'Utiliser le mot de passe principal';

  @override
  String get accessSafeUsesMaster =>
      'Mon coffre s’ouvre à nouveau avec ton mot de passe principal.';

  @override
  String get accessSafeNotMadeYet =>
      'Mon coffre n’est pas encore créé. Ouvre-le une fois depuis son onglet.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Ton mot de passe principal, pour confirmer';

  @override
  String get accessHowOnceTitle => 'Chaque élément s’ouvre une seule fois';

  @override
  String get accessHowOnceBody =>
      'L’ouvrir consomme sa clé. Une copie reste dans ton historique.';

  @override
  String get accessHowHistoryTitle => 'L’historique reste sur ce téléphone';

  @override
  String get accessHowHistoryBody =>
      'Verrouillé avec ton mot de passe principal. Un nouveau téléphone ne peut pas le lire. Enregistre l’historique d’une personne dans un fichier pour en garder une copie.';

  @override
  String get accessHowOrderTitle => 'Ouvrir les éléments dans l’ordre';

  @override
  String get accessHowOrderBody =>
      'Un très vieux message peut être trop ancien pour s’ouvrir. Demande alors à la personne de le verrouiller à nouveau.';

  @override
  String get accessHowCheckTitle => 'Vérifier une personne';

  @override
  String get accessHowCheckBody =>
      'Mêmes images sur les deux téléphones : personne ne s’est glissé entre vous. « Vérifié » est ta propre note.';

  @override
  String get accessHowLinksTitle => 'Liens';

  @override
  String get accessHowLinksBody =>
      'Ce qui suit le # n’arrive jamais sur notre site.';

  @override
  String get accessHowFilesTitle => 'Fichiers que tu enregistres';

  @override
  String get accessHowFilesBody =>
      'L’appli ne garde que des fichiers verrouillés. À toi de protéger toute copie enregistrée.';

  @override
  String get accessHowHoodTitle => 'Sous le capot';

  @override
  String get accessHowHoodBody =>
      'Les messages utilisent le double ratchet Olm (vodozemac, audité de façon indépendante) : une nouvelle clé pour chaque message. Les fichiers sont scellés par morceaux avec XChaCha20-Poly1305. Les mots de passe passent par Argon2id. Les clés restent dans le cœur natif de l’appli et ne sont jamais envoyées nulle part.';

  @override
  String get accessMoreAboutEncryption => 'En savoir plus sur le chiffrement';

  @override
  String personMoreFor(String name) {
    return 'Plus pour $name';
  }

  @override
  String get personNotCheckedLead => 'Lien pas encore vérifié.';

  @override
  String get personNotCheckedAction => 'Vérifie les images.';

  @override
  String get historyFilterAll => 'Tout';

  @override
  String get historyFilterLocked => 'Verrouillés';

  @override
  String get historyFilterOpened => 'Ouverts';

  @override
  String get historyToday => 'Aujourd’hui';

  @override
  String get historyYesterday => 'Hier';

  @override
  String get historyEmpty => 'Rien ici pour l’instant.';

  @override
  String get historyEmptyLocked => 'Rien de verrouillé pour l’instant.';

  @override
  String get historyEmptyOpened => 'Rien d’ouvert pour l’instant.';

  @override
  String get historyStaysLocked =>
      'L’historique reste verrouillé sur ce téléphone.';

  @override
  String get historyLoadError => 'Impossible de charger l’historique.';

  @override
  String waitingCardTitle(String name) {
    return '$name : en attente de confirmation';
  }

  @override
  String get waitingShareInviteAgain => 'Partager l’invitation à nouveau';

  @override
  String get waitingGotReply => 'J’ai reçu la confirmation';

  @override
  String get personMenuCheckNumbers => 'Vérifier les images';

  @override
  String get personMenuNotCheckedYet => 'Lien pas encore vérifié';

  @override
  String get personMenuSendReplyAgain => 'Renvoyer ma confirmation';

  @override
  String get personMenuSaveHistory =>
      'Enregistrer l’historique dans un fichier';

  @override
  String get personMenuSaveHistoryHint => 'Verrouillé avec un mot de passe';

  @override
  String personMenuRemove(String name) {
    return 'Retirer $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get removePersonBody =>
      'Son historique et ses fichiers seront supprimés de ce téléphone. Impossible d’annuler.';

  @override
  String get removePersonConfirm => 'Retirer';

  @override
  String removePersonDone(String name) {
    return 'Tu as retiré $name.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Impossible de retirer $name. Réessaie.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Enregistrer l’historique avec $name';
  }

  @override
  String get exportHistoryLine =>
      'Un seul fichier, verrouillé avec ce mot de passe.';

  @override
  String get exportHistoryPassword => 'Mot de passe du fichier';

  @override
  String get exportHistorySave => 'Enregistrer le fichier';

  @override
  String get exportHistorySaved => 'Historique enregistré dans un fichier.';

  @override
  String itemForName(String name) {
    return 'Pour $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Tu l’as verrouillé · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Ouvert $day · $time';
  }

  @override
  String get itemShareAgain => 'Partager à nouveau';

  @override
  String get itemCopyLocked => 'Copier (verrouillé)';

  @override
  String get itemOnlyLockedKept => 'Seule la copie verrouillée est conservée.';

  @override
  String get itemSave => 'Enregistrer';

  @override
  String get itemUnreadable =>
      'Ce message ne peut pas être lu sur ce téléphone.';

  @override
  String get itemDone => 'Terminé';

  @override
  String get inviteStepName => 'Nom';

  @override
  String get inviteStepSend => 'Envoyer';

  @override
  String get inviteWhoFor => 'C’est pour qui ?';

  @override
  String get inviteTheirName => 'Son nom';

  @override
  String get inviteNameHint => 'ex. Tamar';

  @override
  String get inviteOnlyYouSee => 'Il n’est visible que par toi.';

  @override
  String get inviteMake => 'Créer l’invitation';

  @override
  String get inviteNameTaken => 'Tu as déjà quelqu’un avec ce nom.';

  @override
  String get inviteMakeFailed => 'Impossible de créer l’invitation. Réessaie.';

  @override
  String inviteSendTo(String name) {
    return 'Envoie-la à $name';
  }

  @override
  String get inviteDoneForNow => 'Terminé pour l’instant';

  @override
  String inviteGotNameReply(String name) {
    return '$name m’a envoyé sa confirmation';
  }

  @override
  String get inviteSharedLine => 'Envoyée vers ton menu de partage.';

  @override
  String get inviteConnecting => 'Connexion…';

  @override
  String get inviteLoadFailed =>
      'Impossible de lire l’invitation. Ferme, puis ouvre-la à nouveau.';

  @override
  String get replyOpenTitle => 'Ouvrir la confirmation';

  @override
  String get pasteItHint => 'Texte ou lien copié';

  @override
  String get chooseFile => 'Choisir un fichier';

  @override
  String get chooseFileHint => 'Le fichier qu’on t’a envoyé';

  @override
  String get replyNothingToPaste =>
      'Rien à coller. Copie d’abord la confirmation.';

  @override
  String get inviteNothingToPaste =>
      'Rien à coller. Copie d’abord l’invitation.';

  @override
  String get notAReply =>
      'Ce n’est pas une confirmation. Vérifie ce que tu as collé.';

  @override
  String get couldNotReadFile => 'Impossible de lire ce fichier.';

  @override
  String get replyNotConnected =>
      'Cette confirmation ne vous a pas connectés. Demande-la à nouveau.';

  @override
  String get gotStepOpen => 'Ouvrir';

  @override
  String get gotStepReply => 'Confirmation';

  @override
  String get gotOpenTitle => 'Ouvrir l’invitation';

  @override
  String get gotInviteGood => 'L’invitation est valide.';

  @override
  String get gotInviteOlderApp =>
      'Cette invitation vient d’une ancienne version de Fuzzzy Ink. Tu ne peux vérifier cette personne qu’avec le numéro complet.';

  @override
  String get gotWhoSent => 'Qui te l’a envoyée ?';

  @override
  String get gotAccept => 'Accepter';

  @override
  String get gotOwnInviteTitle => 'C’est ta propre invitation';

  @override
  String get gotOwnInviteLine => 'Envoie-la à l’autre personne.';

  @override
  String get gotAlreadyTitle => 'Vous êtes déjà connectés';

  @override
  String get gotAlreadyLine =>
      'Cette invitation est déjà ouverte sur ce téléphone.';

  @override
  String get gotDamagedTitle => 'Impossible de l’ouvrir';

  @override
  String get gotDamagedLine =>
      'C’est peut-être incomplet ou destiné à quelqu’un d’autre. Demande à la personne de te le renvoyer.';

  @override
  String get gotAcceptFailed => 'Impossible d’accepter l’invitation. Réessaie.';

  @override
  String replySendTo(String name) {
    return 'Envoie ta confirmation à $name';
  }

  @override
  String get replySameWay => 'Par le même moyen que l’invitation.';

  @override
  String get replyCheckTip => 'Ensuite, vérifiez les images ensemble.';

  @override
  String get stepInviteOpened => 'Invitation ouverte';

  @override
  String get stepYouReply => 'Tu acceptes';

  @override
  String connectedWith(String name) {
    return 'Toi et $name, vous êtes connectés';
  }

  @override
  String isItReally(String name) {
    return 'C’est vraiment $name ?';
  }

  @override
  String get checkTogether => 'Vérifiez les images ensemble.';

  @override
  String get checkNow => 'Vérifier';

  @override
  String get checkLater => 'Plus tard';

  @override
  String get twiceTitle => 'Quelqu’un d’autre a peut-être accepté';

  @override
  String twiceLine(String name) {
    return 'Ton invitation pour $name a été acceptée deux fois.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Ne verrouille rien pour $name pour l’instant.';
  }

  @override
  String get twiceNoteRest => 'Vérifie d’abord les images.';

  @override
  String twiceRemove(String name) {
    return 'Retirer $name et réinviter';
  }

  @override
  String get safetyCompare => 'Comparez pendant un appel, ou côte à côte.';

  @override
  String get safetySame => 'Mêmes numéros';

  @override
  String get safetyDifferent => 'Numéros différents';

  @override
  String get safetyMarkNotChecked => 'Marquer comme non vérifié';

  @override
  String safetyCheckedBefore(String name) {
    return 'Tu as déjà vérifié $name.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return 'Le lien avec $name est maintenant non vérifié.';
  }

  @override
  String get safetyLoadFailed =>
      'Impossible de lire les numéros. Ferme-les et ouvre-les à nouveau.';

  @override
  String get safetySaveFailed => 'Impossible d’enregistrer. Réessaie.';

  @override
  String get infoCheckPicturesTitle => 'Pourquoi vérifier les images ?';

  @override
  String get infoCheckPicturesLine2 =>
      'Mêmes images sur les deux téléphones : personne ne s’est glissé entre vous.';

  @override
  String get picturesCompare =>
      'Pendant un appel, dites-vous les quatre images.';

  @override
  String get picturesSame => 'Mêmes images';

  @override
  String get picturesDifferent => 'Images différentes';

  @override
  String picturesWaiting(String name) {
    return 'Les images apparaissent après le premier message envoyé par $name.';
  }

  @override
  String get picturesBothPhones =>
      'Identiques seulement si les deux téléphones affichent quatre images.';

  @override
  String picturesWaitingSent(String name) {
    return '$name a déjà envoyé un message ?';
  }

  @override
  String get picturesHeldBackLead => 'Alors les images devraient être là.';

  @override
  String get picturesHeldBackRest =>
      'Quelqu’un est peut-être entre vous. Compare le numéro complet.';

  @override
  String get picturesFullNumberLink =>
      'Très confidentiel ? Compare le numéro complet.';

  @override
  String get picturesFullNumber => 'Comparer le numéro complet';

  @override
  String get picturesGridLabel => 'Images de sécurité';

  @override
  String pictureLabel(int number, String name) {
    return 'Image $number : $name';
  }

  @override
  String get picturesNone =>
      'Pas d’images pour cette connexion. Compare plutôt les numéros.';

  @override
  String get picturesMismatchTitle => 'Quelqu’un est peut-être entre vous';

  @override
  String picturesMismatchLine(String name) {
    return 'Les messages envoyés par $name ne correspondent pas à l’invitation que tu as acceptée.';
  }

  @override
  String get picturesCompareAgain => 'Comparer à nouveau';

  @override
  String get picturesLoadFailed =>
      'Impossible de charger les images. Ferme-les et ouvre-les à nouveau.';

  @override
  String mismatchLead(String name) {
    return 'N’envoie rien à $name.';
  }

  @override
  String get mismatchRest =>
      'Quelqu’un est peut-être entre vous. Retire cette personne et ajoute-la à nouveau, de préférence en face à face.';

  @override
  String checkedTitle(String name) {
    return 'C’est vraiment $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Impossible de lire ce fichier. Ouvre-le à nouveau depuis là où il se trouve.';

  @override
  String get protectionFromStart =>
      'Avec protection quantique dès le premier message.';

  @override
  String get protectionOnLead => 'Avec protection quantique.';

  @override
  String get protectionOnRest => 'Les messages précédents restent tels quels.';

  @override
  String get protectionSendingLead =>
      'Tes messages ont la protection quantique.';

  @override
  String protectionSendingRest(String name) {
    return 'Quand $name aura ouvert l’un des tiens, les siens l’auront aussi.';
  }

  @override
  String get protectionUpgradingLead =>
      'La protection quantique est en train de s’activer.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Elle sera activée quand tu auras envoyé un message, puis quand $name aura répondu.';
  }

  @override
  String get protectionNotYetLead =>
      'Sans protection quantique pour l’instant.';

  @override
  String protectionNotYetRest(String name) {
    return 'Tout continue de fonctionner. Elle s’active toute seule quand $name a la dernière version de Fuzzzy Ink et que vous envoyez chacun un message.';
  }

  @override
  String get quantumCheckOfferLead => 'La protection quantique est activée.';

  @override
  String get quantumCheckOfferAction =>
      'Compare le nouveau numéro pour la confirmer.';

  @override
  String get quantumCheckOfferDismiss => 'Pas maintenant';

  @override
  String get safetyNumberV1 =>
      'Version 1. Si l’autre téléphone affiche la version 3, envoyez chacun un message, puis comparez à nouveau. S’il n’affiche aucune version, mettez d’abord les deux applis à jour.';

  @override
  String get safetyNumberV3FromStart =>
      'Version 3. L’autre téléphone doit aussi afficher la version 3. S’il affiche la version 1, ne marque pas le lien comme vérifié : quelqu’un est peut-être entre vous. Retire cette personne et ajoute-la à nouveau.';

  @override
  String get safetyNumberV3Upgraded =>
      'Version 3. Si l’autre téléphone affiche encore la version 1, envoyez chacun un message, puis comparez à nouveau. Marque le lien comme vérifié seulement quand les deux affichent la version 3 et les mêmes numéros.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Tu as vérifié $name avant que la protection quantique soit activée. Compare encore une fois ces numéros pour la confirmer.';
  }

  @override
  String picturesVersion(int version) {
    return 'Version $version. Les deux téléphones doivent afficher la même version.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Tu as vérifié $name avant que la protection quantique soit activée. Compare le numéro complet pour la confirmer.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Sans protection quantique';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Les messages avec $name ont maintenant la protection quantique, donc celui-ci n’a pas été ouvert. Demande à $name de le verrouiller à nouveau.';
  }

  @override
  String get fileUnprotected =>
      'Ce fichier est sans protection quantique, il n’a donc pas été ouvert. Demande à la personne de le verrouiller à nouveau.';

  @override
  String get gotInviteNotProtected =>
      'Cette invitation vient d’une ancienne version de Fuzzzy Ink. Vous commencez sans protection quantique ; elle s’active toute seule dès que l’autre personne fait la mise à jour.';

  @override
  String get itemNotQuantumProtected => 'Sans protection quantique';

  @override
  String get accessKeysMissing =>
      'Les clés de Fuzzzy Ink sont absentes du stockage sécurisé des clés de cet appareil, mais tes discussions ou ton coffre sont toujours là. Rien n’a été effacé. Réessaie, ou redémarre l’appareil. Si les clés restent absentes, rien ici ne peut être ouvert, et tu peux choisir de tout effacer et recommencer.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Utilise au moins $count caractères. Quelques mots au hasard fonctionnent bien.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Plus solide avec $count caractères ou plus. Quelques mots au hasard fonctionnent bien. Tu peux quand même l’utiliser.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'Sur son téléphone, $name ne verra le nouveau numéro qu’après avoir ouvert l’un de tes nouveaux messages. Compare à ce moment-là ; d’ici là, la comparaison afficherait des numéros différents.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Impossible de lire comment cette discussion est protégée, le lien ne peut donc pas être marqué comme vérifié maintenant. Reviens en arrière et ouvre cet écran à nouveau.';

  @override
  String get replyDowngraded =>
      'Cette confirmation n’a pas la protection demandée par ton invitation. Quelqu’un est peut-être entre vous. Ne l’utilise pas ; crée une nouvelle invitation, de préférence en face à face.';

  @override
  String get openErrorDowngradedTitle =>
      'Confirmation sans la protection demandée par ton invitation';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Quelqu’un est peut-être entre vous. Ne l’utilise pas. Si tu as un doute sur $name, comparez vos numéros, de préférence en face à face.';
  }

  @override
  String get openErrorUnplacedLine =>
      'C’est peut-être trop ancien, déjà ouvert sur ce téléphone ou destiné à quelqu’un d’autre.';

  @override
  String get historyNotSavedYet =>
      'Impossible de l’ajouter à l’historique pour l’instant. Il est gardé en sécurité et sera ajouté au prochain déverrouillage.';

  @override
  String get openErrorKeptTitle => 'Pas encore ouvert';

  @override
  String get fileKeptInHistory =>
      'Il est gardé en sécurité. Ouvre-le depuis l’historique de cette personne.';

  @override
  String get eraseFailed =>
      'Impossible de tout effacer. Pour recommencer, vide le stockage de Fuzzzy Ink dans les réglages de l’appareil, ou supprime l’appli et réinstalle-la.';

  @override
  String get lockTextTooLong =>
      'Ce texte est trop long pour être verrouillé comme message. Raccourcis-le, ou enregistre-le dans un fichier et verrouille ce fichier.';

  @override
  String get openErrorTooLongLine =>
      'Ce texte dépasse la longueur maximale d’un message verrouillé. Si tu as copié plus que le message, ne copie que le message. S’il s’agit vraiment d’un seul long message, demande à la personne qui l’a envoyé d’enregistrer le texte dans un fichier et de verrouiller ce fichier.';

  @override
  String get historyTooLargeToKeep =>
      'Ce message était trop volumineux pour être gardé dans l’historique.';

  @override
  String dropForName(String name) {
    return 'À verrouiller pour $name, ou à ouvrir.';
  }

  @override
  String get dropUnreadable =>
      'Impossible de lire ce que tu as déposé. Enregistre-le d’abord sur cet ordinateur, puis dépose-le ici.';

  @override
  String get filesTitle => 'Tes fichiers';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers à verrouiller',
      one: '1 fichier à verrouiller',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers à ouvrir',
      one: '1 fichier à ouvrir',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Impossible à utiliser';

  @override
  String get filesNotOpened => 'Non ouverts';

  @override
  String get filesNotLocked => 'Non verrouillés';

  @override
  String get filesAdd => 'Ajouter des fichiers';

  @override
  String filesRemove(String file) {
    return 'Retirer $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers étaient déjà dans la liste.',
      one: '1 fichier était déjà dans la liste.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Verrouille ou ouvre d’abord les autres fichiers, ou retire-les.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Tu pourras verrouiller pour $name une fois que vous serez connectés.';
  }

  @override
  String fileFromOther(String name) {
    return 'Il vient de $name, donc il ira dans l’historique de $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Un message de $name';
  }

  @override
  String get fileInvite => 'Une invitation';

  @override
  String fileReplyFor(String name) {
    return 'Une confirmation pour ton invitation à $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Il y a deux confirmations différentes pour ton invitation à $name, donc quelqu’un d’autre l’a peut-être acceptée. Demande à $name laquelle est la sienne et retire l’autre.';
  }

  @override
  String get fileIsFolder =>
      'C’est un dossier. Ajoute les fichiers qu’il contient.';

  @override
  String get fileMissing =>
      'Il n’est plus là. Il a peut-être été déplacé ou supprimé.';

  @override
  String get fileOnlyNamedLocked =>
      'Son nom finit par .fuzz, mais Fuzzzy Ink ne l’a pas verrouillé.';

  @override
  String get fileStopped => 'Arrêté avant d’être ouvert.';

  @override
  String get fileNotLocked => 'Impossible de verrouiller celui-ci. Réessaie.';

  @override
  String get fileRead => 'Lire';

  @override
  String fileOpenNamed(String file) {
    return 'Ouvrir $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Enregistrer $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Fichier $position sur $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ces $count fichiers vont dans « Ouvrir », pas dans « Verrouiller »',
      one: 'Ce fichier va dans « Ouvrir », pas dans « Verrouiller »',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Verrouiller quand même';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers verrouillés pour $name',
      one: '1 fichier verrouillé pour $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers verrouillés avec un mot de passe',
      one: '1 fichier verrouillé avec un mot de passe',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Rien n’a été verrouillé';

  @override
  String lockedOpenTogether(String name) {
    return 'Demande à $name de les ouvrir tous ensemble, ou les plus anciens d’abord. Si on ouvre les plus récents en premier, on ne peut plus ouvrir les plus anciens.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Partager $count fichiers verrouillés',
      one: 'Partager 1 fichier verrouillé',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Envoyer en tant que fichiers';

  @override
  String get shareSendFilesHint => 'Tous ensemble';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers ont besoin d’un mot de passe',
      one: '1 fichier a besoin de son mot de passe',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ça en a ouvert certains. $count fichiers ont besoin d’un autre mot de passe.',
      one:
          'Ça a ouvert les autres. 1 fichier a besoin d’un autre mot de passe.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Pas encore ouvert. Un élément plus ancien de $name doit d’abord être ouvert.';
  }

  @override
  String get openOlderTitle => 'Il manque quelque chose de plus ancien';

  @override
  String openOlderMissing(String name) {
    return 'Des éléments plus anciens de $name ne sont pas ici. Si tu en as reçu d’autres, ouvre-les d’abord : après avoir ouvert ceci, ils ne s’ouvriront peut-être plus.';
  }

  @override
  String get openAnyway => 'Ouvrir quand même';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Certains fichiers avaient le même nom, donc $count d’entre eux ne sont pas arrivés. Choisis-les à nouveau, un par un.',
      one:
          'Deux fichiers avaient le même nom, donc un seul est arrivé. Choisis l’autre à nouveau.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'L’appli s’est verrouillée avant de terminer $count fichiers. Choisis-les à nouveau.',
      one:
          'L’appli s’est verrouillée avant de terminer 1 fichier. Choisis-le à nouveau.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Maintenant, envoie-les.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Ils ne peuvent être ouverts que par $name, chacun une seule fois.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Ils ne peuvent être ouverts que par $name.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Verrouillage pour $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Ouverture des fichiers envoyés par $name';
  }

  @override
  String get queueLockingWithPassword => 'Verrouillage avec un mot de passe';

  @override
  String get queueOpeningWithPassword => 'Ouverture avec un mot de passe';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restants',
      one: '1 restant',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'En attente';

  @override
  String get queueGoesOn =>
      'Tu peux quitter cette page. Ça continue tout seul.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers verrouillés',
      one: '1 fichier verrouillé',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers ouverts',
      one: '1 fichier ouvert',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non traités',
      one: '1 non traité',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Effacer ces résultats';

  @override
  String get queueStoppedBeforeLock => 'Arrêté avant d’être verrouillé.';

  @override
  String get queueTakeOffTitle => 'Le retirer de la liste ?';

  @override
  String queueTakeOffLine(String name) {
    return 'D’autres éléments envoyés par $name attendent d’être ouverts. Après ça, celui-ci, ou un plus ancien qui n’est pas là, pourrait ne plus s’ouvrir.';
  }

  @override
  String get queueKeepOnList => 'Le garder';

  @override
  String get queueTakeOff => 'Le retirer';
}
