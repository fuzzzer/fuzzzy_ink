# Changelog

All notable changes to Fuzzzy Ink are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- **One master password over every key**, chosen at the first run (cannot be switched
  off), and a **printable recovery key** shown once, which opens the app if the password is forgotten. Builds before
  this one start fresh.
- **The whole app locks itself** after the idle time you choose (5 minutes by default) and shortly after you leave
  it; a Lock button locks at once. Wrong passwords start a growing wait after five tries, kept across restarts.
- **My safe** opens with the master password, or with a password of its own; the recovery key opens it either way.
- **Links** on `https://ink.fuzzzycore.com/{invite,accept,message}#…` (the part after `#` never reaches a server),
  a QR code, or a `.fuzz` file, from one Share button. The old `fuzzylink://` scheme is gone.
- **Lock and Open**, a page per person with their history, and the redesign with Fuzzzy Cast.
- **Open `.fuzz` files from other apps** (Android, iPhone, Mac): the file goes to Open, which asks before it opens
  a message or a person's file, or connects a reply.
- **Many files at once.** Choose or drop several files to lock or open them in one go, for a person or with a
  password: you see which file of how many, Pause and Cancel work, one that fails does not stop the rest, and all
  the locked files go out in one share.
- **Files go on while you do something else.** Locking and opening no longer hold the screen: go back, open another
  person, lock and open at the same time. A slim bar on the person's page and on Home says how many are left; a tap
  shows every file, what runs, what waits and how the rest ended, with Pause and Cancel for each person and a cross
  for a file that waits. Files you drop or add meanwhile join in, also when you go back at once; what needs a button
  stays on the bar until you decide. Taking an older file off asks first when that would lose it. A file stopped for one
  person is never offered for another. When the app locks, everything stops there, and after the unlock it says how
  many files were not done.
- **Opened in the order they were locked.** One person's files and messages open in that order, whatever their
  names, and one that has not fully arrived yet holds the later ones back. When the app can see that something older
  is missing and could not be opened any more afterwards, it says so and asks first. It cannot see every case: files
  left unopened while you both keep writing can still become too old to open, and then have to be locked again.
- **Drop files on a person's page** (Mac, Windows, Linux): the app looks at what each file is and offers Lock or
  Open. Nothing starts until you press the button. A locked file from someone else says who it is from and goes into
  their history. In Lock, a file that is locked already is offered to Open, and in Open an ordinary file to Lock.
- **"Needs a newer Fuzzzy Ink"**: something made by a newer version of the app says so instead of "damaged".
- **Computer keys:** ⌘ (Mac) or Ctrl + L opens Lock, + O opens Open, + comma opens Settings, + Shift + L locks the
  app.
- **Eight more languages** besides English and Georgian (agent translated): Afrikaans, Azerbaijani, Bosnian,
  Filipino, Croatian, Albanian, Swahili and Zulu, with the iPhone's Face ID prompt. The app follows a phone set to
  one of them and lists them under Language; a phone in any other language still gets English. Check pictures keep
  their English names in these languages.
- **Five more languages** (agent translated), 15 in all: German, Italian, Spanish, French and Portuguese (Brazilian
  wording), with the iPhone's Face ID prompt. They work like the eight above: the app follows the phone, and check
  pictures keep their English names.

### Security
- **Protection against future quantum computers.** Someone who records your messages today and one day owns a
  quantum computer still cannot read them. Every new message and chat file gets a second lock (ML-KEM-768) on top
  of the existing one, and reading it needs both broken.
  - People you add from now on are protected from the very first message.
  - Chats you already have turn it on by themselves once both of you have this version and each sends a message;
    nobody has to add anyone again. Each person's page says where the chat stands: protected, turning on, or
    "not quantum-protected yet".
  - Someone still on an older Fuzzzy Ink keeps working with you, unprotected, and their page says so. Your new
    invites need this version to accept them.
  - Once a chat is protected, an unprotected message for it is refused and the app says why. Messages from before
    stay readable and are marked as not quantum-protected.
  - The safety numbers of protected chats are version 3 (pictures version 4); compare them only when both phones
    show the same version. A chat that turned protection on after you checked it offers, once, to compare the new
    number.
  - The new invites and acceptances are longer, so they go as a link, a file or text, no longer as a QR code.
  - **The second lock changes its keys about every 10 messages** (it was about every 50). If someone ever copied
    a chat's keys from a device, the copy stops reading after about a dozen further messages once both of you
    have written. The price is size: the messages that carry a new key are about 1.4 kB instead of about a
    quarter of that, and they go as a link, text or file, not as a QR code. In a chat where you take turns that
    is about one message in six and about 18 kB more per 100 short messages; when each of you writes several in a
    row it is more (up to about half the messages and 56 kB per 100).
  - Going back to an older version of the app afterwards is not supported: chats this version has used will not
    open there until you install it again.
