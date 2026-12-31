import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'fuzzzy_ink_localizations_af.dart';
import 'fuzzzy_ink_localizations_az.dart';
import 'fuzzzy_ink_localizations_bs.dart';
import 'fuzzzy_ink_localizations_de.dart';
import 'fuzzzy_ink_localizations_en.dart';
import 'fuzzzy_ink_localizations_es.dart';
import 'fuzzzy_ink_localizations_fil.dart';
import 'fuzzzy_ink_localizations_fr.dart';
import 'fuzzzy_ink_localizations_hr.dart';
import 'fuzzzy_ink_localizations_it.dart';
import 'fuzzzy_ink_localizations_ka.dart';
import 'fuzzzy_ink_localizations_pt.dart';
import 'fuzzzy_ink_localizations_sq.dart';
import 'fuzzzy_ink_localizations_sw.dart';
import 'fuzzzy_ink_localizations_zu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of FuzzzyInkLocalizations
/// returned by `FuzzzyInkLocalizations.of(context)`.
///
/// Applications need to include `FuzzzyInkLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated_localizations/fuzzzy_ink_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: FuzzzyInkLocalizations.localizationsDelegates,
///   supportedLocales: FuzzzyInkLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the FuzzzyInkLocalizations.supportedLocales
/// property.
abstract class FuzzzyInkLocalizations {
  FuzzzyInkLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static FuzzzyInkLocalizations? of(BuildContext context) {
    return Localizations.of<FuzzzyInkLocalizations>(
        context, FuzzzyInkLocalizations);
  }

  static const LocalizationsDelegate<FuzzzyInkLocalizations> delegate =
      _FuzzzyInkLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('af'),
    Locale('az'),
    Locale('bs'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fil'),
    Locale('fr'),
    Locale('hr'),
    Locale('it'),
    Locale('ka'),
    Locale('pt'),
    Locale('sq'),
    Locale('sw'),
    Locale('zu')
  ];

  /// No description provided for @fuzzzyInk.
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Ink'**
  String get fuzzzyInk;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @failedToCreateChat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the person. Try again.'**
  String get failedToCreateChat;

  /// No description provided for @failedToReadAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the acceptance.'**
  String get failedToReadAcceptance;

  /// No description provided for @deleteChat.
  ///
  /// In en, this message translates to:
  /// **'Remove person'**
  String get deleteChat;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @copiedToTheClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to the clipboard.'**
  String get copiedToTheClipboard;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @areYouSureYouWantToDeleteChatWith.
  ///
  /// In en, this message translates to:
  /// **'Remove {personName}?'**
  String areYouSureYouWantToDeleteChatWith(Object personName);

  /// No description provided for @failedToGetAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the acceptance.'**
  String get failedToGetAcceptance;

  /// No description provided for @errorPickingFiles.
  ///
  /// In en, this message translates to:
  /// **'Error picking files.'**
  String get errorPickingFiles;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @failedToProcessFiles.
  ///
  /// In en, this message translates to:
  /// **'Failed to process files'**
  String get failedToProcessFiles;

  /// No description provided for @chatWithIndicatedNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'You already have someone with this name.'**
  String get chatWithIndicatedNameAlreadyExists;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @dropFilesHere.
  ///
  /// In en, this message translates to:
  /// **'Drop files here'**
  String get dropFilesHere;

  /// No description provided for @basicEncryption.
  ///
  /// In en, this message translates to:
  /// **'Basic Encryption'**
  String get basicEncryption;

  /// No description provided for @customKey.
  ///
  /// In en, this message translates to:
  /// **'Custom Key'**
  String get customKey;

  /// No description provided for @enterYourSecretKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your secret key'**
  String get enterYourSecretKey;

  /// No description provided for @textToEncryptDecrypt.
  ///
  /// In en, this message translates to:
  /// **'Text to encrypt or decrypt'**
  String get textToEncryptDecrypt;

  /// No description provided for @encryptText.
  ///
  /// In en, this message translates to:
  /// **'Encrypt Text'**
  String get encryptText;

  /// No description provided for @decryptText.
  ///
  /// In en, this message translates to:
  /// **'Decrypt Text'**
  String get decryptText;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @processSelectedFiles.
  ///
  /// In en, this message translates to:
  /// **'Process Selected Files'**
  String get processSelectedFiles;

  /// No description provided for @pleaseEnterAKey.
  ///
  /// In en, this message translates to:
  /// **'Please enter a key'**
  String get pleaseEnterAKey;

  /// No description provided for @pleaseSelectFilesToProcess.
  ///
  /// In en, this message translates to:
  /// **'Please select files to process'**
  String get pleaseSelectFilesToProcess;

  /// No description provided for @anUnknownErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An unknown error occurred'**
  String get anUnknownErrorOccurred;

  /// No description provided for @textAndKeyCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Text and key cannot be empty'**
  String get textAndKeyCannotBeEmpty;

  /// No description provided for @encryptionFailed.
  ///
  /// In en, this message translates to:
  /// **'Encryption failed'**
  String get encryptionFailed;

  /// No description provided for @encryptedTextAndKeyCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Encrypted text and key cannot be empty'**
  String get encryptedTextAndKeyCannotBeEmpty;

  /// No description provided for @decryptionFailedCheckYourKeyOrEncryptedText.
  ///
  /// In en, this message translates to:
  /// **'Decryption failed. Check your key or the encrypted text.'**
  String get decryptionFailedCheckYourKeyOrEncryptedText;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @invalidLink.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid or corrupted.'**
  String get invalidLink;

  /// No description provided for @alreadyConnected.
  ///
  /// In en, this message translates to:
  /// **'Already connected!'**
  String get alreadyConnected;

  /// No description provided for @cantAcceptOwnInvitation.
  ///
  /// In en, this message translates to:
  /// **'You can\'t accept your own invite.'**
  String get cantAcceptOwnInvitation;

  /// No description provided for @chatNotFoundForAcceptance.
  ///
  /// In en, this message translates to:
  /// **'This acceptance doesn\'t match any invite you sent.'**
  String get chatNotFoundForAcceptance;

  /// No description provided for @failedToProcessAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this acceptance link.'**
  String get failedToProcessAcceptance;

  /// No description provided for @vaultUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get vaultUntitled;

  /// No description provided for @vaultSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get vaultSave;

  /// No description provided for @vaultPasswords.
  ///
  /// In en, this message translates to:
  /// **'Passwords'**
  String get vaultPasswords;

  /// No description provided for @vaultNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get vaultNotes;

  /// No description provided for @vaultFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get vaultFiles;

  /// No description provided for @vaultFileLabel.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get vaultFileLabel;

  /// No description provided for @vaultAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vaultAll;

  /// No description provided for @vaultPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get vaultPasswordLabel;

  /// No description provided for @vaultNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get vaultNoteLabel;

  /// No description provided for @vaultIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get vaultIncorrectPassword;

  /// No description provided for @vaultForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password? Your data is encrypted and cannot be recovered.'**
  String get vaultForgotPassword;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknownError;

  /// No description provided for @keyStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak (Too short)'**
  String get keyStrengthWeak;

  /// No description provided for @keyStrengthModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate (Consider adding numbers or letters)'**
  String get keyStrengthModerate;

  /// No description provided for @keyStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get keyStrengthStrong;

  /// No description provided for @keyStrengthGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get keyStrengthGood;

  /// No description provided for @processingFile.
  ///
  /// In en, this message translates to:
  /// **'Processing: {fileName} -> {progress}%'**
  String processingFile(Object fileName, Object progress);

  /// No description provided for @processingFailed.
  ///
  /// In en, this message translates to:
  /// **'Processing Failed'**
  String get processingFailed;

  /// No description provided for @chatUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Fuzzzy Ink'**
  String get chatUnlockTitle;

  /// No description provided for @chatAuthIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get chatAuthIncorrectPassword;

  /// No description provided for @chatAuthUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get chatAuthUnlock;

  /// No description provided for @chatAuthResecuringKeys.
  ///
  /// In en, this message translates to:
  /// **'Re-securing your keys…'**
  String get chatAuthResecuringKeys;

  /// No description provided for @benchmarkFileEncryption.
  ///
  /// In en, this message translates to:
  /// **'Benchmark locking files (dev)'**
  String get benchmarkFileEncryption;

  /// No description provided for @benchmarkFileEncryptionDescription.
  ///
  /// In en, this message translates to:
  /// **'Locks and opens a 64 MiB test file and reports MB/s'**
  String get benchmarkFileEncryptionDescription;

  /// No description provided for @benchmarkResult.
  ///
  /// In en, this message translates to:
  /// **'Benchmark result'**
  String get benchmarkResult;

  /// No description provided for @benchmarkResultSummary.
  ///
  /// In en, this message translates to:
  /// **'Encrypt: {encrypt} MB/s · Decrypt: {decrypt} MB/s ({sizeMiB} MiB)\nArgon2id: {encryptKdf} s / {decryptKdf} s (not in the MB/s)\n{device} · {buildMode} build'**
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @chatAuthPasswordTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Use a longer one with letters, numbers and symbols.'**
  String get chatAuthPasswordTooWeak;

  /// Shown when a new master password or a new password for the safe is asked for and nothing was typed. Any other password is taken there; its strength is only a suggestion (owner decision, 2026-12-23). Passwords that lock something leaving the device keep the strength rule.
  ///
  /// In en, this message translates to:
  /// **'Type a password first.'**
  String get accessPasswordFirst;

  /// No description provided for @biometricNotStrongEnough.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face unlock on this device isn\'t strong enough to protect your password. Keep unlocking with your password.'**
  String get biometricNotStrongEnough;

  /// No description provided for @biometricNotTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'Quick unlock was not turned on.'**
  String get biometricNotTurnedOn;

  /// No description provided for @vaultBiometricInvalidated.
  ///
  /// In en, this message translates to:
  /// **'Your fingerprint or face changed, so quick unlock was turned off. Turn it on again in Settings.'**
  String get vaultBiometricInvalidated;

  /// No description provided for @invitationAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'This invite was already used.'**
  String get invitationAlreadyUsed;

  /// No description provided for @invalidInvitation.
  ///
  /// In en, this message translates to:
  /// **'This invite is not valid or is damaged.'**
  String get invalidInvitation;