- **Fixes from the first independent security review of this version:**
  - On Android, a hiccup in the phone's secure key storage can no longer erase your chats and safe. The app used to
    read such an error as "nothing set up yet" and start over; it now says it can't read the keys and offers Try
    again. If the keys are really gone while your chats or safe are still there, it tells you so and erases only if
    you choose to.
  - The strength meter no longer calls short passwords and repeated words "good". A password that locks a text, a
    file or a history file needs at least 12 characters; what you locked before still opens.
  - "Different numbers" on a checked person now marks them as not checked before showing what to do. The new-number
    check after a chat turns on quantum protection is offered only once the other phone can show the new number,
    and a chat whose protection could not be read is never shown as checked.
  - People appear as checked only when the app could confirm it.
  - A reply to a protected invite that is not protected is named as such ("someone may be in between") instead of
    "damaged".
  - Files in a person's history are marked "Not quantum-protected" like messages, and choosing a protected file
    you already opened says "Already opened" instead of "damaged".
  - The app locks when you leave it even if you left while it was still unlocking, and a safe that was still
    opening when the app locked stays locked.
  - The wait after wrong passwords is no longer ended by restarting the app after changing the phone's clock (time
    with the app closed no longer counts towards the wait), and a wait that can't be read counts as a wait.
  - Making a new recovery key no longer deletes the old one first: the old key works until you save or skip the
    new one.
  - Linux: the app's files are readable by your user account only.
  - The post-quantum known-answer tests also run on 64-bit and 32-bit ARM.
  - **Nothing you open or lock is lost any more if the app stops at the wrong moment.** A message, a file or a
    new connection could be lost for good when the app was closed by the phone, locked itself, or could not save
    to its history right after opening or locking, and pasting the message again then said "damaged" or "already
    opened". Now the app keeps what it just opened or locked in a sealed place until it is safely in the history,
    and finishes saving the next time you unlock:
    - A message you opened is shown even if it could not be saved right then, and appears in the person's history
      after the next unlock.
    - A message you locked is always handed to you to send, even if your own copy could not be saved right then;
      your copy appears in the history after the next unlock.
    - A file you received is kept unless it is really damaged. If opening it was stopped or failed (a full disk,
      for example), it is in the person's history and opens from there; nobody has to send it again.
    - A reply to your invite that was interrupted while connecting is finished at the next unlock, or by opening
      the same reply again, instead of saying "already used".
    - An invite whose creation was interrupted no longer leaves hidden leftovers on the phone.
  - A locked message or file this phone has no key for (too old, already opened here, or meant for someone else)
    now says so, instead of "damaged".
  - **Fingerprint and face unlock no longer keep your password on the phone.** They now keep a random secret that
    only opens the app (or My safe) on this phone and is useless anywhere else. The update switches over
    by itself the first time you unlock with your fingerprint or face (Android asks for it twice that once). If you
    type your password first instead, quick unlock is turned off and the app says so: turn it on again in Settings.
- **Fixes from the second independent security review of this version (app side):**
  - **The update no longer locks out anyone who only used their fingerprint or face.** The first version of the
    change above deleted the old fingerprint copy at once; someone who had forgotten the master password and had no
    recovery key could never get in again. The old copy now stays for exactly one unlock, which replaces it.
  - On Android, a passing error in the phone's key storage at app start can no longer wipe the app's keys (a
    storage option added after the first review could do that).
  - A phone that lost only one of its keys is no longer taken for an earlier test version and erased at the first
    run. It shows "keys missing"; if you saved a recovery key and the right keys are still there, the recovery key
    gets you back in. Nothing is erased without your explicit yes, the first run included.
  - When Android's key storage is broken for good, "Erase everything" now works, so the app is no longer stuck on
    that screen. If erasing still fails, the app tells you how to start over.
  - **The wait after wrong passwords is fair and cannot be skipped.** It now runs on the phone's own time since
    it was switched on: time with the phone asleep or the app closed counts, changing the date does nothing, and
    the countdown shows the same clock the check uses. Only switching the phone off and on repeats the part not yet
    waited. A fingerprint or face unlock no longer clears the count of wrong master passwords. A count the app
    can't read becomes one 30-second wait and repairs itself, instead of refusing every password for good.
  - **The strength meter judges a password by how hard it is to guess, not by its length.** Twelve digits, a date
    or two plain words read as weak or fair, and no longer lock a text, a file or a history file. Four random
    words, or a mix of letters, digits and symbols with no pattern, read as good.
  - "Right away" as your lock time now also holds for the first unlock after starting the app.
  - A person's "Checked" mark and protection line are current wherever you opened a message from (Home, a link, a
    shared file), and an old "Checked" can no longer come back after you unmarked someone.
  - If the protection of a chat is set up again on the other phone, your earlier check no longer covers it. The
    person's page now tells you so and asks you to compare numbers again; before, it said nothing.
  - While the other phone still shows the old number, the numbers screen no longer offers "Same" or "Different"
    (comparing then would always look different), also for people you never checked.
  - A reply you tap again after the app repaired an interrupted connection no longer warns that "someone else may
    have answered". An unprotected reply to a protected invite is named as such when it arrives as a link too.
  - A text over about 1 MB is refused before locking, with its own words ("save it as a file and lock the file"),
    and an over-long paste in Open says what is wrong. A message too large for the history can no longer block a
    chat.
  - The history is written to disk before the app lets go of its safety copy, so a power cut cannot lose the last
    message.
  - The safe's fingerprint or face unlock can no longer open the safe with an old key after its password was
    changed.