  /// No description provided for @invalidAcceptance.
  ///
  /// In en, this message translates to:
  /// **'This acceptance is not valid or is damaged.'**
  String get invalidAcceptance;

  /// No description provided for @wrongChatBlob.
  ///
  /// In en, this message translates to:
  /// **'This belongs to a different person.'**
  String get wrongChatBlob;

  /// No description provided for @corruptBlob.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid locked message.'**
  String get corruptBlob;

  /// No description provided for @safetyNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety number'**
  String get safetyNumberTitle;

  /// No description provided for @safetyNumberVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}. If the other person sees another version, or none, update both apps before comparing.'**
  String safetyNumberVersion(int version);

  /// No description provided for @wrongPasswordFile.
  ///
  /// In en, this message translates to:
  /// **'Wrong password — this file doesn\'t open with it.'**
  String get wrongPasswordFile;

  /// No description provided for @fileStillArriving.
  ///
  /// In en, this message translates to:
  /// **'This file is still being written — wait until it has fully arrived, then try again.'**
  String get fileStillArriving;

  /// No description provided for @fileCannotBeOpenedAskToResend.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be opened; ask the sender to send it again.'**
  String get fileCannotBeOpenedAskToResend;

  /// No description provided for @basicsWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect key — this text doesn\'t open with it.'**
  String get basicsWrongPassword;

  /// No description provided for @forwardSecrecyTitle.
  ///
  /// In en, this message translates to:
  /// **'Opened once, on this device'**
  String get forwardSecrecyTitle;

  /// No description provided for @forwardSecrecyNotice.
  ///
  /// In en, this message translates to:
  /// **'Each locked message can be opened once, on this device only. Your history stays in the app — export an archive to back it up. A new device cannot read old messages.'**
  String get forwardSecrecyNotice;

  /// No description provided for @aboutEncryptionTitle.
  ///
  /// In en, this message translates to:
  /// **'About encryption'**
  String get aboutEncryptionTitle;

  /// No description provided for @aboutEncryptionHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your history on this device'**
  String get aboutEncryptionHistoryTitle;

  /// No description provided for @aboutEncryptionBodyHistory.
  ///
  /// In en, this message translates to:
  /// **'Every text you lock or open is kept in the app, sealed per person under a key only this device holds. Your master password protects every key: without it, or your recovery key, nothing kept here can be opened. My safe opens with the master password or with a password of its own; giving it its own password also gives it a new key and a new recovery key. Files are kept the same way: the app keeps only the sealed file and unlocks it for the moment you open, save or share it. A file you save or share is yours — it leaves the app as an ordinary file, so protect it like any other file. The app locks itself after the idle time you choose, and when it has been in the background for a while. If you turn on fingerprint or face unlock, your password is stored on this device so your fingerprint or face can release it.'**
  String get aboutEncryptionBodyHistory;

  /// No description provided for @aboutEncryptionWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Open in order'**
  String get aboutEncryptionWindowTitle;

  /// No description provided for @aboutEncryptionBodyWindow.
  ///
  /// In en, this message translates to:
  /// **'The app keeps keys for skipped messages, but not without limit. A message more than 63 behind the newest one you already opened from that person can no longer be opened — the app says it is too old — and no more than 40 skipped messages are kept at once. You cannot open your own sent messages either; that is why the app keeps what you sent.'**
  String get aboutEncryptionBodyWindow;

  /// No description provided for @aboutEncryptionLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Message links'**
  String get aboutEncryptionLinksTitle;

  /// No description provided for @aboutEncryptionBodyLinks.
  ///
  /// In en, this message translates to:
  /// **'A link carries only the locked message, after the # — the part a browser never sends to any server. A link never opens anything by itself: the app shows who it is from and opens it only when you tap Open. An acceptance link connects you only when you tap Connect.'**
  String get aboutEncryptionBodyLinks;

  /// No description provided for @aboutEncryptionErrorsTitle.
  ///
  /// In en, this message translates to:
  /// **'What the errors mean'**
  String get aboutEncryptionErrorsTitle;

  /// No description provided for @aboutEncryptionBodyErrors.
  ///
  /// In en, this message translates to:
  /// **'“Already opened”: this message was opened on this device before, or its one-time key is gone — more than 40 messages before it were skipped, or the conversation has moved on several rounds since — so it can never be read here. “Not a valid locked message”: it is damaged, incomplete, or belongs to a different person — the app cannot tell these apart. “Too old”: it is more than 63 messages behind the newest one you already opened from that person. “Incorrect key” / “Wrong password” (Basics): the key or password does not match, or the text or file is damaged — the app cannot tell these apart either. For files, a receive that fails or is cancelled after it started has already used the file’s one-time key: ask the sender to send the file again.'**
  String get aboutEncryptionBodyErrors;

  /// No description provided for @aboutEncryptionBodySafetyNumber.
  ///
  /// In en, this message translates to:
  /// **'Each person you connect with has four safety pictures and a 60-digit safety number, both worked out from the two devices’ identity keys. Say the pictures to each other on a call, or compare the number by voice or in person: if they match, nobody sat in the middle when you connected. The person who accepted the invite sees the pictures after the first message from the person who sent it. “Checked” is your own note that you did this — the app cannot check it for you.'**
  String get aboutEncryptionBodySafetyNumber;

  /// No description provided for @aboutEncryptionUnderTheHoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Under the hood'**
  String get aboutEncryptionUnderTheHoodTitle;

  /// No description provided for @aboutEncryptionBodyUnderTheHood.
  ///
  /// In en, this message translates to:
  /// **'Messages use the Olm double ratchet (vodozemac, independently audited) — a fresh key per message, which is what makes a locked message single-use. Files are sealed with XChaCha20-Poly1305 in chunks; a damaged file is refused and nothing is left on disk. Passwords go through Argon2id. Your secret keys live in the app’s native core and are never sent anywhere. There is no web version: the core is native code.'**
  String get aboutEncryptionBodyUnderTheHood;

  /// No description provided for @alreadyReceived.
  ///
  /// In en, this message translates to:
  /// **'This file was already received on this device — it can\'t be opened a second time.'**
  String get alreadyReceived;

  /// No description provided for @fileTooOld.
  ///
  /// In en, this message translates to:
  /// **'This file is too old to open — many newer messages were opened first.'**
  String get fileTooOld;

  /// No description provided for @fileCorrupt.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid locked file — it is damaged, incomplete, or from a different person.'**
  String get fileCorrupt;

  /// No description provided for @fileCancelled.
  ///
  /// In en, this message translates to:
  /// **'Receiving was cancelled — this file can\'t be opened on this device now; ask the sender to send it again.'**
  String get fileCancelled;

  /// No description provided for @exportChatArchiveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the history as a file.'**
  String get exportChatArchiveFailed;

  /// No description provided for @exportChatArchiveNothingToExport.
  ///
  /// In en, this message translates to:
  /// **'There is no history to save yet.'**
  String get exportChatArchiveNothingToExport;

  /// No description provided for @exportChatArchiveStoreLocked.
  ///
  /// In en, this message translates to:
  /// **'Unlock Fuzzzy Ink first — your history cannot be read while it is locked.'**
  String get exportChatArchiveStoreLocked;

  /// No description provided for @couldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Could not open file.'**
  String get couldNotOpenFile;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @dataDeletion.
  ///
  /// In en, this message translates to:
  /// **'Deleting your data'**
  String get dataDeletion;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get couldNotOpenLink;

  /// No description provided for @biometricUnlockChats.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to unlock Fuzzzy Ink'**
  String get biometricUnlockChats;

  /// No description provided for @biometricUnlockVault.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to open My safe'**
  String get biometricUnlockVault;

  /// No description provided for @biometricUnlockVaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Open My safe'**
  String get biometricUnlockVaultTitle;

  /// No description provided for @biometricSavePassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to turn on quick unlock'**
  String get biometricSavePassword;

  /// No description provided for @vaultMoveUnfinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'My safe wasn\'t moved'**
  String get vaultMoveUnfinishedTitle;

  /// No description provided for @vaultMoveUnfinishedMessage.
  ///
  /// In en, this message translates to:
  /// **'My safe couldn\'t be moved to its protected place in the app. Nothing was deleted. Close and reopen the app to try again.'**
  String get vaultMoveUnfinishedMessage;

  /// No description provided for @copyRefused.
  ///
  /// In en, this message translates to:
  /// **'Only sealed text can be copied.'**
  String get copyRefused;

  /// No description provided for @vaultCopyPassword.
  ///
  /// In en, this message translates to:
  /// **'Copy password'**
  String get vaultCopyPassword;

  /// No description provided for @saveFile.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveFile;

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get fileSaved;

  /// No description provided for @couldNotSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file.'**
  String get couldNotSaveFile;

  /// No description provided for @unfuzzingFile.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get unfuzzingFile;

  /// No description provided for @fileNoPreview.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be shown in the app. Save it to open it with another app.'**
  String get fileNoPreview;

  /// No description provided for @basicsFuzzedFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Locked files kept in the app'**
  String get basicsFuzzedFilesTitle;

  /// No description provided for @masterPassword.
  ///
  /// In en, this message translates to:
  /// **'Master password'**
  String get masterPassword;

  /// No description provided for @masterPasswordPreviousData.
  ///
  /// In en, this message translates to:
  /// **'This version uses a master password. People, history and My safe from the earlier test version can\'t be opened with it, so they will be removed. Files you saved stay where they are.'**
  String get masterPasswordPreviousData;

  /// No description provided for @accessSetupInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Setup didn\'t finish last time. A recovery key you saw then won\'t work. You\'ll get a new one.'**
  String get accessSetupInterrupted;

  /// No description provided for @masterPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Your keys could not be created. Try again.'**
  String get masterPasswordFailed;

  /// No description provided for @recoveryKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery key'**
  String get recoveryKeyTitle;

  /// No description provided for @recoveryKeySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The recovery key was not saved.'**
  String get recoveryKeySaveFailed;

  /// No description provided for @recoveryKeyFileText.
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Ink recovery key\n\n{key}\n\nIf you forget your master password, this key lets you set a new one. Keep it somewhere safe, away from the device. Without your password or this recovery key, nobody — not even us — can get your data back.\n'**
  String recoveryKeyFileText(String key);