- **Fixes from the third independent security review of this version (app side):**
  - **A second answer to your invite is always warned about.** For people you connected with before version
    1.1.5, or whose connection the app repaired, a reply from a second person was told "already connected". It now
    gets the "someone else may have answered" warning. The same person's reply tapped again gets it too for those
    people, because the app cannot tell the two apart there; comparing pictures or numbers settles it. (This takes
    back the change described above under the second review.)
  - **Pictures that do not match are named on the person's page.** If the other phone's pictures do not match the
    invite you accepted, the person's page now says "Don't send them anything. Someone may be in between", as the
    pictures screen does. The calmer note added after the second review ("the protection was set up again on the
    other phone") is gone: it could only appear in this case, where its reason was wrong.
  - **A very long message says what is really wrong.** A text longer than a locked message can be no longer
    blames your copying alone. A partner still on an older Fuzzzy Ink can send such a text; the app now also says
    to ask the sender to save the text as a file and lock that file. This holds for a paste and for a text file.
  - **More well-known password patterns are refused for new passwords:** letters and digits in turn
    (`1q2w3e4r5t6y`), a letter between dots, words with the usual swaps (`P@ssw0rd`), written dates, phone
    numbers, keyboard rows (Georgian ones too), and a longer built-in list of common passwords. A password
    from a password manager, or four random words, is not turned down for looking like one of these. Your current
    passwords keep working.
  - On Android, a leftover note from version 1.1.7 could make the update delete the kept fingerprint copy before
    its one unlock. It is kept now.
  - A wait after wrong passwords that had already ended is no longer imposed again each time the phone restarts.
  - **An old fingerprint or face copy does not wait forever.** The copy an older version kept (it holds your
    password behind your fingerprint or face) is replaced at your first unlock, as before, and is now deleted
    unread after 90 days if it was never used, for example My safe's copy when the safe is never opened. Quick
    unlock is then off for that part and the app says so.
  - A received file is fully on disk under its final name before the app lets go of its safety copy of the key,
    so a power cut right after receiving cannot leave the history pointing at a missing file.
- **After updating:** if an older Fuzzzy Ink said a message is too old, keep the message and open it again after
  updating.
- **Crypto library security update.** The library that runs chats and pairing (vodozemac) moves from 0.10.0 to
  0.11.2, with the curve, JSON and hashing libraries under it, which closes six published security advisories,
  the most important about keys that were not fully wiped from memory. Messages look exactly as before: chats,
  waiting messages, kept files and invitations saved by version 1.1.7 keep opening after the update, and a person
  who has not updated yet can still read what you send.
- **My safe's own password means a new key.** Giving the safe its own password now draws a new safe key, re-locks
  every item under it and draws a new recovery key, shown right away; someone who knew the master password before,
  or who made a recovery key of their own with it, can no longer open the safe.
- **A link or a file from another app never opens or connects anything by itself.** A message link (or file)
  asks "Open the message from {name}?" first, a reply asks "Connect with {name}?", and the "someone else answered
  your invite" warning shows only for a reply that really answers your invite. Message links no longer carry the
  chat's id.
- **Nothing plain leaves by accident.** Only locked output (and, behind a switch, a safe password) can be copied;
  password, recovery-key, message and opened-item fields offer no Copy, Share, Look Up or other apps' text actions
  (Translate and the like), and keyboards are asked not to learn what is typed. A copied safe password is cleared
  after 30 seconds, now also in the background on Android, and kept out of Windows clipboard history and the cloud
  clipboard; every copy is cleared when the app locks.
- **Private screens** (unlock, recovery key, My safe, opened messages and files, a person's page, Basics) are kept
  out of screenshots, recordings and the app switcher on Android, iPhone, macOS and Windows. On a phone the app
  switcher shows no picture of any screen (iPhone, and Android 13 and later).
- **The app keeps only locked files.** Plain copies exist only while a file is shown, saved or shared, in a private
  folder wiped right after, when the app locks and at every launch (picked files on iPhone included). Nothing is
  written to Downloads or the Files app any more. A received file is kept under the name its sender sealed inside
  it.
- **Every form that takes the master password counts wrong tries**, My safe's own password has its own count, and
  setting the device clock forward or back no longer ends a wait or skips the lock.
- **Erase everything** also clears preferences, remembered replies, picked files and a waiting link, and the
  database file is compacted at the next launch.
- **Fingerprint unlock** accepts strong biometrics only and asks every time.
- **The safety number shows its version**, so two app versions that compute it differently show different versions
  instead of different digits that look like an attack. The digits of 1.1.1 and later are unchanged.
- **Any file name can be received.** A name the partner chooses is made safe on both sides (characters Windows
  forbids, device names such as `CON`, trailing dots, very long names) instead of making the file impossible to
  receive.
- **One copy of the app per device.** A second copy of the app can no longer open the same chats at the same time
  (which could corrupt a chat or reuse a message key); deleting a chat overwrites its saved state in place first.
- **Builds:** outside build steps are pinned to exact commits with the least permissions; checks also run on the
  integration branch; every package install enforces the lock file; the build service's Rust installer is pinned by
  checksum; store builds compile the encryption core with the pinned Rust version and lock file; release builds are
  signed only with the real keys from the build service and stop when a key is missing; the patched `ctutils` and
  `tokio` versions are in. The production link files trust the production app only. Development builds no longer
  log opened messages.

### Changed
- **Your app password is your choice.** The app takes any password you type for the master password and for My
  safe's own password; only an empty one is refused. It still shows how strong the password is and suggests a
  stronger one ("Easy to guess. A few random words are stronger. You can still use it."), and the same button
  goes on with one tap. These two passwords guard keys that stay on your device, so someone has to get into the
  device first.
- **A password that locks something you send or save elsewhere must still reach "Good".** That is a
  password-locked text, a password-locked file and a saved history file: they leave your device, and there the
  password is all that protects them. Opening something that is already locked never checks the strength.
- **The app is called Fuzzzy Ink** (was Fuzzzy Seal) wherever a person sees the name: the home-screen and window
  titles on every platform, the welcome and unlock screens, the Face ID and biometric prompts, and the text sent with a
  shared invitation, acceptance or message, in English and Georgian. The identifiers changed too, from 1.1.1 on:
  the app id is `com.fuzzzycore.ink` (1.1.0 was `com.fuzzzytechnologies.fuzzy_chat`, so a 1.1.0 install never
  updates to this app — install it fresh), the Dart package is `fuzzzy_ink`, and the safety-number domain
  separator is `FUZZZYINK_SAFETY_NUMBER_V1`, so a 1.1.0 device shows different safety-number digits.
- **Files go where you put them.** The app no longer writes plain files to `Downloads/Fuzzzy Ink/` on Android or to a
  Documents folder visible in the iPhone Files app: you save or share each file through the system, and the app
  keeps only the locked copy. Files saved by earlier builds stay where they are and are not moved. My safe moved to
  the app's private folder (it was in Documents, where iPhone's Files app and cloud folders could see it).

## [1.1.0] — 2026-09-13

The cryptography was rebuilt from the ground up. The app had not launched, so every format was broken on purpose:
there is no migration path and no compatibility code. Full write-up: [`documents/security/HARDENING_2026.md`](documents/security/HARDENING_2026.md);
before/after glossary and mind-map: [`documents/security/WHAT_CHANGED.md`](documents/security/WHAT_CHANGED.md).

### Added
- **Rust crypto core** `rust/fuzzy_crypto_core` behind `flutter_rust_bridge` 2.13.0 — Dart never sees a key. Built only from
  audited crates: `vodozemac` 0.10.0 (Olm double ratchet), `chacha20poly1305` + `aead-stream` (XChaCha20-Poly1305 / STREAM),
  `argon2` (Argon2id, 64 MiB / t = 4), `sha2`, `subtle`, `zeroize`, `getrandom`.
- **Forward secrecy:** every message and file is encrypted under a key used exactly once; a blob unfuzzes once, on the device it
  was meant for. Pairing blobs are Ed25519-signed; a **60-digit safety number** and a shield indicator let both people rule out a
  man-in-the-middle.
- **Files:** chunked STREAM containers (1 MiB) — a tampered or truncated file is refused before a byte reaches the disk.
  Throughput ≈ 580 MB/s on an Apple-silicon Mac (was 1.2 MB/s).
- **Sealed history:** received text history is sealed per chat under a random per-chat key held only on that device, behind the
  app-lock password (owner decision D-1); **chat archive export** as a password-sealed file; **About encryption** page, onboarding
  slide and README copy stating the trade-offs (single-use blobs, 63-behind window, files in the clear, chat id in links).
- **App lock, vault, Basics** now keep a wrapped key rather than a verification token; Basics passphrases go through Argon2id.
- **Evidence for an audit:** `documents/security/{PROTOCOL,THREAT_MODEL,RELEASE}.md`, byte-exact test vectors, CycloneDX SBOMs,
  `SECURITY.md` + `security.txt` (GitHub private vulnerability reporting enabled).
- **Release pipeline:** every `v*` tag publishes `SHA256SUMS` and SLSA build-provenance attestations; the Rust core is rebuilt on
  two independent runners and the shipped Linux and Android cores are gated byte-identical to the rebuild.
- Marionette instrumentation of the development flavour for live QA; a file-encryption benchmark tile (development flavour only).

### Changed
- Wire and on-disk formats: every blob, file container, state file and wrapped key starts with `FUZZ 01 <type>`; old blobs
  and files are not readable. Version `1.0.0+1` → `1.1.0+2`.
- The app opts out of OS/cloud backups on every platform; keychain items are device-only.

### Removed
- The pure-Dart crypto stack and the vendored PointyCastle fork (RSA-4096/OAEP + AES-GCM, one long-lived key per chat) —
  deleted, not kept behind a flag. All nine findings of the 2026 hardening brief (F-1 … F-9) are closed.

[1.1.0]: https://github.com/fuzzzy-bot/fuzzy_chat/releases/tag/v1.1.0