  /// No description provided for @recoveryKeyField.
  ///
  /// In en, this message translates to:
  /// **'Recovery key'**
  String get recoveryKeyField;

  /// No description provided for @recoveryKeyTypo.
  ///
  /// In en, this message translates to:
  /// **'This recovery key has a typo. Check each group of four.'**
  String get recoveryKeyTypo;

  /// No description provided for @recoveryKeyWrong.
  ///
  /// In en, this message translates to:
  /// **'This recovery key does not open this app.'**
  String get recoveryKeyWrong;

  /// No description provided for @chatUnlockErase.
  ///
  /// In en, this message translates to:
  /// **'Erase everything and start over'**
  String get chatUnlockErase;

  /// No description provided for @eraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase everything?'**
  String get eraseTitle;

  /// No description provided for @eraseMessage.
  ///
  /// In en, this message translates to:
  /// **'Your people, history, My safe and settings leave this device for good. There is no undo. Files you saved stay where they are.'**
  String get eraseMessage;

  /// No description provided for @eraseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Erase everything'**
  String get eraseConfirm;

  /// No description provided for @storageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Ink can\'t read this device\'s secure key storage, so it stays locked. Try again; if it keeps happening, restart the device.'**
  String get storageUnavailable;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @appLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock Fuzzzy Ink'**
  String get appLockNow;

  /// No description provided for @autoLockSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The setting was not saved.'**
  String get autoLockSaveFailed;

  /// No description provided for @vaultRecoveryUseMasterPassword.
  ///
  /// In en, this message translates to:
  /// **'Open My safe with my master password'**
  String get vaultRecoveryUseMasterPassword;

  /// No description provided for @vaultRecoverySubmit.
  ///
  /// In en, this message translates to:
  /// **'Open My safe'**
  String get vaultRecoverySubmit;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'My safe'**
  String get tabMySafe;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get homeLockTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'For one person'**
  String get homeLockSubtitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeOpenTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'What you got'**
  String get homeOpenSubtitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get homePeople;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'People · {count}'**
  String homePeopleCount(int count);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get homeAdd;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get homeAddPerson;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'No one yet'**
  String get homeNoOneYet;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your people. Close and open the app again.'**
  String get homeLoadError;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You send an invite'**
  String get stepYouSendInvite;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'They accept'**
  String get stepTheyReply;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Invite sent'**
  String get stepInviteSent;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'{name} accepts'**
  String stepNameReplies(String name);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock for each other'**
  String get stepLockForEachOther;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepsProgress(int step, int total);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · {label}'**
  String stepsProgressWithLabel(int step, int total, String label);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Done: {step}'**
  String stepDone(String step);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String stepNext(String step);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send an invite'**
  String get addSendInvite;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You start'**
  String get addYouStart;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'I got an invite'**
  String get addGotInvite;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'They started'**
  String get addTheyStarted;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Waiting for acceptance'**
  String get chipWaitingForReply;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get chipChecked;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get chipNotChecked;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Then you can lock for each other'**
  String get personRowWaitingLine;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Once {name} accepts, you can lock messages for each other.'**
  String waitNoteReply(String name);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send the invite any way, even publicly. It stays safe.'**
  String get waitNoteAnyWay;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get linkWhy;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'How?'**
  String get linkHow;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get linkMore;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opens an explanation'**
  String get linkOpensExplanation;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Why no reset?'**
  String get infoNoResetTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your password never leaves this phone.'**
  String get infoNoResetLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'We can\'t see it, so no one can reset it.'**
  String get infoNoResetLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your recovery key is the only spare.'**
  String get infoNoResetLine3;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your recovery key'**
  String get infoRecoveryKeyTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your spare if you forget the password.'**
  String get infoRecoveryKeyLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'It opens Fuzzzy Ink, and My safe too.'**
  String get infoRecoveryKeyLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Print it or save it off this phone. Anyone with it and your phone can open everything.'**
  String get infoRecoveryKeyLine3;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Why only once?'**
  String get infoOpensOnceTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Each locked thing has its own key.'**
  String get infoOpensOnceLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opening it uses the key up, on any phone.'**
  String get infoOpensOnceLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'A copy stays in your history, locked.'**
  String get infoOpensOnceLine3;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Safe to send anywhere'**
  String get infoSafeAnywhereTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'An invite can\'t open anything.'**
  String get infoSafeAnywhereLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Only their acceptance connects you two.'**
  String get infoSafeAnywhereLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Then you check pictures together, so you know it\'s them.'**
  String get infoSafeAnywhereLine3;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Why check numbers?'**
  String get infoCheckNumbersTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Anyone who saw your invite could accept it.'**
  String get infoCheckNumbersLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Same numbers on both phones: nobody got in between.'**
  String get infoCheckNumbersLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Where do files go?'**
  String get infoFilesTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Ink keeps only the locked copy.'**
  String get infoFilesLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Open shows it here. Nothing is saved.'**
  String get infoFilesLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save gives you a normal copy. From then on it\'s yours to protect.'**
  String get infoFilesLine3;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Why no copying?'**
  String get infoNoCopyingTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'What you open stays inside Fuzzzy Ink.'**
  String get infoNoCopyingLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Only locked text can be copied. It is safe anywhere.'**
  String get infoNoCopyingLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locking with a password'**
  String get infoPasswordLockingTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Anyone with the password can open it.'**
  String get infoPasswordLockingLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Say the password. Never send it with the locked thing.'**
  String get infoPasswordLockingLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'My safe\'s own password'**
  String get infoSafePasswordTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'One more password to remember.'**
  String get infoSafePasswordLine1;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Forgot it? Your recovery key opens My safe too.'**
  String get infoSafePasswordLine2;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'No copy · no screenshots'**
  String get tagNoCopyNoScreenshots;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'No copy'**
  String get tagNoCopy;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Who\'s it for?'**
  String get lockWhoTitle;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock with a password'**
  String get lockWithPassword;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'No invite needed'**
  String get lockNoInviteNeeded;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Add a person first'**
  String get lockAddPersonFirst;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Open what you got'**
  String get openWhatYouGot;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Paste it'**
  String get openPasteIt;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked text, invite or acceptance'**
  String get openPasteItHint;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Links and QR codes come here. Nothing opens until you tap Open.'**
  String get openLinksTip;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Nothing to paste. Copy the locked text first.'**
  String get openNothingToPaste;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked with a password'**
  String get openLockedWithPassword;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get lockStepWho;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get lockStepWhat;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock for {name}'**
  String lockForName(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get lockKindMessage;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get lockKindFile;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Write your message…'**
  String get lockWriteMessageHint;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Only {name} can open it, once.'**
  String lockOnlyNameOnce(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get lockChooseFile;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Or drop them here on a computer'**
  String get lockDropHint;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get lockChangeFile;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Password for this'**
  String get lockPasswordLabel;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Say the password. Don\'t send it.'**
  String get lockSayPassword;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lockAction;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Write something first.'**
  String get lockWriteSomethingFirst;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Choose a file first.'**
  String get lockChooseFileFirst;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'It needs to reach Good.'**
  String get lockPasswordNotGood;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t lock it. Try again.'**
  String get lockFailed;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Stopped. Nothing was kept.'**
  String get lockStoppedNothingKept;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locking'**
  String get workingLocking;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get workingOpening;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get workingStarting;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get workingPause;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Go on'**
  String get workingGoOn;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get workingPaused;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked for {name}'**
  String lockedForName(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked with a password'**
  String get lockedWithPassword;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Now send it.'**
  String get lockedNowSendIt;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Sent to your share menu.'**
  String get lockedSentToShareMenu;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Share again'**
  String get lockedShareAgain;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Copy locked text'**
  String get lockedCopyText;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save locked file'**
  String get lockedSaveFile;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get flowDone;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get openChooseFile;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'One or more .fuzz files'**
  String get openChooseFileHint;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get openReading;

  /// A message came by link: nothing is opened until the person taps Open (security review 2026-10-26).
  ///
  /// In en, this message translates to:
  /// **'Open the message from {name}?'**
  String openLinkTitle(String name);

  /// A person's locked file another app handed over: nothing is opened until the person taps Open (security review 2026-10-26).
  ///
  /// In en, this message translates to:
  /// **'Open the file from {name}?'**
  String openArrivedFileTitle(String name);

  /// Security review fixes 2026-10-26.
  ///
  /// In en, this message translates to:
  /// **'It opens once, then it stays in your history with them.'**
  String get openLinkLine;

  /// Security review fixes 2026-10-26.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLinkOpen;

  /// Security review fixes 2026-10-26.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get openLinkNotNow;

  /// An acceptance of your invite came by link: nothing connects until the person taps Connect (security review 2026-10-26).
  ///
  /// In en, this message translates to:
  /// **'Connect with {name}?'**
  String replyLinkTitle(String name);

  /// Security review fixes 2026-10-26.
  ///
  /// In en, this message translates to:
  /// **'Connect only if {name} sent you this acceptance.'**
  String replyLinkLine(String name);

  /// Security review fixes 2026-10-26.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get replyLinkConnect;

  /// A link arrived while My safe's editor is open: it waits so unsaved edits are not lost (security review 2026-10-26).
  ///
  /// In en, this message translates to:
  /// **'A link is waiting. It opens when you leave this safe item.'**
  String get linkWaitsForSafe;

  /// Toast: a .fuzz file arrived while My safe's editor is open; it opens when the editor closes (the file version of linkWaitsForSafe).
  ///
  /// In en, this message translates to:
  /// **'A file is waiting. It opens when you leave this safe item.'**
  String get fileWaitsForSafe;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String openedFromName(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Just now · kept in {name}\'s history'**
  String openedKeptInHistory(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opened with a password'**
  String get openedWithPassword;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Just now · not kept'**
  String get openedNotKept;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'In {name}\'s history now.'**
  String openedInHistoryNow(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save gives you a normal copy. Then it\'s yours.'**
  String get openedSaveTip;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'What\'s the password?'**
  String get openPasswordTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get openPasswordLabel;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t open it. Check it and try again.'**
  String get openPasswordWrong;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Already opened'**
  String get openErrorAlreadyTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Each locked thing opens once. It\'s in {name}\'s history.'**
  String openErrorAlreadyLine(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Not from your people'**
  String get openErrorNotYoursTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Ask them for an invite first.'**
  String get openErrorNotYoursLine;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Can\'t open this'**
  String get openErrorDamagedTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'It may be cut off, too old, or for someone else. Ask them to lock it again.'**
  String get openErrorDamagedLine;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Too old to open'**
  String get openErrorOldTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to lock it again.'**
  String openErrorOldLine(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Needs a newer Fuzzzy Ink'**
  String get openErrorNewerTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Update the app, then try again.'**
  String get openErrorNewerLine;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'That\'s your own invite'**
  String get openErrorOwnTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send it to the other person.'**
  String get openErrorOwnLine;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Already connected'**
  String get openErrorConnectedTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You and {name} are connected already.'**
  String openErrorConnectedLine(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'This isn\'t from Fuzzzy Ink'**
  String get openErrorNotFuzzzyTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Open locked text, an invite or an acceptance.'**
  String get openErrorNotFuzzzyLine;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Still arriving'**
  String get openErrorArrivingTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Wait until the file has fully arrived, then try again.'**
  String get openErrorArrivingLine;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'This file didn\'t open'**
  String get openErrorResendTitle;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'It can\'t open on this phone now. Ask them to send it again.'**
  String get openErrorResendLine;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Go to {name}'**
  String openErrorGoToName(String name);

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get openErrorOk;

  /// Fuzzzy Ink redesign, Lock and Open flows (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open it. Try again.'**
  String get openFailed;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get shareTitleInvite;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Share acceptance'**
  String get shareTitleReply;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Share locked message'**
  String get shareTitleMessage;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Share locked file'**
  String get shareTitleFile;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Any way. Even publicly.'**
  String get shareLineInvite;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Any way you like.'**
  String get shareLineReply;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Only {name} can open it.'**
  String shareLineForName(String name);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'They need the password.'**
  String get shareLinePassword;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send a link'**
  String get shareSendLink;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opens in the app'**
  String get shareSendLinkHint;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Show a QR code'**
  String get shareShowQr;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'They scan it'**
  String get shareShowQrHint;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send as a file'**
  String get shareSendFile;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'A small file'**
  String get shareSendFileHint;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Copy as text'**
  String get shareCopyText;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Stays locked anywhere'**
  String get shareCopyTextHint;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Copied. It stays locked.'**
  String get shareCopiedStaysLocked;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your invite'**
  String get qrLabelInvite;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your acceptance'**
  String get qrLabelReply;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked message'**
  String get qrLabelMessage;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Let {name} scan this.'**
  String qrLetNameScan(String name);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Let them scan this.'**
  String get qrLetThemScan;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Safe to show anyone. Only their acceptance connects you.'**
  String get qrSafeToShowAnyone;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Only show it to the right person.'**
  String get qrOnlyRightPerson;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You locked a message'**
  String get historyYouLockedMessage;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You opened a message'**
  String get historyYouOpenedMessage;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You locked {file}'**
  String historyYouLockedFile(String file);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You opened {file}'**
  String historyYouOpenedFile(String file);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'tap to read'**
  String get historyTapToRead;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'tap to see'**
  String get historyTapToSee;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get fileCardLocked;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Kept locked in My safe'**
  String get fileCardKeptInSafe;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked version · safe to send'**
  String get lockedPreviewLabel;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get confirmCopied;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get confirmHandedOver;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Safety numbers'**
  String get safetyGridLabel;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Wait {time}'**
  String lockoutWaitLeft(String time);

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Look and language'**
  String get settingsLookAndLanguage;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get settingsLook;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Like my phone'**
  String get lookLikeMyPhone;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lookLight;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get lookDark;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'ქართული'**
  String get languageGeorgian;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Cast'**
  String get fuzzzyCast;

  /// The Fuzzzy Cast switch line (Settings and the first-run You're ready card); owner wording, 2026-10-27.
  ///
  /// In en, this message translates to:
  /// **'Mini characters guard your safe and locks. Just for fun.'**
  String get fuzzzyCastLine;

  /// Toast after turning Fuzzzy Cast on (owner, 2026-10-27: mini characters that guard, just for fun).
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Cast is on. Your guards are on watch.'**
  String get fuzzzyCastOn;

  /// Fuzzzy Ink redesign (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Soft sounds'**
  String get softSounds;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'My safe is locked'**
  String get safeLockedTitle;

  /// Fuzzzy Ink redesign, My safe header lock button (prototype aria-label, DESIGN.md section 4.11).
  ///
  /// In en, this message translates to:
  /// **'Lock My safe'**
  String get safeLockButton;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Opens with your master password.'**
  String get safeOpensWithMaster;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Opens with your safe password.'**
  String get safeOpensWithOwn;

  /// My safe's unlock screen button. Chosen by the device's quick unlock (BiometricKind): faceId, touchId, fingerprint, face, other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, faceId{Open with Face ID} touchId{Open with Touch ID} fingerprint{Open with fingerprint} face{Open with face unlock} other{Open with fingerprint or face}}'**
  String safeOpenWithFingerprint(String kind);

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Use master password'**
  String get safeUseMasterPassword;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Use safe password'**
  String get safeUseSafePassword;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Safe password'**
  String get safePasswordField;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Open My safe'**
  String get safeOpenButton;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Use recovery key'**
  String get safeUseRecoveryKey;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Not right. Try again.'**
  String get safeWrongPassword;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Too many tries.'**
  String get safeTooManyTries;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open My safe. Try again.'**
  String get safeCouldNotOpen;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Type your recovery key'**
  String get safeRecoveryTitle;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Spaces and capitals don\'t matter.'**
  String get safeRecoveryLine;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'No key? Then nothing can open it.'**
  String get safeRecoveryNoKey;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'New safe password'**
  String get safeRecoveryNewPassword;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get safeSearch;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'All groups'**
  String get safeAllGroups;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get safeNewGroup;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get safeEmptyTitle;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Tap Add.'**
  String get safeEmptyLine;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get safeNothingFound;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Try another word.'**
  String get safeTryAnotherWord;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load My safe. Lock it and open it again.'**
  String get safeLoadError;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Locks itself after {minutes} minutes away'**
  String safeAutoLockTip(int minutes);

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get safeAdd;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Add to My safe'**
  String get safeAddTitle;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get safeUsername;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get safeWebsite;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get safeNotes;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get safeShowPassword;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get safeHidePassword;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Copied · clears in {seconds} s'**
  String safeCopiedClearsIn(int seconds);

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Copied passwords clear after {seconds} seconds.'**
  String safeCopyRule(int seconds);

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Cleared.'**
  String get safeCleared;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Copying is off in Settings.'**
  String get safeCopyOff;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get safeGroup;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'No group'**
  String get safeNoGroup;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get safeMove;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get safeEdit;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'More for {title}'**
  String safeMoreFor(String title);

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Save gives you a normal copy. Then it\'s yours.'**
  String get safeSaveTip;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Move to a group'**
  String get safeMoveToGroup;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String safeDeleteTitle(String title);

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'It leaves My safe for good. No undo.'**
  String get safeDeleteLine;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Deleted from My safe.'**
  String get safeDeleted;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Moved to {group}.'**
  String safeMovedTo(String group);

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Removed from its group.'**
  String get safeMovedOut;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Saved in My safe.'**
  String get safeSaved;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this. Try again.'**
  String get safeItemLoadFailed;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get safeSaveFailed;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get safeGroupName;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'e.g. Family'**
  String get safeGroupHint;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Add group'**
  String get safeAddGroup;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get safeNewPasswordTitle;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get safeNewNoteTitle;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'New file'**
  String get safeNewFileTitle;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get safeTitle;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'e.g. Bank app'**
  String get safeTitleHintPassword;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'e.g. Passport number'**
  String get safeTitleHintNote;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'e.g. Home insurance'**
  String get safeTitleHintFile;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get safeOptional;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Anything to keep safe'**
  String get safeNoteHint;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get safeChooseFile;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Your original stays where it is.'**
  String get safeOriginalStays;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get safeChangeFile;

  /// Fuzzzy Ink redesign, My safe (DESIGN.md sections 4.11 and 7).
  ///
  /// In en, this message translates to:
  /// **'Choose a file first.'**
  String get safeChooseFileFirst;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock it. Only they can open it.'**
  String get accessWelcomeLine;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'No accounts · nothing goes online'**
  String get accessWelcomeTag;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get accessStart;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get accessHowItWorks;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get accessHowAddPerson;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock for them'**
  String get accessHowLockForThem;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'They open it, once'**
  String get accessHowTheyOpenOnce;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Why once?'**
  String get accessWhyOnce;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'One master password guards it all. You make it next.'**
  String get accessHowTip;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get accessContinue;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accessStepPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Make a master password'**
  String get accessMakeMasterPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Type it again'**
  String get accessTypeItAgain;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'No reset.'**
  String get accessNoResetBold;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lose it and your recovery key, and everything is gone.'**
  String get accessNoResetLine;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'I understand: no password and no key means no access.'**
  String get accessUnderstandNoAccess;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'They don\'t match yet.'**
  String get accessPasswordsDontMatch;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get accessStrengthWeak;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get accessStrengthFair;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get accessStrengthGood;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get accessStrengthStrong;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Tip: a few random words.'**
  String get accessStrengthHintEmpty;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Make it longer.'**
  String get accessStrengthHintWeak;

  /// Password meter hint for the app's master password and the safe's own password, where strength is a suggestion and any non-empty password is taken (owner decision, 2026-12-23).
  ///
  /// In en, this message translates to:
  /// **'Easy to guess. A few random words are stronger. You can still use it.'**
  String get accessStrengthHintWeakAdvice;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Add a few more words.'**
  String get accessStrengthHintFair;

  /// Password meter hint for the app's master password and the safe's own password, where strength is a suggestion and any non-empty password is taken (owner decision, 2026-12-23).
  ///
  /// In en, this message translates to:
  /// **'Could be stronger. Add a few more words. You can still use it.'**
  String get accessStrengthHintFairAdvice;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Hard to guess.'**
  String get accessStrengthHintGood;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Very hard to guess.'**
  String get accessStrengthHintStrong;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Password strength: {level}'**
  String accessStrengthLabel(String level);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get accessShowPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get accessHidePassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your recovery key'**
  String get accessYourRecoveryKey;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your spare, if you forget the password.'**
  String get accessRecoverySpare;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get accessPrint;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save as file'**
  String get accessSaveAsFile;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get accessSaved;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Keep it off this phone. Anyone with it can open everything.'**
  String get accessKeepOffPhone;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'I\'ve kept it safe'**
  String get accessKeptItSafe;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get accessSkipForNow;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Skip the recovery key?'**
  String get accessSkipKeyTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Forget your password without it, and everything is lost. You can make one later in Settings.'**
  String get accessSkipKeyMessage;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Keep it now'**
  String get accessSkipKeyKeep;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Skip anyway'**
  String get accessSkipKeyAnyway;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Print preview'**
  String get accessPrintPreview;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Ink · recovery key'**
  String get accessPrintSheetTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opens Fuzzzy Ink and My safe if you forget your password.'**
  String get accessPrintLine1;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Anyone with this key and your phone can open everything. Keep it away from your phone.'**
  String get accessPrintLine2;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lose your password and this key, and nothing can be recovered.'**
  String get accessPrintLine3;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Made {date}. A new key from Settings stops this one.'**
  String accessPrintMade(String date);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s share menu opens. Choose Print there, not Save to Photos or a cloud app.'**
  String get accessPrintHint;

  /// Recovery key print preview, iPhone: the printer list opens and the sheet prints directly (no print options sheet, no share button).
  ///
  /// In en, this message translates to:
  /// **'Choose a printer. The key goes straight to it, with no copy saved.'**
  String get accessPrintHintIos;

  /// Recovery key print preview, Mac: the system print panel opens; its PDF menu could save the key.
  ///
  /// In en, this message translates to:
  /// **'The print window opens. Choose your printer, not Save as PDF.'**
  String get accessPrintHintMac;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'The print sheet could not be made. Try Save as file.'**
  String get accessPrintFailed;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Quick unlock'**
  String get accessStepQuickUnlock;

  /// First run, quick-unlock step title. Chosen by the device's quick unlock (BiometricKind): faceId, touchId, fingerprint, face, other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, faceId{Unlock with Face ID?} touchId{Unlock with Touch ID?} fingerprint{Unlock with your fingerprint?} face{Unlock with your face?} other{Unlock with your fingerprint or face?}}'**
  String accessBioTitle(String kind);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your password always works too.'**
  String get accessBioLine;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locks itself after 5 minutes away'**
  String get accessBioTip;

  /// Button on the quick-unlock step and the lock screen. Chosen by the device's quick unlock (BiometricKind): faceId, touchId, fingerprint, face, other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, faceId{Use Face ID} touchId{Use Touch ID} fingerprint{Use fingerprint} face{Use face unlock} other{Use fingerprint or face}}'**
  String accessUseBio(String kind);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get accessNotNow;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You\'re ready'**
  String get accessReadyTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Add your first person'**
  String get accessAddFirstPerson;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Look around first'**
  String get accessLookAround;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Ink is locked'**
  String get accessLockedTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Not right. Try again.'**
  String get accessWrongPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Too many tries.'**
  String get accessTooManyTries;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get accessForgotPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'A link is waiting. Unlock to open it.'**
  String get accessLinkWaiting;

  /// Lock screen: a .fuzz file another app handed over waits for the unlock (the file version of accessLinkWaiting).
  ///
  /// In en, this message translates to:
  /// **'A file is waiting. Unlock to open it.'**
  String get accessFileWaiting;

  /// Lock screen note: the device's enrolled biometrics changed. Chosen by the device's quick unlock (BiometricKind): faceId, touchId, fingerprint, face, other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, faceId{Face ID changed, so quick unlock is off. Turn it on again in Settings.} touchId{Touch ID changed, so quick unlock is off. Turn it on again in Settings.} fingerprint{Your fingerprints changed, so quick unlock is off. Turn it on again in Settings.} face{Your face unlock changed, so quick unlock is off. Turn it on again in Settings.} other{Your fingerprint or face changed, so quick unlock is off. Turn it on again in Settings.}}'**
  String accessBioChanged(String kind);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'An update turned quick unlock off to make it safer. Turn it on again in Settings.'**
  String get accessBioReset;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Recovery key'**
  String get accessRecoveryKeyHeader;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Type your recovery key'**
  String get accessTypeRecoveryKey;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Spaces and capitals don\'t matter.'**
  String get accessSpacesDontMatter;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'No key? Then nothing can open it.'**
  String get accessNoKeyNothing;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'A recovery key has 8 groups of 4.'**
  String get accessKeyTooShort;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'That key doesn\'t match. Check each group.'**
  String get accessKeyDoesntMatch;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'New master password'**
  String get accessNewMasterPassword;

  /// No description provided for @accessKeyAccepted.
  ///
  /// In en, this message translates to:
  /// **'Key accepted.'**
  String get accessKeyAccepted;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get accessSaveNewPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'New master password saved.'**
  String get accessNewPasswordSaved;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Keeping it safe'**
  String get accessSettingsKeepingSafe;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get accessChangeIt;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Make a new one'**
  String get accessMakeNewOne;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get accessNoKeyYet;

  /// Settings row title for quick unlock. Chosen by the device's quick unlock (BiometricKind): faceId, touchId, fingerprint, face, other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, faceId{Face ID} touchId{Touch ID} fingerprint{Fingerprint} face{Face unlock} other{Fingerprint or face}}'**
  String accessFingerprintOrFace(String kind);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Not on this device'**
  String get accessNotOnThisDevice;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get accessLockTheApp;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'After {time}'**
  String accessLockAfter(String time);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get accessLockNow;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Lock the app after'**
  String get accessLockAfterTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Right away'**
  String get accessRightAway;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get accessOneMinute;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get accessFiveMinutes;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get accessFifteenMinutes;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get accessOneHour;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'recommended'**
  String get accessRecommended;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opens with'**
  String get accessOpensWith;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Its own password'**
  String get accessItsOwnPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Copy passwords'**
  String get accessCopyPasswords;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Clears after 30 seconds'**
  String get accessClearsAfter30;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get accessOff;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Coming in an update'**
  String get accessSoftSoundsSoon;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get accessHelp;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'How Fuzzzy Ink works'**
  String get accessHowFuzzzyInkWorks;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Privacy, terms and support'**
  String get accessPrivacyTermsSupport;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opens your browser'**
  String get accessOpensYourBrowser;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opens your browser. The app itself never goes online.'**
  String get accessBrowserTip;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get accessDeveloper;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Ink · version {version} (build {build})'**
  String accessVersionFooter(String version, String build);

  /// Settings sheet title: turn quick unlock on. Chosen by the device's quick unlock (BiometricKind): faceId, touchId, fingerprint, face, other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, faceId{Turn on Face ID} touchId{Turn on Touch ID} fingerprint{Turn on fingerprint} face{Turn on face unlock} other{Turn on fingerprint or face}}'**
  String accessTurnOnBioTitle(String kind);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Type your master password once.'**
  String get accessTurnOnBioLine;

  /// Settings row and sheet title: quick unlock for My safe. Chosen by the device's quick unlock (BiometricKind): faceId, touchId, fingerprint, face, other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, faceId{Face ID for My safe} touchId{Touch ID for My safe} fingerprint{Fingerprint for My safe} face{Face unlock for My safe} other{Fingerprint or face for My safe}}'**
  String accessTurnOnSafeBioTitle(String kind);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Type My safe\'s own password once.'**
  String get accessTurnOnSafeBioLine;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get accessTurnOn;

  /// Toast after quick unlock was turned on. Chosen by the device's quick unlock (BiometricKind): faceId, touchId, fingerprint, face, other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, faceId{Face ID is on.} touchId{Touch ID is on.} fingerprint{Fingerprint is on.} face{Face unlock is on.} other{Fingerprint or face is on.}}'**
  String accessBioOn(String kind);

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'My safe\'s password'**
  String get accessMySafePassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Change master password'**
  String get accessChangeMasterPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get accessCurrentPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get accessNewPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your recovery key keeps working.'**
  String get accessRecoveryKeepsWorking;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get accessChangePassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Master password changed.'**
  String get accessMasterPasswordChanged;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Make a new key'**
  String get accessMakeNewKey;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'The old key stops working.'**
  String get accessOldKeyStops;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'My safe has its own password. Type it too, so the new key opens My safe.'**
  String get accessSafePasswordToo;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your new key'**
  String get accessYourNewKey;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'No password and no key means no access.'**
  String get accessNoPasswordNoKey;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your new recovery key is set.'**
  String get accessNewKeyKept;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'My safe opens with'**
  String get accessSafeOpensWith;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Simplest. Recommended.'**
  String get accessSimplestRecommended;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'One more to remember'**
  String get accessOneMoreToRemember;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Safe password'**
  String get accessSafePassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save safe password'**
  String get accessSaveSafePassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'My safe now has its own password.'**
  String get accessSafeHasOwnPassword;

  /// Safe gets its own password: a new safe key and a new recovery key are made in the same step (security review 2026-10-26).
  ///
  /// In en, this message translates to:
  /// **'Next you get a new recovery key. It opens My safe, and the old key stops working.'**
  String get accessSafeGetsNewKey;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Use master password'**
  String get accessUseMasterPassword;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'My safe opens with your master password again.'**
  String get accessSafeUsesMaster;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'My safe isn\'t made yet. Open it once from its tab.'**
  String get accessSafeNotMadeYet;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your master password, to confirm'**
  String get accessMasterPasswordToConfirm;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Each thing opens once'**
  String get accessHowOnceTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opening uses its key up. A copy stays in your history.'**
  String get accessHowOnceBody;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'History stays on this phone'**
  String get accessHowHistoryTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked with your master password. A new phone can\'t read it. Save a person\'s history as a file to keep a copy.'**
  String get accessHowHistoryBody;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Open things in order'**
  String get accessHowOrderTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'A very old message may be too old to open. Then ask them to lock it again.'**
  String get accessHowOrderBody;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Checking a person'**
  String get accessHowCheckTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Same pictures on both phones: nobody got in between. \"Checked\" is your own note.'**
  String get accessHowCheckBody;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get accessHowLinksTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'What comes after the # never reaches our website.'**
  String get accessHowLinksBody;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Files you save'**
  String get accessHowFilesTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'The app keeps only locked files. A saved copy is yours to protect.'**
  String get accessHowFilesBody;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Under the hood'**
  String get accessHowHoodTitle;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Messages use the Olm double ratchet (vodozemac, independently audited): a new key for every message. Files are sealed with XChaCha20-Poly1305 in pieces. Passwords go through Argon2id. Keys live in the app\'s native core and are never sent anywhere.'**
  String get accessHowHoodBody;

  /// Fuzzzy Ink redesign, access screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'More about encryption'**
  String get accessMoreAboutEncryption;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String personMoreFor(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Not checked yet.'**
  String get personNotCheckedLead;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Check pictures.'**
  String get personNotCheckedAction;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get historyFilterLocked;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get historyFilterOpened;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyToday;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historyYesterday;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get historyEmpty;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Nothing locked yet.'**
  String get historyEmptyLocked;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Nothing opened yet.'**
  String get historyEmptyOpened;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'History stays locked on this phone.'**
  String get historyStaysLocked;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the history.'**
  String get historyLoadError;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}\'s acceptance'**
  String waitingCardTitle(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Share invite again'**
  String get waitingShareInviteAgain;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'I got the acceptance'**
  String get waitingGotReply;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Check pictures'**
  String get personMenuCheckNumbers;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get personMenuNotCheckedYet;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send my acceptance again'**
  String get personMenuSendReplyAgain;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save history as a file'**
  String get personMenuSaveHistory;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Locked with a password'**
  String get personMenuSaveHistoryHint;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String personMenuRemove(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removePersonTitle(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Their history and files leave this phone. No undo.'**
  String get removePersonBody;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removePersonConfirm;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'{name} was removed.'**
  String removePersonDone(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove {name}. Try again.'**
  String removePersonFailed(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save {name}\'s history'**
  String exportHistoryTitle(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'One file, locked with this password.'**
  String get exportHistoryLine;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Password for the file'**
  String get exportHistoryPassword;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save file'**
  String get exportHistorySave;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'History saved as a file.'**
  String get exportHistorySaved;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String itemForName(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You locked this · {day} · {time}'**
  String itemYouLockedWhen(String day, String time);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Opened {day} · {time}'**
  String itemOpenedWhen(String day, String time);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Share again'**
  String get itemShareAgain;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Copy locked'**
  String get itemCopyLocked;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Only the locked copy is kept.'**
  String get itemOnlyLockedKept;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get itemSave;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'This message can\'t be read on this phone.'**
  String get itemUnreadable;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get itemDone;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get inviteStepName;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get inviteStepSend;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Who\'s it for?'**
  String get inviteWhoFor;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Their name'**
  String get inviteTheirName;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'e.g. Tamar'**
  String get inviteNameHint;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Only you see it.'**
  String get inviteOnlyYouSee;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Make the invite'**
  String get inviteMake;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You already have someone with this name.'**
  String get inviteNameTaken;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the invite. Try again.'**
  String get inviteMakeFailed;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send it to {name}'**
  String inviteSendTo(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Done for now'**
  String get inviteDoneForNow;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'I got {name}\'s acceptance'**
  String inviteGotNameReply(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Sent to your share menu.'**
  String get inviteSharedLine;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get inviteConnecting;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the invite. Close and open it again.'**
  String get inviteLoadFailed;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Open the acceptance'**
  String get replyOpenTitle;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Copied text or link'**
  String get pasteItHint;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get chooseFile;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'The file they sent'**
  String get chooseFileHint;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Nothing to paste. Copy the acceptance first.'**
  String get replyNothingToPaste;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Nothing to paste. Copy the invite first.'**
  String get inviteNothingToPaste;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'That isn\'t an acceptance. Check what you pasted.'**
  String get notAReply;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file.'**
  String get couldNotReadFile;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'That acceptance didn\'t connect you. Ask for it again.'**
  String get replyNotConnected;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get gotStepOpen;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Acceptance'**
  String get gotStepReply;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Open the invite'**
  String get gotOpenTitle;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'The invite is good.'**
  String get gotInviteGood;

  /// No description provided for @gotInviteOlderApp.
  ///
  /// In en, this message translates to:
  /// **'This invite is from an older Fuzzzy Ink. You can check this person only with the full number.'**
  String get gotInviteOlderApp;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Who sent it?'**
  String get gotWhoSent;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get gotAccept;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'That\'s your own invite'**
  String get gotOwnInviteTitle;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send it to the other person.'**
  String get gotOwnInviteLine;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You\'re already connected'**
  String get gotAlreadyTitle;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'This invite is already open on this phone.'**
  String get gotAlreadyLine;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Can\'t open this'**
  String get gotDamagedTitle;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'It may be cut off or for someone else. Ask them to send it again.'**
  String get gotDamagedLine;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t accept the invite. Try again.'**
  String get gotAcceptFailed;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Send your acceptance to {name}'**
  String replySendTo(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'The same way the invite came.'**
  String get replySameWay;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Then check pictures together.'**
  String get replyCheckTip;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Invite opened'**
  String get stepInviteOpened;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You accept'**
  String get stepYouReply;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Connected with {name}'**
  String connectedWith(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Is it really {name}?'**
  String isItReally(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Check pictures together.'**
  String get checkTogether;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get checkNow;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get checkLater;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Someone else may have accepted'**
  String get twiceTitle;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Your invite to {name} was accepted twice.'**
  String twiceLine(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Don\'t lock anything for {name} yet.'**
  String twiceNoteLead(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Check pictures first.'**
  String get twiceNoteRest;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Remove {name}, invite again'**
  String twiceRemove(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Compare on a call, or side by side.'**
  String get safetyCompare;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Same numbers'**
  String get safetySame;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Different numbers'**
  String get safetyDifferent;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Mark as not checked'**
  String get safetyMarkNotChecked;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'You checked {name} before.'**
  String safetyCheckedBefore(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'{name} is now Not checked.'**
  String safetyNowNotChecked(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the numbers. Close and open them again.'**
  String get safetyLoadFailed;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that. Try again.'**
  String get safetySaveFailed;

  /// No description provided for @infoCheckPicturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Why check pictures?'**
  String get infoCheckPicturesTitle;

  /// No description provided for @infoCheckPicturesLine2.
  ///
  /// In en, this message translates to:
  /// **'Same pictures on both phones: nobody got in between.'**
  String get infoCheckPicturesLine2;

  /// No description provided for @picturesCompare.
  ///
  /// In en, this message translates to:
  /// **'On a call, say the four pictures to each other.'**
  String get picturesCompare;

  /// No description provided for @picturesSame.
  ///
  /// In en, this message translates to:
  /// **'Same pictures'**
  String get picturesSame;

  /// No description provided for @picturesDifferent.
  ///
  /// In en, this message translates to:
  /// **'Different pictures'**
  String get picturesDifferent;

  /// No description provided for @picturesWaiting.
  ///
  /// In en, this message translates to:
  /// **'Pictures appear after {name}\'s first message.'**
  String picturesWaiting(String name);

  /// No description provided for @picturesBothPhones.
  ///
  /// In en, this message translates to:
  /// **'Same only if both phones show four pictures.'**
  String get picturesBothPhones;

  /// No description provided for @picturesWaitingSent.
  ///
  /// In en, this message translates to:
  /// **'{name} already sent a message?'**
  String picturesWaitingSent(String name);

  /// No description provided for @picturesHeldBackLead.
  ///
  /// In en, this message translates to:
  /// **'Then the pictures should be here.'**
  String get picturesHeldBackLead;

  /// No description provided for @picturesHeldBackRest.
  ///
  /// In en, this message translates to:
  /// **'Someone may be in between. Compare the full number.'**
  String get picturesHeldBackRest;

  /// No description provided for @picturesFullNumberLink.
  ///
  /// In en, this message translates to:
  /// **'Very private? Compare the full number.'**
  String get picturesFullNumberLink;

  /// No description provided for @picturesFullNumber.
  ///
  /// In en, this message translates to:
  /// **'Compare the full number'**
  String get picturesFullNumber;

  /// No description provided for @picturesGridLabel.
  ///
  /// In en, this message translates to:
  /// **'Safety pictures'**
  String get picturesGridLabel;

  /// No description provided for @pictureLabel.
  ///
  /// In en, this message translates to:
  /// **'Picture {number}: {name}'**
  String pictureLabel(int number, String name);

  /// No description provided for @picturesNone.
  ///
  /// In en, this message translates to:
  /// **'No pictures for this connection. Compare the numbers instead.'**
  String get picturesNone;

  /// No description provided for @picturesMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone may be in between'**
  String get picturesMismatchTitle;

  /// No description provided for @picturesMismatchLine.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s messages don\'t match the invite you accepted.'**
  String picturesMismatchLine(String name);

  /// No description provided for @picturesCompareAgain.
  ///
  /// In en, this message translates to:
  /// **'Compare again'**
  String get picturesCompareAgain;

  /// No description provided for @picturesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the pictures. Close and open them again.'**
  String get picturesLoadFailed;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Don\'t send {name} anything.'**
  String mismatchLead(String name);

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'Someone may be in between. Remove and add them again, best in person.'**
  String get mismatchRest;

  /// Fuzzzy Ink redesign, People screens (DESIGN.md copy table).
  ///
  /// In en, this message translates to:
  /// **'It\'s really {name}'**
  String checkedTitle(String name);

  /// A .fuzz file another app opened in Fuzzzy Ink could not be read (gone, or no permission).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file. Open it again from where it is.'**
  String get incomingFileUnreadable;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Quantum-protected from the first message.'**
  String get protectionFromStart;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Quantum-protected.'**
  String get protectionOnLead;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Earlier messages stay as they were.'**
  String get protectionOnRest;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Your messages are quantum-protected.'**
  String get protectionSendingLead;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s will be once they open one of yours.'**
  String protectionSendingRest(String name);

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Quantum protection is turning on.'**
  String get protectionUpgradingLead;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'It\'s on once you send a message and {name} replies.'**
  String protectionUpgradingRest(String name);

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Not quantum-protected yet.'**
  String get protectionNotYetLead;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Everything still works. It turns on by itself once {name} has the newest Fuzzzy Ink and you each send a message.'**
  String protectionNotYetRest(String name);

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Quantum protection is on.'**
  String get quantumCheckOfferLead;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Compare the new number to confirm it.'**
  String get quantumCheckOfferAction;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get quantumCheckOfferDismiss;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Version 1. If the other phone shows version 3, each send a message, then compare again. If it shows no version, update both apps first.'**
  String get safetyNumberV1;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Version 3. The other phone must show version 3 too. If it shows version 1, don\'t mark it checked: someone may be in between. Remove them and add them again.'**
  String get safetyNumberV3FromStart;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Version 3. If the other phone still shows version 1, each send a message, then compare again. Mark it checked only when both show version 3 and the same numbers.'**
  String get safetyNumberV3Upgraded;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'You checked {name} before quantum protection was on. Compare these numbers once more to confirm it.'**
  String safetyQuantumRecheck(String name);

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Version {version}. Both phones must show the same version.'**
  String picturesVersion(int version);

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'You checked {name} before quantum protection was on. Compare the full number to confirm it.'**
  String picturesQuantumRecheck(String name);

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Not quantum-protected'**
  String get openErrorUnprotectedTitle;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Messages with {name} are quantum-protected now, so this one wasn\'t opened. Ask {name} to lock it again.'**
  String openErrorUnprotectedLine(String name);

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t quantum-protected, so it wasn\'t opened. Ask them to lock it again.'**
  String get fileUnprotected;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'This invite is from an older Fuzzzy Ink. You start without quantum protection; it turns on by itself once they update.'**
  String get gotInviteNotProtected;

  /// Post-quantum layer (PQ_LAYER.md): chat protection status, safety check versions, refusals.
  ///
  /// In en, this message translates to:
  /// **'Not quantum-protected'**
  String get itemNotQuantumProtected;

  /// Lock screen, security analysis round 1 (2026-12-21): the key blobs are gone from the secure storage while chats or the safe are still on the device. Nothing was erased; erasing is only by the person's choice.
  ///
  /// In en, this message translates to:
  /// **'Fuzzzy Ink\'s keys are missing from this device\'s secure key storage, but your chats or your safe are still here. Nothing was erased. Try again, or restart the device. If the keys stay missing, nothing here can be opened, and you can choose to erase everything and start over.'**
  String get accessKeysMissing;

  /// Password meter hint while a new password is shorter than the app's minimum (security analysis round 1, 2026-12-21). {count} is the minimum length (12).
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters. A few random words work well.'**
  String accessStrengthHintShort(int count);

  /// Password meter hint while a new password is shorter than the suggested length. A suggestion: the password can still be used (owner decision, 2026-12-23). {count} is the suggested length (12).
  ///
  /// In en, this message translates to:
  /// **'Stronger with {count} or more characters. A few random words work well. You can still use it.'**
  String accessStrengthHintShortAdvice(int count);

  /// Safety number screen, security analysis round 1 (2026-12-21): a checked chat turned quantum protection on here, but the partner's phone has not switched yet and still shows version 1. {name} is the person.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s phone shows the new number only after it opens one of your new messages. Compare then; until then, comparing would show different numbers.'**
  String safetyQuantumWaiting(String name);

  /// Safety number screen, security analysis round 1 (2026-12-21): the chat's quantum protection status could not be read, so the screen does not offer Same or say the person was checked.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read how this chat is protected, so it can\'t be marked checked now. Go back and open this screen again.'**
  String get safetyProtectionUnknown;

  /// Toast when a reply to this phone's quantum-protected invite is the older, unprotected kind (security analysis round 1, 2026-12-21; PQ_LAYER.md 9.4). No honest app sends one.
  ///
  /// In en, this message translates to:
  /// **'This reply isn\'t the protected kind your invite asked for. Someone may be in between. Don\'t use it; make a new invite, best in person.'**
  String get replyDowngraded;

  /// Open problem screen title: a second, unprotected reply to a quantum-protected invite (security analysis round 1, 2026-12-21).
  ///
  /// In en, this message translates to:
  /// **'Not the protected reply your invite asked for'**
  String get openErrorDowngradedTitle;

  /// Open problem screen line under openErrorDowngradedTitle. {name} is the person the invite was for.
  ///
  /// In en, this message translates to:
  /// **'Someone may be in between. Don\'t use it. If you\'re unsure about {name}, compare your numbers, best in person.'**
  String openErrorDowngradedLine(String name);

  /// Kept results: nothing the core spent a key for is lost before it is saved (security analysis round 1).
  ///
  /// In en, this message translates to:
  /// **'It may be too old, already opened on this phone, or meant for someone else.'**
  String get openErrorUnplacedLine;

  /// Kept results: nothing the core spent a key for is lost before it is saved (security analysis round 1).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add it to the history right now. It\'s kept safe and will be added the next time you unlock.'**
  String get historyNotSavedYet;

  /// Kept results: nothing the core spent a key for is lost before it is saved (security analysis round 1).
  ///
  /// In en, this message translates to:
  /// **'Not opened yet'**
  String get openErrorKeptTitle;

  /// Kept results: nothing the core spent a key for is lost before it is saved (security analysis round 1).
  ///
  /// In en, this message translates to:
  /// **'It\'s kept safe. Open it from the person\'s history.'**
  String get fileKeptInHistory;

  /// Toast when 'Erase everything' could not finish (security analysis round 2, 2026-12-22): names the way out that always works.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t erase everything. To start over, clear Fuzzzy Ink\'s storage in the device settings, or delete the app and install it again.'**
  String get eraseFailed;

  /// Lock screen, under the text field: the text is over the limit of one locked message (1 MiB of UTF-8).
  ///
  /// In en, this message translates to:
  /// **'This text is too long to lock as a message. Shorten it, or save it as a file and lock the file.'**
  String get lockTextTooLong;

  /// Open problem screen line under openErrorDamagedTitle: the text is longer than a locked message can be. Either more than the message was copied, or an app without the length limit (1.1.7 and older) locked a genuinely long text; the words must not blame the copy alone.
  ///
  /// In en, this message translates to:
  /// **'This text is longer than a locked message can be. If you copied more than the message, copy only the message. If it really is one long message, ask the sender to save the text as a file and lock that file.'**
  String get openErrorTooLongLine;

  /// History row text written in place of a message the database can never store (too large), so the chat is not blocked (security analysis round 2, 2026-12-22).
  ///
  /// In en, this message translates to:
  /// **'This message was too large to keep in the history.'**
  String get historyTooLargeToKeep;

  /// Under "Drop files here" while files are dragged over a person's page. The computer does not say which files they are until they are dropped, so it promises neither.
  ///
  /// In en, this message translates to:
  /// **'To lock for {name}, or to open.'**
  String dropForName(String name);

  /// A drop that brought no file at all (for example a picture dragged out of another app).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read what you dropped. Save it on this computer first, then drop it here.'**
  String get dropUnreadable;

  /// Several files at once. Title of the page that lists several dropped or chosen files before anything happens to them.
  ///
  /// In en, this message translates to:
  /// **'Your files'**
  String get filesTitle;

  /// Several files at once. Heading over the ordinary files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file to lock} other{{count} files to lock}}'**
  String filesToLock(int count);

  /// Several files at once. Heading over the locked files that can be opened.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file to open} other{{count} files to open}}'**
  String filesToOpen(int count);

  /// Several files at once. Heading over folders, missing files and locked files this phone cannot open.
  ///
  /// In en, this message translates to:
  /// **'Can\'t use these'**
  String get filesNotUsable;

  /// Several files at once. Heading over the files that did not open. The files that did are under the existing "Opened".
  ///
  /// In en, this message translates to:
  /// **'Not opened'**
  String get filesNotOpened;

  /// Several files at once. Heading over the files that did not get locked.
  ///
  /// In en, this message translates to:
  /// **'Not locked'**
  String get filesNotLocked;

  /// Several files at once. Button that adds more files to the list.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get filesAdd;

  /// Several files at once. Read aloud for the cross on a file's row: it leaves the list, the file itself stays.
  ///
  /// In en, this message translates to:
  /// **'Remove {file}'**
  String filesRemove(String file);

  /// Several files at once. Files added a second time.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file was already in the list.} other{{count} files were already in the list.}}'**
  String filesAlreadyListed(int count);

  /// Several files at once. Why an invite or an acceptance in the list cannot be opened yet: opening it leaves this page.
  ///
  /// In en, this message translates to:
  /// **'Lock or open the other files first, or remove them.'**
  String get filesFinishOthersFirst;

  /// Several files at once. Ordinary files dropped on the page of a person who has not accepted the invite yet.
  ///
  /// In en, this message translates to:
  /// **'You can lock for {name} once you\'re connected.'**
  String filesLockWhenConnected(String name);

  /// Several files at once. A locked file or message that came from someone other than the person whose page this is.
  ///
  /// In en, this message translates to:
  /// **'From {name}, so it goes into {name}\'s history.'**
  String fileFromOther(String name);

  /// Several files at once. A .fuzz file that holds a locked message.
  ///
  /// In en, this message translates to:
  /// **'A message from {name}'**
  String fileMessageFrom(String name);

  /// Several files at once. A .fuzz file that holds an invite.
  ///
  /// In en, this message translates to:
  /// **'An invite'**
  String get fileInvite;

  /// Several files at once. A .fuzz file that holds the acceptance of an invite this phone sent.
  ///
  /// In en, this message translates to:
  /// **'An acceptance for your invite to {name}'**
  String fileReplyFor(String name);

  /// Several files at once. Safety warning, never softened: two different valid acceptances of one invite in the same list. Neither can be used until one is removed.
  ///
  /// In en, this message translates to:
  /// **'There are two different acceptances for your invite to {name}, so someone else may have accepted it. Ask {name} which one is theirs and remove the other.'**
  String fileRivalReplies(String name);

  /// Several files at once. A dropped folder.
  ///
  /// In en, this message translates to:
  /// **'This is a folder. Add the files that are in it.'**
  String get fileIsFolder;

  /// Several files at once. A file that disappeared after it was chosen.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t there any more. It may have been moved or deleted.'**
  String get fileMissing;

  /// Several files at once. An ordinary file whose name ends in .fuzz. It can be locked like any other.
  ///
  /// In en, this message translates to:
  /// **'Named .fuzz, but Fuzzzy Ink didn\'t lock it.'**
  String get fileOnlyNamedLocked;

  /// Several files at once. A locked file whose turn never came because the person pressed Cancel. Nothing was used up; it can still be opened.
  ///
  /// In en, this message translates to:
  /// **'Stopped before it was opened.'**
  String get fileStopped;

  /// Several files at once. One file of several that could not be locked; the others went on.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t lock this one. Try it again.'**
  String get fileNotLocked;

  /// Several files at once. Button on the row of an opened message: shows it.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get fileRead;

  /// Several files at once. Read aloud for the eye button on an opened file's row.
  ///
  /// In en, this message translates to:
  /// **'Open {file}'**
  String fileOpenNamed(String file);

  /// Several files at once. Read aloud for the save button on a file's row.
  ///
  /// In en, this message translates to:
  /// **'Save {file}'**
  String fileSaveNamed(String file);

  /// Several files at once. Over the progress bar while several files are locked or opened.
  ///
  /// In en, this message translates to:
  /// **'File {position} of {total}'**
  String workingFileOf(int position, int total);

  /// Several files at once. Heading on the Lock screen over chosen files that Fuzzzy Ink made: locked files, invites, acceptances, also damaged ones. The line under each says what it is. Below: Open, and Lock anyway.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{This file is for Open, not for Lock} other{These {count} files are for Open, not for Lock}}'**
  String lockForOpen(int count);

  /// Several files at once. Quiet button: locks files that are locked already once more.
  ///
  /// In en, this message translates to:
  /// **'Lock anyway'**
  String get lockAnyway;

  /// Several files at once. Title after several files were locked for a person.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file locked for {name}} other{{count} files locked for {name}}}'**
  String lockedFilesForName(int count, String name);

  /// Several files at once. Title after several files were locked with a password.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file locked with a password} other{{count} files locked with a password}}'**
  String lockedFilesWithPassword(int count);

  /// Several files at once. Title when not one of several files could be locked.
  ///
  /// In en, this message translates to:
  /// **'Nothing was locked'**
  String get lockedFilesNone;

  /// Several files at once. Shown after more than 40 files were locked for a person at once: a chat keeps the keys of at most 40 skipped ones.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to open them all together, or the oldest first. Whoever opens the newest first can\'t open the oldest any more.'**
  String lockedOpenTogether(String name);

  /// Several files at once. Title of the share sheet for several locked files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Share 1 locked file} other{Share {count} locked files}}'**
  String shareTitleFiles(int count);

  /// Several files at once. Share sheet row for several locked files.
  ///
  /// In en, this message translates to:
  /// **'Send as files'**
  String get shareSendFiles;

  /// Several files at once. Hint under "Send as files".
  ///
  /// In en, this message translates to:
  /// **'All of them together'**
  String get shareSendFilesHint;

  /// Several files at once. Line under "What's the password?" when several files are locked with one.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file needs its password} other{{count} files need a password}}'**
  String openPasswordFiles(int count);

  /// Several files at once. The password fitted some of the files, not all; it asks again for the rest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{That opened the others. 1 file needs another password.} other{That opened some. {count} files need another password.}}'**
  String openPasswordOthers(int count);

  /// Several files at once. A locked file left alone because an older one from the same person could not be opened for a reason that passes. It stays ready.
  ///
  /// In en, this message translates to:
  /// **'Not opened yet. An older one from {name} has to open first.'**
  String fileHeldBack(String name);

  /// Several files at once. Title of the question before opening files would make older ones, which are not here, impossible to open.
  ///
  /// In en, this message translates to:
  /// **'Something older is missing'**
  String get openOlderTitle;

  /// Several files at once. Warning, never softened: the person can still go on. Also shown when one newer message or file is opened.
  ///
  /// In en, this message translates to:
  /// **'Older things from {name} aren\'t here. If they sent you more, open that first: after these, it may not open any more.'**
  String openOlderMissing(String name);

  /// Several files at once. Goes on although older things will be lost.
  ///
  /// In en, this message translates to:
  /// **'Open anyway'**
  String get openAnyway;

  /// Several files at once. The iPhone's file picker keeps only one of several files with the same name.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Two files had the same name, so only one arrived. Pick the other one again.} other{Some files had the same name, so {count} of them did not arrive. Pick those again, one at a time.}}'**
  String filesSameName(int count);

  /// Several files at once. Said once after the unlock. No names: the list is gone, and nothing was used up.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The app locked before 1 file was done. Choose it again.} other{The app locked before {count} files were done. Choose them again.}}'**
  String filesUnfinishedAtLock(int count);

  /// Several files at once. As "Now send it.", for more than one locked file.
  ///
  /// In en, this message translates to:
  /// **'Now send them.'**
  String get lockedNowSendThem;

  /// Several files at once. As "Only {name} can open it, once.", for more than one file.
  ///
  /// In en, this message translates to:
  /// **'Only {name} can open them, each one once.'**
  String lockOnlyNameOnceEach(String name);

  /// Several files at once. As "Only {name} can open it.", for more than one locked file.
  ///
  /// In en, this message translates to:
  /// **'Only {name} can open them.'**
  String shareLineFilesForName(String name);

  /// File queue. Heading over the files that are being locked for one person, one after another. {name} is that person. Pause and Cancel under it belong to all of them.
  ///
  /// In en, this message translates to:
  /// **'Locking for {name}'**
  String queueLockingFor(String name);

  /// File queue. Heading over the files that are being opened, all sent by one person. {name} is that person. Pause and Cancel under it belong to all of them.
  ///
  /// In en, this message translates to:
  /// **'Opening from {name}'**
  String queueOpeningFrom(String name);

  /// File queue. Heading over files that are being locked with a password, for nobody in particular.
  ///
  /// In en, this message translates to:
  /// **'Locking with a password'**
  String get queueLockingWithPassword;

  /// File queue. Heading over files that are being opened with a password.
  ///
  /// In en, this message translates to:
  /// **'Opening with a password'**
  String get queueOpeningWithPassword;

  /// File queue. How many files are still to do, with the running one. Stands after "Locking", "Opening" or "Paused", also in a narrow bar: keep it very short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 left} other{{count} left}}'**
  String queueLeft(int count);

  /// File queue. Under the name of a file whose turn has not come yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get queueWaiting;

  /// File queue. A tip under the list while files are being locked or opened.
  ///
  /// In en, this message translates to:
  /// **'You can leave this page. The files go on.'**
  String get queueGoesOn;

  /// File queue. In the bar on a person's page once everything is done. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file locked} other{{count} files locked}}'**
  String queueLocked(int count);

  /// File queue. In the bar on a person's page once everything is done. Messages count as files here. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file opened} other{{count} files opened}}'**
  String queueOpened(int count);

  /// File queue. In the same bar, after "5 files opened": files that were not locked or not opened. A tap shows why. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 not done} other{{count} not done}}'**
  String queueNotDone(int count);

  /// File queue. Read out by screen readers for the cross on the bar. It clears how files ended from the bar. What a person sent or got stays in their history. Opened files that had a password are kept nowhere else, so the cross never clears those.
  ///
  /// In en, this message translates to:
  /// **'Clear these results'**
  String get queueDismiss;

  /// File queue. A file whose turn to be locked never came because the person pressed Cancel. It can still be locked.
  ///
  /// In en, this message translates to:
  /// **'Stopped before it was locked.'**
  String get queueStoppedBeforeLock;

  /// File queue. Title of the question when the person presses the cross on a file that waits to be opened, and going on without it would lose something for good. "It" is that one file or message.
  ///
  /// In en, this message translates to:
  /// **'Take it off the list?'**
  String get queueTakeOffTitle;

  /// File queue. The text of that question. {name} is the person who sent the files. Whatever was locked earlier has to be opened earlier; what is left out for too long can never be opened. "This one" is the file whose cross was pressed; "an older one that isn't here" is one that was taken off before or never came.
  ///
  /// In en, this message translates to:
  /// **'More from {name} is waiting to open. After that, this one, or an older one that isn\'t here, may not open any more.'**
  String queueTakeOffLine(String name);

  /// File queue. Button of that question, the safe answer: the file stays in its place and the others go on.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get queueKeepOnList;

  /// File queue. Button of that question, the risky answer: the file leaves the list and the others go on without it.
  ///
  /// In en, this message translates to:
  /// **'Take it off'**
  String get queueTakeOff;
}

class _FuzzzyInkLocalizationsDelegate
    extends LocalizationsDelegate<FuzzzyInkLocalizations> {
  const _FuzzzyInkLocalizationsDelegate();

  @override
  Future<FuzzzyInkLocalizations> load(Locale locale) {
    return SynchronousFuture<FuzzzyInkLocalizations>(
        lookupFuzzzyInkLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'af',
        'az',
        'bs',
        'de',
        'en',
        'es',
        'fil',
        'fr',
        'hr',
        'it',
        'ka',
        'pt',
        'sq',
        'sw',
        'zu'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_FuzzzyInkLocalizationsDelegate old) => false;
}

FuzzzyInkLocalizations lookupFuzzzyInkLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'af':
      return FuzzzyInkLocalizationsAf();
    case 'az':
      return FuzzzyInkLocalizationsAz();
    case 'bs':
      return FuzzzyInkLocalizationsBs();
    case 'de':
      return FuzzzyInkLocalizationsDe();
    case 'en':
      return FuzzzyInkLocalizationsEn();
    case 'es':
      return FuzzzyInkLocalizationsEs();
    case 'fil':
      return FuzzzyInkLocalizationsFil();
    case 'fr':
      return FuzzzyInkLocalizationsFr();
    case 'hr':
      return FuzzzyInkLocalizationsHr();
    case 'it':
      return FuzzzyInkLocalizationsIt();
    case 'ka':
      return FuzzzyInkLocalizationsKa();
    case 'pt':
      return FuzzzyInkLocalizationsPt();
    case 'sq':
      return FuzzzyInkLocalizationsSq();
    case 'sw':
      return FuzzzyInkLocalizationsSw();
    case 'zu':
      return FuzzzyInkLocalizationsZu();
  }

  throw FlutterError(
      'FuzzzyInkLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
