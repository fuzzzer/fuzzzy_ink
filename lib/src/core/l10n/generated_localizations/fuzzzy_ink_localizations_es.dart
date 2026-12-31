// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class FuzzzyInkLocalizationsEs extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Volver';

  @override
  String get failedToCreateChat =>
      'No se pudo añadir a la persona. Inténtalo de nuevo.';

  @override
  String get failedToReadAcceptance => 'No se pudo leer la aceptación.';

  @override
  String get deleteChat => 'Eliminar persona';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get copiedToTheClipboard => 'Copiado al portapapeles.';

  @override
  String get copy => 'Copiar';

  @override
  String get share => 'Compartir';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return '¿Eliminar a $personName?';
  }

  @override
  String get failedToGetAcceptance => 'No se pudo obtener la aceptación.';

  @override
  String get errorPickingFiles => 'Error al elegir archivos.';

  @override
  String get loading => 'Cargando';

  @override
  String get failedToProcessFiles => 'No se pudieron procesar los archivos';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Ya tienes a alguien con este nombre.';

  @override
  String get open => 'Abrir';

  @override
  String get dropFilesHere => 'Suelta archivos aquí';

  @override
  String get basicEncryption => 'Cifrado básico';

  @override
  String get customKey => 'Clave personalizada';

  @override
  String get enterYourSecretKey => 'Escribe tu clave secreta';

  @override
  String get textToEncryptDecrypt => 'Texto para cifrar o descifrar';

  @override
  String get encryptText => 'Cifrar texto';

  @override
  String get decryptText => 'Descifrar texto';

  @override
  String get result => 'Resultado';

  @override
  String get processSelectedFiles => 'Procesar archivos seleccionados';

  @override
  String get pleaseEnterAKey => 'Por favor, escribe una clave';

  @override
  String get pleaseSelectFilesToProcess =>
      'Por favor, selecciona archivos para procesar';

  @override
  String get anUnknownErrorOccurred => 'Ocurrió un error desconocido';

  @override
  String get textAndKeyCannotBeEmpty =>
      'El texto y la clave no pueden estar vacíos';

  @override
  String get encryptionFailed => 'Error al cifrar';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'El texto cifrado y la clave no pueden estar vacíos';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Error al descifrar. Comprueba tu clave o el texto cifrado.';

  @override
  String get next => 'Siguiente';

  @override
  String get settings => 'Ajustes';

  @override
  String get invalidLink => 'Este enlace no es válido o está dañado.';

  @override
  String get alreadyConnected => '¡Ya conectados!';

  @override
  String get cantAcceptOwnInvitation =>
      'No puedes aceptar tu propia invitación.';

  @override
  String get chatNotFoundForAcceptance =>
      'Esta aceptación no coincide con ninguna invitación que enviaste.';

  @override
  String get failedToProcessAcceptance =>
      'No se pudo leer este enlace de aceptación.';

  @override
  String get vaultUntitled => 'Sin título';

  @override
  String get vaultSave => 'Guardar';

  @override
  String get vaultPasswords => 'Contraseñas';

  @override
  String get vaultNotes => 'Notas';

  @override
  String get vaultFiles => 'Archivos';

  @override
  String get vaultFileLabel => 'Archivo';

  @override
  String get vaultAll => 'Todo';

  @override
  String get vaultPasswordLabel => 'Contraseña';

  @override
  String get vaultNoteLabel => 'Nota';

  @override
  String get vaultIncorrectPassword => 'Contraseña incorrecta';

  @override
  String get vaultForgotPassword =>
      '¿Olvidaste la contraseña? Tus datos están cifrados y no se pueden recuperar.';

  @override
  String get unknownError => 'Error desconocido';

  @override
  String get keyStrengthWeak => 'Débil (demasiado corta)';

  @override
  String get keyStrengthModerate =>
      'Moderada (conviene añadir números o letras)';

  @override
  String get keyStrengthStrong => 'Fuerte';

  @override
  String get keyStrengthGood => 'Buena';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Procesando: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Error al procesar';

  @override
  String get chatUnlockTitle => 'Desbloquear Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Contraseña incorrecta';

  @override
  String get chatAuthUnlock => 'Desbloquear';

  @override
  String get chatAuthResecuringKeys => 'Asegurando de nuevo tus claves…';

  @override
  String get benchmarkFileEncryption => 'Prueba de sellado de archivos (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Sella y abre un archivo de prueba de 64 MiB y muestra los MB/s';

  @override
  String get benchmarkResult => 'Resultado de la prueba';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Cifrado: $encrypt MB/s · Descifrado: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (no incluido en los MB/s)\n$device · compilación $buildMode';
  }

  @override
  String get close => 'Cerrar';

  @override
  String get chatAuthPasswordTooWeak =>
      'La contraseña es demasiado débil. Usa una más larga con letras, números y símbolos.';

  @override
  String get accessPasswordFirst => 'Escribe una contraseña primero.';

  @override
  String get biometricNotStrongEnough =>
      'La huella o el desbloqueo facial de este dispositivo no son lo bastante seguros para resguardar tu contraseña. Sigue desbloqueando con tu contraseña.';

  @override
  String get biometricNotTurnedOn => 'No se activó el desbloqueo rápido.';

  @override
  String get vaultBiometricInvalidated =>
      'Cambió tu huella o tu rostro, así que se desactivó el desbloqueo rápido. Actívalo de nuevo en Ajustes.';

  @override
  String get invitationAlreadyUsed => 'Esta invitación ya se usó.';

  @override
  String get invalidInvitation => 'Esta invitación no es válida o está dañada.';

  @override
  String get invalidAcceptance => 'Esta aceptación no es válida o está dañada.';

  @override
  String get wrongChatBlob => 'Esto pertenece a otra persona.';

  @override
  String get corruptBlob => 'Este no es un mensaje sellado válido.';

  @override
  String get safetyNumberTitle => 'Número de seguridad';

  @override
  String safetyNumberVersion(int version) {
    return 'Versión $version. Si la otra persona ve otra versión, o ninguna, hay que actualizar ambas apps antes de comparar.';
  }

  @override
  String get wrongPasswordFile =>
      'Contraseña incorrecta: este archivo no se abre con ella.';

  @override
  String get fileStillArriving =>
      'Este archivo todavía se está escribiendo: espera hasta que llegue por completo e inténtalo de nuevo.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Este archivo no se puede abrir; pídele a quien lo envió que lo envíe de nuevo.';

  @override
  String get basicsWrongPassword =>
      'Clave incorrecta: este texto no se abre con ella.';

  @override
  String get forwardSecrecyTitle => 'Se abre una vez, en este dispositivo';

  @override
  String get forwardSecrecyNotice =>
      'Cada mensaje sellado se puede abrir una vez, solo en este dispositivo. Tu historial se queda en la app: exporta un archivo para hacer una copia de seguridad. Un dispositivo nuevo no puede leer mensajes antiguos.';

  @override
  String get aboutEncryptionTitle => 'Sobre el cifrado';

  @override
  String get aboutEncryptionHistoryTitle => 'Tu historial en este dispositivo';

  @override
  String get aboutEncryptionBodyHistory =>
      'Cada texto que sellas o abres se guarda en la app, sellado por persona con una clave que solo tiene este dispositivo. Tu contraseña maestra resguarda todas las claves: si no tienes ni esa contraseña ni tu clave de recuperación, no se puede abrir nada de lo que se guarda aquí. Mi caja fuerte se abre con la contraseña maestra o con una contraseña propia; si le pones una contraseña propia, también recibe una clave nueva y una clave de recuperación nueva. Los archivos se guardan de la misma manera: la app guarda solo el archivo sellado y lo desbloquea en el momento en que lo abres, lo guardas o lo compartes. Un archivo que guardas o compartes es tuyo: sale de la app como un archivo normal, así que cuídalo como cualquier otro archivo. La app se bloquea tras el tiempo de inactividad que elijas y cuando lleva un rato en segundo plano. Si activas la huella o el desbloqueo facial, tu contraseña se guarda en este dispositivo para que tu huella o tu rostro puedan liberarla.';

  @override
  String get aboutEncryptionWindowTitle => 'Abrir en orden';

  @override
  String get aboutEncryptionBodyWindow =>
      'La app guarda claves para los mensajes saltados, pero no sin límite. Un mensaje que quede más de 63 por detrás del más reciente que ya abriste de esa persona ya no se puede abrir (la app dice que es demasiado antiguo), y no se guardan más de 40 mensajes saltados a la vez. Tampoco puedes abrir tus propios mensajes enviados; por eso la app guarda lo que enviaste.';

  @override
  String get aboutEncryptionLinksTitle => 'Enlaces de mensajes';

  @override
  String get aboutEncryptionBodyLinks =>
      'Un enlace lleva solo el mensaje sellado, después del #, la parte que un navegador nunca envía a ningún servidor. Un enlace nunca abre nada por sí solo: la app muestra de quién es y lo abre solo cuando tocas Abrir. Un enlace de aceptación te conecta solo cuando tocas Conectar.';

  @override
  String get aboutEncryptionErrorsTitle => 'Qué significan los errores';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Ya abierto”: este mensaje ya se abrió antes en este dispositivo o su clave de un solo uso desapareció (se saltaron más de 40 mensajes anteriores o la conversación avanzó varias rondas desde entonces), así que nunca podrá leerse aquí. “No es un mensaje sellado válido”: está dañado, incompleto o pertenece a otra persona; la app no puede distinguir entre estos casos. “Demasiado antiguo”: está más de 63 mensajes por detrás del más reciente que ya abriste de esa persona. “Clave incorrecta” / “Contraseña incorrecta” (Cifrado básico): la clave o la contraseña no coincide, o el texto o el archivo está dañado; la app tampoco puede distinguir entre estos casos. En el caso de los archivos, una recepción que falla o se cancela después de haber empezado ya usó la clave de un solo uso del archivo: pídele a quien lo envió que lo envíe de nuevo.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Cada persona con la que te conectas tiene cuatro imágenes de seguridad y un número de seguridad de 60 dígitos, ambos calculados a partir de las claves de identidad de los dos dispositivos. Dile las imágenes en una llamada y escucha las suyas, o compara el número por voz o en persona: si coinciden, nadie estuvo en medio al conectarse. Quien aceptó la invitación ve las imágenes tras el primer mensaje de quien la envió. “Comprobado” es tu propia nota de que lo hiciste; la app no puede comprobarlo por ti.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Por dentro';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'Los mensajes usan el doble trinquete de Olm (vodozemac, auditado de forma independiente): una clave nueva por cada mensaje, que es lo que hace que un mensaje sellado sea de un solo uso. Los archivos se sellan por bloques con XChaCha20-Poly1305; si un archivo está dañado, se rechaza y no queda nada en el disco. Las contraseñas pasan por Argon2id. Tus claves secretas viven en el núcleo nativo de la app y nunca se envían a ningún lugar. No hay versión web: el núcleo es código nativo.';

  @override
  String get alreadyReceived =>
      'Este archivo ya se recibió en este dispositivo; no se puede abrir una segunda vez.';

  @override
  String get fileTooOld =>
      'Este archivo es demasiado antiguo para abrirlo; antes se abrieron muchos mensajes más nuevos.';

  @override
  String get fileCorrupt =>
      'No es un archivo sellado válido: está dañado, incompleto o es de otra persona.';

  @override
  String get fileCancelled =>
      'Se canceló la recepción: ya no se puede abrir este archivo en este dispositivo. Pide a quien lo envió que lo envíe de nuevo.';

  @override
  String get exportChatArchiveFailed =>
      'No se pudo guardar el historial como archivo.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Todavía no hay historial para guardar.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Desbloquea Fuzzzy Ink primero: no se puede leer tu historial mientras la app está bloqueada.';

  @override
  String get couldNotOpenFile => 'No se pudo abrir el archivo.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get termsOfUse => 'Términos de uso';

  @override
  String get support => 'Soporte';

  @override
  String get dataDeletion => 'Eliminar tus datos';

  @override
  String get couldNotOpenLink => 'No se pudo abrir el enlace.';

  @override
  String get biometricUnlockChats =>
      'Confirma que eres tú para desbloquear Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Confirma que eres tú para abrir Mi caja fuerte';

  @override
  String get biometricUnlockVaultTitle => 'Abrir Mi caja fuerte';

  @override
  String get biometricSavePassword =>
      'Confirma que eres tú para activar el desbloqueo rápido';

  @override
  String get vaultMoveUnfinishedTitle => 'No se movió Mi caja fuerte';

  @override
  String get vaultMoveUnfinishedMessage =>
      'No se pudo mover Mi caja fuerte a su espacio seguro dentro de la app. No se borró nada. Cierra y vuelve a abrir la app para intentarlo de nuevo.';

  @override
  String get copyRefused => 'Solo se puede copiar texto sellado.';

  @override
  String get vaultCopyPassword => 'Copiar contraseña';

  @override
  String get saveFile => 'Guardar';

  @override
  String get fileSaved => 'Guardado.';

  @override
  String get couldNotSaveFile => 'No se pudo guardar el archivo.';

  @override
  String get unfuzzingFile => 'Abriendo…';

  @override
  String get fileNoPreview =>
      'Este archivo no se puede mostrar en la app. Guárdalo para abrirlo con otra app.';

  @override
  String get basicsFuzzedFilesTitle => 'Archivos sellados guardados en la app';

  @override
  String get masterPassword => 'Contraseña maestra';

  @override
  String get masterPasswordPreviousData =>
      'Esta versión usa una contraseña maestra. Las personas, el historial y Mi caja fuerte de la versión de prueba anterior no se pueden abrir con ella, así que se eliminarán. Los archivos que guardaste siguen donde están.';

  @override
  String get accessSetupInterrupted =>
      'La configuración no terminó la última vez. Si viste una clave de recuperación entonces, no funcionará. Recibirás una nueva.';

  @override
  String get masterPasswordFailed =>
      'No se pudieron crear tus claves. Inténtalo de nuevo.';

  @override
  String get recoveryKeyTitle => 'Clave de recuperación';

  @override
  String get recoveryKeySaveFailed => 'No se guardó la clave de recuperación.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Clave de recuperación de Fuzzzy Ink\n\n$key\n\nSi olvidas tu contraseña maestra, esta clave te permite crear una nueva. Guárdala en un lugar seguro, fuera del dispositivo. Sin tu contraseña ni esta clave de recuperación, nadie (ni siquiera nosotros) puede recuperar tus datos.\n';
  }

  @override
  String get recoveryKeyField => 'Clave de recuperación';

  @override
  String get recoveryKeyTypo =>
      'Esta clave de recuperación tiene un error de escritura. Comprueba cada grupo de cuatro.';

  @override
  String get recoveryKeyWrong => 'Esta clave de recuperación no abre esta app.';

  @override
  String get chatUnlockErase => 'Borrar todo y empezar de nuevo';

  @override
  String get eraseTitle => '¿Borrar todo?';

  @override
  String get eraseMessage =>
      'Tus personas, tu historial, Mi caja fuerte y tus ajustes se borran para siempre de este dispositivo. No se puede deshacer. Los archivos que guardaste siguen donde están.';

  @override
  String get eraseConfirm => 'Borrar todo';

  @override
  String get storageUnavailable =>
      'Fuzzzy Ink no puede leer el almacenamiento seguro de claves de este dispositivo, así que la app sigue bloqueada. Inténtalo de nuevo; si sigue pasando, reinicia el dispositivo.';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get appLockNow => 'Bloquear Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'No se guardó el ajuste.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Abrir Mi caja fuerte con mi contraseña maestra';

  @override
  String get vaultRecoverySubmit => 'Abrir Mi caja fuerte';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabMySafe => 'Mi caja fuerte';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get homeLockTitle => 'Sellar';

  @override
  String get homeLockSubtitle => 'Para una persona';

  @override
  String get homeOpenTitle => 'Abrir';

  @override
  String get homeOpenSubtitle => 'Lo que recibiste';

  @override
  String get homePeople => 'Personas';

  @override
  String homePeopleCount(int count) {
    return 'Personas · $count';
  }

  @override
  String get homeAdd => 'Añadir';

  @override
  String get homeAddPerson => 'Añadir una persona';

  @override
  String get homeNoOneYet => 'Nadie todavía';

  @override
  String get homeLoadError =>
      'No se pudieron cargar tus personas. Cierra y vuelve a abrir la app.';

  @override
  String get stepYouSendInvite => 'Envías una invitación';

  @override
  String get stepTheyReply => 'La otra persona acepta';

  @override
  String get stepInviteSent => 'Invitación enviada';

  @override
  String stepNameReplies(String name) {
    return '$name acepta';
  }

  @override
  String get stepLockForEachOther => 'Sellar entre los dos';

  @override
  String stepsProgress(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Paso $step de $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Listo: $step';
  }

  @override
  String stepNext(String step) {
    return 'Siguiente: $step';
  }

  @override
  String get addSendInvite => 'Enviar una invitación';

  @override
  String get addYouStart => 'Empiezas tú';

  @override
  String get addGotInvite => 'Recibí una invitación';

  @override
  String get addTheyStarted => 'Empezó la otra persona';

  @override
  String get chipWaitingForReply => 'Esperando aceptación';

  @override
  String get chipChecked => 'Comprobado';

  @override
  String get chipNotChecked => 'Sin comprobar';

  @override
  String get personRowWaitingLine => 'Luego ya se podrá sellar entre los dos';

  @override
  String waitNoteReply(String name) {
    return 'Cuando $name acepte, ya se podrán sellar mensajes entre los dos.';
  }

  @override
  String get waitNoteAnyWay =>
      'Envía la invitación como quieras, incluso en público. Sigue siendo segura.';

  @override
  String get linkWhy => '¿Por qué?';

  @override
  String get linkHow => '¿Cómo?';

  @override
  String get linkMore => 'Más';

  @override
  String get linkOpensExplanation => 'Abre una explicación';

  @override
  String get gotIt => 'Entendido';

  @override
  String get infoNoResetTitle => '¿Por qué no se puede restablecer?';

  @override
  String get infoNoResetLine1 => 'Tu contraseña nunca sale de este teléfono.';

  @override
  String get infoNoResetLine2 =>
      'No podemos verla, así que nadie puede restablecerla.';

  @override
  String get infoNoResetLine3 =>
      'Tu clave de recuperación es la única llave de repuesto.';

  @override
  String get infoRecoveryKeyTitle => 'Tu clave de recuperación';

  @override
  String get infoRecoveryKeyLine1 =>
      'Tu llave de repuesto si olvidas la contraseña.';

  @override
  String get infoRecoveryKeyLine2 =>
      'Abre Fuzzzy Ink, y también Mi caja fuerte.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Imprímela o guárdala fuera de este teléfono. Quien la tenga junto con tu teléfono puede abrirlo todo.';

  @override
  String get infoOpensOnceTitle => '¿Por qué solo una vez?';

  @override
  String get infoOpensOnceLine1 =>
      'Cada contenido sellado tiene su propia clave.';

  @override
  String get infoOpensOnceLine2 =>
      'Al abrirlo, la clave se gasta, en cualquier teléfono.';

  @override
  String get infoOpensOnceLine3 => 'Una copia queda en tu historial, sellada.';

  @override
  String get infoSafeAnywhereTitle => 'Es seguro enviarla por cualquier medio';

  @override
  String get infoSafeAnywhereLine1 => 'Una invitación no puede abrir nada.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Solo su aceptación crea la conexión entre los dos.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Luego compruebas las imágenes con esa persona para saber que es quien dice ser.';

  @override
  String get infoCheckNumbersTitle => '¿Por qué comprobar los números?';

  @override
  String get infoCheckNumbersLine1 =>
      'Cualquiera que haya visto tu invitación podría aceptarla.';

  @override
  String get infoCheckNumbersLine2 =>
      'Mismos números en ambos teléfonos: nadie estuvo en medio.';

  @override
  String get infoFilesTitle => '¿A dónde van los archivos?';

  @override
  String get infoFilesLine1 => 'Fuzzzy Ink solo guarda la copia sellada.';

  @override
  String get infoFilesLine2 => 'Abrir lo muestra aquí. No se guarda nada.';

  @override
  String get infoFilesLine3 =>
      'Guardar te da una copia normal. A partir de ahí, te toca mantenerla a salvo.';

  @override
  String get infoNoCopyingTitle => '¿Por qué no se puede copiar?';

  @override
  String get infoNoCopyingLine1 =>
      'Lo que abres se queda dentro de Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Solo se puede copiar el texto sellado. Es seguro en cualquier lugar.';

  @override
  String get infoPasswordLockingTitle => 'Sellar con contraseña';

  @override
  String get infoPasswordLockingLine1 =>
      'Cualquiera con la contraseña puede abrirlo.';

  @override
  String get infoPasswordLockingLine2 =>
      'Di la contraseña. Nunca la envíes con lo sellado.';

  @override
  String get infoSafePasswordTitle => 'Contraseña propia de Mi caja fuerte';

  @override
  String get infoSafePasswordLine1 => 'Una contraseña más que recordar.';

  @override
  String get infoSafePasswordLine2 =>
      '¿La olvidaste? Tu clave de recuperación también abre Mi caja fuerte.';

  @override
  String get tagNoCopyNoScreenshots => 'Sin copiar · sin capturas';

  @override
  String get tagNoCopy => 'Sin copiar';

  @override
  String get lockWhoTitle => '¿Para quién es?';

  @override
  String get lockWithPassword => 'Sellar con contraseña';

  @override
  String get lockNoInviteNeeded => 'No hace falta invitación';

  @override
  String get lockAddPersonFirst => 'Agrega una persona primero';

  @override
  String get orDivider => 'o';

  @override
  String get openWhatYouGot => 'Abre lo que recibiste';

  @override
  String get openPasteIt => 'Pegar';

  @override
  String get openPasteItHint => 'Texto sellado, invitación o aceptación';

  @override
  String get openLinksTip =>
      'Los enlaces y códigos QR llegan aquí. Nada se abre hasta que toques Abrir.';

  @override
  String get openNothingToPaste =>
      'Nada que pegar. Copia primero el texto sellado.';

  @override
  String get openLockedWithPassword => 'Sellado con contraseña';

  @override
  String get lockStepWho => 'Quién';

  @override
  String get lockStepWhat => 'Qué';

  @override
  String lockForName(String name) {
    return 'Sellar para $name';
  }

  @override
  String get lockKindMessage => 'Mensaje';

  @override
  String get lockKindFile => 'Archivo';

  @override
  String get lockWriteMessageHint => 'Escribe tu mensaje…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Solo $name puede abrirlo, una vez.';
  }

  @override
  String get lockChooseFile => 'Elegir archivos';

  @override
  String get lockDropHint => 'O suéltalos aquí en una computadora';

  @override
  String get lockChangeFile => 'Cambiar';

  @override
  String get lockPasswordLabel => 'Contraseña para esto';

  @override
  String get lockSayPassword => 'Di la contraseña. No la envíes.';

  @override
  String get lockAction => 'Sellar';

  @override
  String get lockWriteSomethingFirst => 'Escribe algo primero.';

  @override
  String get lockChooseFileFirst => 'Elige un archivo primero.';

  @override
  String get lockPasswordNotGood => 'Tiene que llegar a Buena.';

  @override
  String get lockFailed => 'No se pudo sellar. Inténtalo de nuevo.';

  @override
  String get lockStoppedNothingKept => 'Detenido. No se guardó nada.';

  @override
  String get workingLocking => 'Sellando';

  @override
  String get workingOpening => 'Abriendo';

  @override
  String get workingStarting => 'Iniciando…';

  @override
  String get workingPause => 'Pausar';

  @override
  String get workingGoOn => 'Seguir';

  @override
  String get workingPaused => 'En pausa';

  @override
  String lockedForName(String name) {
    return 'Sellado para $name';
  }

  @override
  String get lockedWithPassword => 'Sellado con contraseña';

  @override
  String get lockedNowSendIt => 'Ahora envíalo.';

  @override
  String get lockedSentToShareMenu => 'Enviado a tu menú de compartir.';

  @override
  String get lockedShareAgain => 'Compartir de nuevo';

  @override
  String get lockedCopyText => 'Copiar texto sellado';

  @override
  String get lockedSaveFile => 'Guardar archivo sellado';

  @override
  String get flowDone => 'Listo';

  @override
  String get openChooseFile => 'Elegir archivos';

  @override
  String get openChooseFileHint => 'Uno o más archivos .fuzz';

  @override
  String get openReading => 'Leyendo…';

  @override
  String openLinkTitle(String name) {
    return '¿Abrir el mensaje de $name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return '¿Abrir el archivo de $name?';
  }

  @override
  String get openLinkLine =>
      'Se abre una vez y luego se queda en tu historial con esa persona.';

  @override
  String get openLinkOpen => 'Abrir';

  @override
  String get openLinkNotNow => 'Ahora no';

  @override
  String replyLinkTitle(String name) {
    return '¿Conectar con $name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Conéctate solo si $name te envió esta aceptación.';
  }

  @override
  String get replyLinkConnect => 'Conectar';

  @override
  String get linkWaitsForSafe =>
      'Hay un enlace esperando. Se abrirá cuando salgas de este elemento de la caja fuerte.';

  @override
  String get fileWaitsForSafe =>
      'Hay un archivo esperando. Se abrirá cuando salgas de este elemento de la caja fuerte.';

  @override
  String openedFromName(String name) {
    return 'De $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Ahora mismo · guardado en el historial de $name';
  }

  @override
  String get openedWithPassword => 'Abierto con contraseña';

  @override
  String get openedNotKept => 'Ahora mismo · no guardado';

  @override
  String openedInHistoryNow(String name) {
    return 'Ahora está en el historial de $name.';
  }

  @override
  String get openedSaveTip => 'Guardar te da una copia normal. Luego es tuya.';

  @override
  String get openPasswordTitle => '¿Cuál es la contraseña?';

  @override
  String get openPasswordLabel => 'Contraseña';

  @override
  String get openPasswordWrong =>
      'Con esa no se abre. Compruébala e inténtalo de nuevo.';

  @override
  String get openErrorAlreadyTitle => 'Ya abierto';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Cada cosa sellada se abre una vez. Está en el historial de $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'No es de tus personas';

  @override
  String get openErrorNotYoursLine => 'Pídele una invitación primero.';

  @override
  String get openErrorDamagedTitle => 'No se puede abrir esto';

  @override
  String get openErrorDamagedLine =>
      'Puede estar cortado, ser demasiado antiguo o ser para otra persona. Pídele que lo selle de nuevo.';

  @override
  String get openErrorOldTitle => 'Demasiado antiguo para abrirlo';

  @override
  String openErrorOldLine(String name) {
    return 'Pídele a $name que lo selle de nuevo.';
  }

  @override
  String get openErrorNewerTitle => 'Necesita un Fuzzzy Ink más reciente';

  @override
  String get openErrorNewerLine =>
      'Actualiza la app y luego inténtalo de nuevo.';

  @override
  String get openErrorOwnTitle => 'Esa es tu propia invitación';

  @override
  String get openErrorOwnLine => 'Envíasela a la otra persona.';

  @override
  String get openErrorConnectedTitle => 'Ya conectados';

  @override
  String openErrorConnectedLine(String name) {
    return 'Ya tienes conexión con $name.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Esto no es de Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Abre texto sellado, una invitación o una aceptación.';

  @override
  String get openErrorArrivingTitle => 'Aún está llegando';

  @override
  String get openErrorArrivingLine =>
      'Espera a que el archivo llegue por completo y luego inténtalo de nuevo.';

  @override
  String get openErrorResendTitle => 'Este archivo no se abrió';

  @override
  String get openErrorResendLine =>
      'No se puede abrir en este teléfono ahora. Pídele que lo envíe de nuevo.';

  @override
  String openErrorGoToName(String name) {
    return 'Ir a $name';
  }

  @override
  String get openErrorOk => 'Entendido';

  @override
  String get openFailed => 'No se pudo abrir. Inténtalo de nuevo.';

  @override
  String get shareTitleInvite => 'Compartir invitación';

  @override
  String get shareTitleReply => 'Compartir aceptación';

  @override
  String get shareTitleMessage => 'Compartir mensaje sellado';

  @override
  String get shareTitleFile => 'Compartir archivo sellado';

  @override
  String get shareLineInvite => 'De cualquier forma. Incluso en público.';

  @override
  String get shareLineReply => 'Como quieras.';

  @override
  String shareLineForName(String name) {
    return 'Solo $name puede abrirlo.';
  }

  @override
  String get shareLinePassword => 'Se necesita la contraseña.';

  @override
  String get shareSendLink => 'Enviar un enlace';

  @override
  String get shareSendLinkHint => 'Se abre en la app';

  @override
  String get shareShowQr => 'Mostrar un código QR';

  @override
  String get shareShowQrHint => 'La otra persona lo escanea';

  @override
  String get shareSendFile => 'Enviar como archivo';

  @override
  String get shareSendFileHint => 'Un archivo pequeño';

  @override
  String get shareCopyText => 'Copiar como texto';

  @override
  String get shareCopyTextHint => 'Sigue sellado en cualquier lugar';

  @override
  String get shareCopiedStaysLocked => 'Copiado. Sigue sellado.';

  @override
  String get qrLabelInvite => 'Tu invitación';

  @override
  String get qrLabelReply => 'Tu aceptación';

  @override
  String get qrLabelMessage => 'Mensaje sellado';

  @override
  String qrLetNameScan(String name) {
    return 'Deja que $name escanee esto.';
  }

  @override
  String get qrLetThemScan => 'Deja que la otra persona escanee esto.';

  @override
  String get qrSafeToShowAnyone =>
      'Es seguro mostrárselo a cualquiera. Solo su aceptación te conecta.';

  @override
  String get qrOnlyRightPerson => 'Muéstraselo solo a la persona indicada.';

  @override
  String get historyYouLockedMessage => 'Sellaste un mensaje';

  @override
  String get historyYouOpenedMessage => 'Abriste un mensaje';

  @override
  String historyYouLockedFile(String file) {
    return 'Sellaste $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Abriste $file';
  }

  @override
  String get historyTapToRead => 'toca para leer';

  @override
  String get historyTapToSee => 'toca para ver';

  @override
  String get fileCardLocked => 'Sellado';

  @override
  String get fileCardKeptInSafe => 'Se guarda sellado en Mi caja fuerte';

  @override
  String get lockedPreviewLabel => 'Versión sellada · es seguro enviarla';

  @override
  String get confirmCopied => 'Copiado';

  @override
  String get confirmHandedOver => 'Entregado';

  @override
  String get safetyGridLabel => 'Números de seguridad';

  @override
  String lockoutWaitLeft(String time) {
    return 'Espera $time';
  }

  @override
  String get settingsLookAndLanguage => 'Aspecto e idioma';

  @override
  String get settingsLook => 'Aspecto';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get lookLikeMyPhone => 'Como mi teléfono';

  @override
  String get lookLight => 'Claro';

  @override
  String get lookDark => 'Oscuro';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Pequeños personajes vigilan tu caja fuerte y tus candados. Solo por diversión.';

  @override
  String get fuzzzyCastOn =>
      'Fuzzzy Cast está activado. Tus guardianes están vigilando.';

  @override
  String get softSounds => 'Sonidos suaves';

  @override
  String get safeLockedTitle => 'Mi caja fuerte está bloqueada';

  @override
  String get safeLockButton => 'Bloquear Mi caja fuerte';

  @override
  String get safeOpensWithMaster => 'Se abre con tu contraseña maestra.';

  @override
  String get safeOpensWithOwn => 'Se abre con tu contraseña de la caja fuerte.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Abrir con Face ID',
        'touchId': 'Abrir con Touch ID',
        'fingerprint': 'Abrir con huella',
        'face': 'Abrir con desbloqueo facial',
        'other': 'Abrir con huella o rostro',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Usar contraseña maestra';

  @override
  String get safeUseSafePassword => 'Usar contraseña de la caja fuerte';

  @override
  String get safePasswordField => 'Contraseña de la caja fuerte';

  @override
  String get safeOpenButton => 'Abrir Mi caja fuerte';

  @override
  String get safeUseRecoveryKey => 'Usar clave de recuperación';

  @override
  String get safeWrongPassword => 'No es correcta. Inténtalo de nuevo.';

  @override
  String get safeTooManyTries => 'Demasiados intentos.';

  @override
  String get safeCouldNotOpen =>
      'No se pudo abrir Mi caja fuerte. Inténtalo de nuevo.';

  @override
  String get safeRecoveryTitle => 'Escribe tu clave de recuperación';

  @override
  String get safeRecoveryLine => 'Los espacios y las mayúsculas no importan.';

  @override
  String get safeRecoveryNoKey => '¿Sin clave? Entonces nada puede abrirla.';

  @override
  String get safeRecoveryNewPassword => 'Nueva contraseña de la caja fuerte';

  @override
  String get safeSearch => 'Buscar';

  @override
  String get safeAllGroups => 'Todos los grupos';

  @override
  String get safeNewGroup => 'Nuevo grupo';

  @override
  String get safeEmptyTitle => 'Aún no hay nada aquí';

  @override
  String get safeEmptyLine => 'Toca Añadir.';

  @override
  String get safeNothingFound => 'No se encontró nada';

  @override
  String get safeTryAnotherWord => 'Prueba con otra palabra.';

  @override
  String get safeLoadError =>
      'No se pudo cargar Mi caja fuerte. Bloquéala y ábrela de nuevo.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Se bloquea sola tras $minutes minutos sin usarla';
  }

  @override
  String get safeAdd => 'Añadir';

  @override
  String get safeAddTitle => 'Añadir a Mi caja fuerte';

  @override
  String get safeUsername => 'Usuario o correo';

  @override
  String get safeWebsite => 'Sitio web';

  @override
  String get safeNotes => 'Notas';

  @override
  String get safeShowPassword => 'Mostrar contraseña';

  @override
  String get safeHidePassword => 'Ocultar contraseña';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Copiado · se borra en $seconds s';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Las contraseñas copiadas se borran tras $seconds segundos.';
  }

  @override
  String get safeCleared => 'Borrado.';

  @override
  String get safeCopyOff => 'Copiar está desactivado en Ajustes.';

  @override
  String get safeGroup => 'Grupo';

  @override
  String get safeNoGroup => 'Sin grupo';

  @override
  String get safeMove => 'Mover';

  @override
  String get safeEdit => 'Editar';

  @override
  String safeMoreFor(String title) {
    return 'Más opciones para $title';
  }

  @override
  String get safeSaveTip => 'Guardar te da una copia normal. Luego es tuya.';

  @override
  String get safeMoveToGroup => 'Mover a un grupo';

  @override
  String safeDeleteTitle(String title) {
    return '¿Eliminar $title?';
  }

  @override
  String get safeDeleteLine =>
      'Sale de Mi caja fuerte para siempre. No se puede deshacer.';

  @override
  String get safeDeleted => 'Eliminado de Mi caja fuerte.';

  @override
  String safeMovedTo(String group) {
    return 'Movido a $group.';
  }

  @override
  String get safeMovedOut => 'Quitado de su grupo.';

  @override
  String get safeSaved => 'Guardado en Mi caja fuerte.';

  @override
  String get safeItemLoadFailed => 'No se pudo abrir esto. Inténtalo de nuevo.';

  @override
  String get safeSaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get safeGroupName => 'Nombre del grupo';

  @override
  String get safeGroupHint => 'p. ej., Familia';

  @override
  String get safeAddGroup => 'Añadir grupo';

  @override
  String get safeNewPasswordTitle => 'Nueva contraseña';

  @override
  String get safeNewNoteTitle => 'Nueva nota';

  @override
  String get safeNewFileTitle => 'Nuevo archivo';

  @override
  String get safeTitle => 'Título';

  @override
  String get safeTitleHintPassword => 'p. ej., App del banco';

  @override
  String get safeTitleHintNote => 'p. ej., Número de pasaporte';

  @override
  String get safeTitleHintFile => 'p. ej., Seguro del hogar';

  @override
  String get safeOptional => 'opcional';

  @override
  String get safeNoteHint => 'Lo que quieras guardar a salvo';

  @override
  String get safeChooseFile => 'Elegir un archivo';

  @override
  String get safeOriginalStays => 'Tu archivo original sigue donde está.';

  @override
  String get safeChangeFile => 'Cambiar';

  @override
  String get safeChooseFileFirst => 'Elige un archivo primero.';

  @override
  String get accessWelcomeLine => 'Séllalo. Solo esa persona puede abrirlo.';

  @override
  String get accessWelcomeTag => 'Sin cuentas · nada sale a internet';

  @override
  String get accessStart => 'Empezar';

  @override
  String get accessHowItWorks => 'Cómo funciona';

  @override
  String get accessHowAddPerson => 'Añade una persona';

  @override
  String get accessHowLockForThem => 'Sella para esa persona';

  @override
  String get accessHowTheyOpenOnce => 'Lo abre, una vez';

  @override
  String get accessWhyOnce => '¿Por qué una vez?';

  @override
  String get accessHowTip =>
      'Una contraseña maestra lo resguarda todo. La creas a continuación.';

  @override
  String get accessContinue => 'Continuar';

  @override
  String get accessStepPassword => 'Contraseña';

  @override
  String get accessMakeMasterPassword => 'Crea una contraseña maestra';

  @override
  String get accessTypeItAgain => 'Escríbela de nuevo';

  @override
  String get accessNoResetBold => 'No se puede restablecer.';

  @override
  String get accessNoResetLine =>
      'Si la pierdes junto con tu clave de recuperación, lo pierdes todo.';

  @override
  String get accessUnderstandNoAccess =>
      'Lo entiendo: sin contraseña y sin clave, no hay acceso.';

  @override
  String get accessPasswordsDontMatch => 'Aún no coinciden.';

  @override
  String get accessStrengthWeak => 'Débil';

  @override
  String get accessStrengthFair => 'Regular';

  @override
  String get accessStrengthGood => 'Buena';

  @override
  String get accessStrengthStrong => 'Fuerte';

  @override
  String get accessStrengthHintEmpty => 'Consejo: unas palabras al azar.';

  @override
  String get accessStrengthHintWeak => 'Hazla más larga.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Fácil de adivinar. Unas palabras al azar la hacen más fuerte. Aun así, puedes usarla.';

  @override
  String get accessStrengthHintFair => 'Añade unas palabras más.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Podría ser más fuerte. Añade unas palabras más. Aun así, puedes usarla.';

  @override
  String get accessStrengthHintGood => 'Difícil de adivinar.';

  @override
  String get accessStrengthHintStrong => 'Muy difícil de adivinar.';

  @override
  String accessStrengthLabel(String level) {
    return 'Fortaleza de la contraseña: $level';
  }

  @override
  String get accessShowPassword => 'Mostrar contraseña';

  @override
  String get accessHidePassword => 'Ocultar contraseña';

  @override
  String get accessYourRecoveryKey => 'Tu clave de recuperación';

  @override
  String get accessRecoverySpare =>
      'Tu llave de repuesto, por si olvidas la contraseña.';

  @override
  String get accessPrint => 'Imprimir';

  @override
  String get accessSaveAsFile => 'Guardar';

  @override
  String get accessSaved => 'Guardado';

  @override
  String get accessKeepOffPhone =>
      'Guárdala fuera de este teléfono. Quien la tenga puede abrirlo todo.';

  @override
  String get accessKeptItSafe => 'La tengo a salvo';

  @override
  String get accessSkipForNow => 'Omitir por ahora';

  @override
  String get accessSkipKeyTitle => '¿Omitir la clave de recuperación?';

  @override
  String get accessSkipKeyMessage =>
      'Sin ella, si olvidas tu contraseña se pierde todo. Puedes crear una más tarde en Ajustes.';

  @override
  String get accessSkipKeyKeep => 'Guardarla ahora';

  @override
  String get accessSkipKeyAnyway => 'Omitir de todos modos';

  @override
  String get accessPrintPreview => 'Vista previa de impresión';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · clave de recuperación';

  @override
  String get accessPrintLine1 =>
      'Abre Fuzzzy Ink y Mi caja fuerte si olvidas tu contraseña.';

  @override
  String get accessPrintLine2 =>
      'Quien tenga esta clave y tu teléfono puede abrirlo todo. Guárdala lejos de tu teléfono.';

  @override
  String get accessPrintLine3 =>
      'Si pierdes tu contraseña y esta clave, no se puede recuperar nada.';

  @override
  String accessPrintMade(String date) {
    return 'Creada el $date. Una nueva clave desde Ajustes anula esta.';
  }

  @override
  String get accessPrintHint =>
      'Se abre el menú de compartir de tu teléfono. Elige Imprimir allí, no Guardar en Fotos ni una app en la nube.';

  @override
  String get accessPrintHintIos =>
      'Elige una impresora. La clave va directamente a ella, sin guardar ninguna copia.';

  @override
  String get accessPrintHintMac =>
      'Se abre la ventana de impresión. Elige tu impresora, no Guardar como PDF.';

  @override
  String get accessPrintFailed =>
      'No se pudo crear la hoja de impresión. Prueba con Guardar.';

  @override
  String get accessStepQuickUnlock => 'Desbloqueo rápido';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': '¿Desbloquear con Face ID?',
        'touchId': '¿Desbloquear con Touch ID?',
        'fingerprint': '¿Desbloquear con tu huella?',
        'face': '¿Desbloquear con tu rostro?',
        'other': '¿Desbloquear con tu huella o rostro?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Tu contraseña también funciona siempre.';

  @override
  String get accessBioTip => 'Se bloquea sola tras 5 minutos fuera de la app';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Usar Face ID',
        'touchId': 'Usar Touch ID',
        'fingerprint': 'Usar huella',
        'face': 'Usar desbloqueo facial',
        'other': 'Usar huella o rostro',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Ahora no';

  @override
  String get accessReadyTitle => 'Todo listo';

  @override
  String get accessAddFirstPerson => 'Añadir a tu primera persona';

  @override
  String get accessLookAround => 'Echar un vistazo primero';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink está bloqueada';

  @override
  String get accessWrongPassword => 'No es correcta. Inténtalo de nuevo.';

  @override
  String get accessTooManyTries => 'Demasiados intentos.';

  @override
  String get accessForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get accessLinkWaiting =>
      'Hay un enlace esperando. Desbloquea para abrirlo.';

  @override
  String get accessFileWaiting =>
      'Hay un archivo esperando. Desbloquea para abrirlo.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'Face ID cambió, así que el desbloqueo rápido está desactivado. Actívalo de nuevo en Ajustes.',
        'touchId':
            'Touch ID cambió, así que el desbloqueo rápido está desactivado. Actívalo de nuevo en Ajustes.',
        'fingerprint':
            'Tus huellas cambiaron, así que el desbloqueo rápido está desactivado. Actívalo de nuevo en Ajustes.',
        'face':
            'Tu desbloqueo facial cambió, así que el desbloqueo rápido está desactivado. Actívalo de nuevo en Ajustes.',
        'other':
            'Tu huella o tu rostro cambiaron, así que el desbloqueo rápido está desactivado. Actívalo de nuevo en Ajustes.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Una actualización desactivó el desbloqueo rápido para hacerlo más seguro. Actívalo de nuevo en Ajustes.';

  @override
  String get accessRecoveryKeyHeader => 'Clave de recuperación';

  @override
  String get accessTypeRecoveryKey => 'Escribe tu clave de recuperación';

  @override
  String get accessSpacesDontMatter =>
      'Los espacios y las mayúsculas no importan.';

  @override
  String get accessNoKeyNothing => '¿Sin clave? Entonces nada puede abrirla.';

  @override
  String get accessKeyTooShort =>
      'Una clave de recuperación tiene 8 grupos de 4.';

  @override
  String get accessKeyDoesntMatch =>
      'Esa clave no coincide. Comprueba cada grupo.';

  @override
  String get accessNewMasterPassword => 'Nueva contraseña maestra';

  @override
  String get accessKeyAccepted => 'Clave aceptada.';

  @override
  String get accessSaveNewPassword => 'Guardar nueva contraseña';

  @override
  String get accessNewPasswordSaved => 'Nueva contraseña maestra guardada.';

  @override
  String get accessSettingsKeepingSafe => 'Mantener todo a salvo';

  @override
  String get accessChangeIt => 'Cambiarla';

  @override
  String get accessMakeNewOne => 'Crear una nueva';

  @override
  String get accessNoKeyYet => 'Aún ninguna';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Huella',
        'face': 'Desbloqueo facial',
        'other': 'Huella o rostro',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'No disponible en este dispositivo';

  @override
  String get accessLockTheApp => 'Bloquear la app';

  @override
  String accessLockAfter(String time) {
    return 'Después de $time';
  }

  @override
  String get accessLockNow => 'Bloquear ahora';

  @override
  String get accessLockAfterTitle => 'Bloquear la app después de';

  @override
  String get accessRightAway => 'De inmediato';

  @override
  String get accessOneMinute => '1 minuto';

  @override
  String get accessFiveMinutes => '5 minutos';

  @override
  String get accessFifteenMinutes => '15 minutos';

  @override
  String get accessOneHour => '1 hora';

  @override
  String get accessRecommended => 'recomendado';

  @override
  String get accessOpensWith => 'Se abre con';

  @override
  String get accessItsOwnPassword => 'Su propia contraseña';

  @override
  String get accessCopyPasswords => 'Copiar contraseñas';

  @override
  String get accessClearsAfter30 => 'Se borra después de 30 segundos';

  @override
  String get accessOff => 'Desactivado';

  @override
  String get accessSoftSoundsSoon => 'Llegará en una actualización';

  @override
  String get accessHelp => 'Ayuda';

  @override
  String get accessHowFuzzzyInkWorks => 'Cómo funciona Fuzzzy Ink';

  @override
  String get accessPrivacyTermsSupport => 'Privacidad, normas y ayuda';

  @override
  String get accessOpensYourBrowser => 'Abre tu navegador';

  @override
  String get accessBrowserTip =>
      'Abre tu navegador. La app en sí nunca se conecta a internet.';

  @override
  String get accessDeveloper => 'Desarrollador';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · versión $version (compilación $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Activar Face ID',
        'touchId': 'Activar Touch ID',
        'fingerprint': 'Activar huella',
        'face': 'Activar desbloqueo facial',
        'other': 'Activar huella o rostro',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Escribe tu contraseña maestra una vez.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID para Mi caja fuerte',
        'touchId': 'Touch ID para Mi caja fuerte',
        'fingerprint': 'Huella para Mi caja fuerte',
        'face': 'Desbloqueo facial para Mi caja fuerte',
        'other': 'Huella o rostro para Mi caja fuerte',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Escribe la contraseña propia de Mi caja fuerte una vez.';

  @override
  String get accessTurnOn => 'Activar';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID está activado.',
        'touchId': 'Touch ID está activado.',
        'fingerprint': 'La huella está activada.',
        'face': 'El desbloqueo facial está activado.',
        'other': 'La huella o el desbloqueo facial están activados.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Contraseña de Mi caja fuerte';

  @override
  String get accessChangeMasterPassword => 'Cambiar contraseña maestra';

  @override
  String get accessCurrentPassword => 'Contraseña actual';

  @override
  String get accessNewPassword => 'Nueva contraseña';

  @override
  String get accessRecoveryKeepsWorking =>
      'Tu clave de recuperación sigue funcionando.';

  @override
  String get accessChangePassword => 'Cambiar contraseña';

  @override
  String get accessMasterPasswordChanged => 'Contraseña maestra cambiada.';

  @override
  String get accessMakeNewKey => 'Crear una clave nueva';

  @override
  String get accessOldKeyStops => 'La clave anterior deja de funcionar.';

  @override
  String get accessSafePasswordToo =>
      'Mi caja fuerte tiene su propia contraseña. Escríbela también para que la nueva clave abra Mi caja fuerte.';

  @override
  String get accessYourNewKey => 'Tu nueva clave';

  @override
  String get accessNoPasswordNoKey => 'Sin contraseña ni clave no hay acceso.';

  @override
  String get accessNewKeyKept => 'Tu nueva clave de recuperación está lista.';

  @override
  String get accessSafeOpensWith => 'Mi caja fuerte se abre con';

  @override
  String get accessSimplestRecommended => 'Lo más sencillo. Recomendado.';

  @override
  String get accessOneMoreToRemember => 'Una más que recordar';

  @override
  String get accessSafePassword => 'Contraseña de la caja fuerte';

  @override
  String get accessSaveSafePassword => 'Guardar contraseña de la caja fuerte';

  @override
  String get accessSafeHasOwnPassword =>
      'Mi caja fuerte ahora tiene su propia contraseña.';

  @override
  String get accessSafeGetsNewKey =>
      'Luego tendrás una nueva clave de recuperación. Esta abre Mi caja fuerte y la clave anterior deja de funcionar.';

  @override
  String get accessUseMasterPassword => 'Usar contraseña maestra';

  @override
  String get accessSafeUsesMaster =>
      'Mi caja fuerte vuelve a abrirse con tu contraseña maestra.';

  @override
  String get accessSafeNotMadeYet =>
      'Mi caja fuerte aún no está creada. Ábrela una vez desde su pestaña.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Tu contraseña maestra, para confirmar';

  @override
  String get accessHowOnceTitle => 'Cada cosa se abre una vez';

  @override
  String get accessHowOnceBody =>
      'Al abrirla se gasta su clave. Una copia queda en tu historial.';

  @override
  String get accessHowHistoryTitle => 'El historial se queda en este teléfono';

  @override
  String get accessHowHistoryBody =>
      'Sellado con tu contraseña maestra. Un teléfono nuevo no puede leerlo. Guarda el historial de una persona como archivo para tener una copia.';

  @override
  String get accessHowOrderTitle => 'Abre las cosas en orden';

  @override
  String get accessHowOrderBody =>
      'Un mensaje muy antiguo puede ser demasiado viejo para abrirse. Entonces pídele que lo selle de nuevo.';

  @override
  String get accessHowCheckTitle => 'Comprobar a una persona';

  @override
  String get accessHowCheckBody =>
      'Las mismas imágenes en ambos teléfonos: nadie se metió en medio. “Comprobado” es tu propia nota.';

  @override
  String get accessHowLinksTitle => 'Enlaces';

  @override
  String get accessHowLinksBody =>
      'Lo que va después del # nunca llega a nuestro sitio web.';

  @override
  String get accessHowFilesTitle => 'Archivos que guardas';

  @override
  String get accessHowFilesBody =>
      'La app solo guarda archivos sellados. Una copia guardada queda a tu cuidado.';

  @override
  String get accessHowHoodTitle => 'Por dentro';

  @override
  String get accessHowHoodBody =>
      'Los mensajes usan el doble trinquete de Olm (vodozemac, con auditoría independiente): una clave nueva para cada mensaje. Los archivos se sellan por partes con XChaCha20-Poly1305. Las contraseñas pasan por Argon2id. Las claves viven en el núcleo nativo de la app y nunca se envían a ningún lugar.';

  @override
  String get accessMoreAboutEncryption => 'Más sobre el cifrado';

  @override
  String personMoreFor(String name) {
    return 'Más para $name';
  }

  @override
  String get personNotCheckedLead => 'Aún sin comprobar.';

  @override
  String get personNotCheckedAction => 'Comprobar imágenes.';

  @override
  String get historyFilterAll => 'Todo';

  @override
  String get historyFilterLocked => 'Sellado';

  @override
  String get historyFilterOpened => 'Abierto';

  @override
  String get historyToday => 'Hoy';

  @override
  String get historyYesterday => 'Ayer';

  @override
  String get historyEmpty => 'Aún no hay nada aquí.';

  @override
  String get historyEmptyLocked => 'Aún no hay nada sellado.';

  @override
  String get historyEmptyOpened => 'Aún no hay nada abierto.';

  @override
  String get historyStaysLocked =>
      'El historial se queda sellado en este teléfono.';

  @override
  String get historyLoadError => 'No se pudo cargar el historial.';

  @override
  String waitingCardTitle(String name) {
    return 'Esperando la aceptación de $name';
  }

  @override
  String get waitingShareInviteAgain => 'Compartir la invitación de nuevo';

  @override
  String get waitingGotReply => 'Ya tengo la aceptación';

  @override
  String get personMenuCheckNumbers => 'Comprobar imágenes';

  @override
  String get personMenuNotCheckedYet => 'Aún sin comprobar';

  @override
  String get personMenuSendReplyAgain => 'Enviar mi aceptación de nuevo';

  @override
  String get personMenuSaveHistory => 'Guardar historial como archivo';

  @override
  String get personMenuSaveHistoryHint => 'Sellado con contraseña';

  @override
  String personMenuRemove(String name) {
    return 'Eliminar a $name';
  }

  @override
  String removePersonTitle(String name) {
    return '¿Eliminar a $name?';
  }

  @override
  String get removePersonBody =>
      'Su historial y sus archivos se borran de este teléfono. No se puede deshacer.';

  @override
  String get removePersonConfirm => 'Quitar';

  @override
  String removePersonDone(String name) {
    return 'Se eliminó a $name.';
  }

  @override
  String removePersonFailed(String name) {
    return 'No se pudo eliminar a $name. Inténtalo de nuevo.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Guardar el historial de $name';
  }

  @override
  String get exportHistoryLine => 'Un archivo, sellado con esta contraseña.';

  @override
  String get exportHistoryPassword => 'Contraseña para el archivo';

  @override
  String get exportHistorySave => 'Guardar archivo';

  @override
  String get exportHistorySaved => 'Historial guardado como archivo.';

  @override
  String itemForName(String name) {
    return 'Para $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Sellaste esto · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Abierto $day · $time';
  }

  @override
  String get itemShareAgain => 'Compartir de nuevo';

  @override
  String get itemCopyLocked => 'Copiar sellado';

  @override
  String get itemOnlyLockedKept => 'Solo se guarda la copia sellada.';

  @override
  String get itemSave => 'Guardar';

  @override
  String get itemUnreadable =>
      'Este mensaje no se puede leer en este teléfono.';

  @override
  String get itemDone => 'Listo';

  @override
  String get inviteStepName => 'Nombre';

  @override
  String get inviteStepSend => 'Enviar';

  @override
  String get inviteWhoFor => '¿Para quién es?';

  @override
  String get inviteTheirName => 'Su nombre';

  @override
  String get inviteNameHint => 'p. ej., Tamar';

  @override
  String get inviteOnlyYouSee => 'Solo tú lo ves.';

  @override
  String get inviteMake => 'Crear la invitación';

  @override
  String get inviteNameTaken => 'Ya tienes a alguien con este nombre.';

  @override
  String get inviteMakeFailed =>
      'No se pudo crear la invitación. Inténtalo de nuevo.';

  @override
  String inviteSendTo(String name) {
    return 'Envíasela a $name';
  }

  @override
  String get inviteDoneForNow => 'Listo por ahora';

  @override
  String inviteGotNameReply(String name) {
    return 'Ya tengo la aceptación de $name';
  }

  @override
  String get inviteSharedLine => 'Se envió a tu menú de compartir.';

  @override
  String get inviteConnecting => 'Conectando…';

  @override
  String get inviteLoadFailed =>
      'No se pudo leer la invitación. Ciérrala y ábrela de nuevo.';

  @override
  String get replyOpenTitle => 'Abrir la aceptación';

  @override
  String get pasteItHint => 'Texto o enlace copiado';

  @override
  String get chooseFile => 'Elegir un archivo';

  @override
  String get chooseFileHint => 'El archivo que te enviaron';

  @override
  String get replyNothingToPaste =>
      'No hay nada para pegar. Copia primero la aceptación.';

  @override
  String get inviteNothingToPaste =>
      'No hay nada para pegar. Copia primero la invitación.';

  @override
  String get notAReply => 'Eso no es una aceptación. Comprueba lo que pegaste.';

  @override
  String get couldNotReadFile => 'No se pudo leer ese archivo.';

  @override
  String get replyNotConnected =>
      'Esa aceptación no te conectó. Pídela de nuevo.';

  @override
  String get gotStepOpen => 'Abrirla';

  @override
  String get gotStepReply => 'Aceptación';

  @override
  String get gotOpenTitle => 'Abrir la invitación';

  @override
  String get gotInviteGood => 'La invitación es válida.';

  @override
  String get gotInviteOlderApp =>
      'Esta invitación es de una versión anterior de Fuzzzy Ink. Solo puedes comprobar a esta persona con el número completo.';

  @override
  String get gotWhoSent => '¿Quién la envió?';

  @override
  String get gotAccept => 'Aceptar';

  @override
  String get gotOwnInviteTitle => 'Esa es tu propia invitación';

  @override
  String get gotOwnInviteLine => 'Envíasela a la otra persona.';

  @override
  String get gotAlreadyTitle => 'Ya te conectaste';

  @override
  String get gotAlreadyLine =>
      'Esta invitación ya está abierta en este teléfono.';

  @override
  String get gotDamagedTitle => 'No se puede abrir esto';

  @override
  String get gotDamagedLine =>
      'Puede estar incompleto o ser para otra persona. Pide que te lo envíen de nuevo.';

  @override
  String get gotAcceptFailed =>
      'No se pudo aceptar la invitación. Inténtalo de nuevo.';

  @override
  String replySendTo(String name) {
    return 'Envía tu aceptación a $name';
  }

  @override
  String get replySameWay => 'De la misma forma en que llegó la invitación.';

  @override
  String get replyCheckTip =>
      'Después, comprueba las imágenes con la otra persona.';

  @override
  String get stepInviteOpened => 'Invitación abierta';

  @override
  String get stepYouReply => 'Tú aceptas';

  @override
  String connectedWith(String name) {
    return 'Ya tienes conexión con $name';
  }

  @override
  String isItReally(String name) {
    return '¿De verdad es $name?';
  }

  @override
  String get checkTogether => 'Comprueba las imágenes con la otra persona.';

  @override
  String get checkNow => 'Comprobar';

  @override
  String get checkLater => 'Más tarde';

  @override
  String get twiceTitle => 'Puede que otra persona haya aceptado';

  @override
  String twiceLine(String name) {
    return 'Tu invitación para $name se aceptó dos veces.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'No selles nada para $name todavía.';
  }

  @override
  String get twiceNoteRest => 'Comprueba las imágenes primero.';

  @override
  String twiceRemove(String name) {
    return 'Eliminar a $name e invitar de nuevo';
  }

  @override
  String get safetyCompare => 'Compáralos en una llamada o lado a lado.';

  @override
  String get safetySame => 'Los mismos números';

  @override
  String get safetyDifferent => 'Números diferentes';

  @override
  String get safetyMarkNotChecked => 'Marcar como sin comprobar';

  @override
  String safetyCheckedBefore(String name) {
    return 'Ya comprobaste la conexión con $name antes.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return '$name ahora aparece como Sin comprobar.';
  }

  @override
  String get safetyLoadFailed =>
      'No se pudieron leer los números. Ciérralos y ábrelos de nuevo.';

  @override
  String get safetySaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get infoCheckPicturesTitle => '¿Por qué comprobar imágenes?';

  @override
  String get infoCheckPicturesLine2 =>
      'Las mismas imágenes en ambos teléfonos: nadie se metió en medio.';

  @override
  String get picturesCompare =>
      'En una llamada, di tus cuatro imágenes y escucha las de la otra persona.';

  @override
  String get picturesSame => 'Las mismas imágenes';

  @override
  String get picturesDifferent => 'Imágenes diferentes';

  @override
  String picturesWaiting(String name) {
    return 'Las imágenes aparecen después del primer mensaje de $name.';
  }

  @override
  String get picturesBothPhones =>
      'Solo coinciden si ambos teléfonos muestran cuatro imágenes.';

  @override
  String picturesWaitingSent(String name) {
    return '¿$name ya envió un mensaje?';
  }

  @override
  String get picturesHeldBackLead =>
      'Entonces las imágenes deberían estar aquí.';

  @override
  String get picturesHeldBackRest =>
      'Puede haber alguien en medio. Compara el número completo.';

  @override
  String get picturesFullNumberLink =>
      '¿Es muy privado? Compara el número completo.';

  @override
  String get picturesFullNumber => 'Comparar el número completo';

  @override
  String get picturesGridLabel => 'Imágenes de seguridad';

  @override
  String pictureLabel(int number, String name) {
    return 'Imagen $number: $name';
  }

  @override
  String get picturesNone =>
      'No hay imágenes para esta conexión. Compara los números en su lugar.';

  @override
  String get picturesMismatchTitle => 'Puede haber alguien en medio';

  @override
  String picturesMismatchLine(String name) {
    return 'Los mensajes de $name no coinciden con la invitación que aceptaste.';
  }

  @override
  String get picturesCompareAgain => 'Comparar de nuevo';

  @override
  String get picturesLoadFailed =>
      'No se pudieron cargar las imágenes. Ciérralas y ábrelas de nuevo.';

  @override
  String mismatchLead(String name) {
    return 'No le envíes nada a $name.';
  }

  @override
  String get mismatchRest =>
      'Puede haber alguien en medio. Elimina a esa persona y añádela de nuevo, mejor cara a cara.';

  @override
  String checkedTitle(String name) {
    return 'De verdad es $name';
  }

  @override
  String get incomingFileUnreadable =>
      'No se pudo leer ese archivo. Ábrelo de nuevo desde donde está.';

  @override
  String get protectionFromStart =>
      'Con protección cuántica desde el primer mensaje.';

  @override
  String get protectionOnLead => 'Con protección cuántica.';

  @override
  String get protectionOnRest => 'Los mensajes anteriores siguen como estaban.';

  @override
  String get protectionSendingLead =>
      'Tus mensajes tienen protección cuántica.';

  @override
  String protectionSendingRest(String name) {
    return 'Los de $name la tendrán en cuanto abra uno de los tuyos.';
  }

  @override
  String get protectionUpgradingLead =>
      'La protección cuántica se está activando.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Estará activa en cuanto envíes un mensaje y $name responda.';
  }

  @override
  String get protectionNotYetLead => 'Todavía sin protección cuántica.';

  @override
  String protectionNotYetRest(String name) {
    return 'Todo sigue funcionando. Se activa sola en cuanto $name tenga la versión más reciente de Fuzzzy Ink y cada persona envíe un mensaje.';
  }

  @override
  String get quantumCheckOfferLead => 'La protección cuántica está activa.';

  @override
  String get quantumCheckOfferAction =>
      'Compara el nuevo número para confirmarla.';

  @override
  String get quantumCheckOfferDismiss => 'Ahora no';

  @override
  String get safetyNumberV1 =>
      'Versión 1. Si el otro teléfono muestra la versión 3, que cada persona envíe un mensaje y luego compara de nuevo. Si no muestra ninguna versión, actualiza ambas apps primero.';

  @override
  String get safetyNumberV3FromStart =>
      'Versión 3. El otro teléfono también debe mostrar la versión 3. Si muestra la versión 1, no lo marques como comprobado: puede haber alguien en medio. Elimina a esa persona y añádela de nuevo.';

  @override
  String get safetyNumberV3Upgraded =>
      'Versión 3. Si el otro teléfono todavía muestra la versión 1, que cada persona envíe un mensaje y luego compara de nuevo. Márcalo como comprobado solo cuando ambos muestren la versión 3 y los mismos números.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Comprobaste la conexión con $name antes de que se activara la protección cuántica. Compara estos números una vez más para confirmarla.';
  }

  @override
  String picturesVersion(int version) {
    return 'Versión $version. Ambos teléfonos deben mostrar la misma versión.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Comprobaste la conexión con $name antes de que se activara la protección cuántica. Compara el número completo para confirmarla.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Sin protección cuántica';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'Los mensajes con $name ahora tienen protección cuántica, así que este no se abrió. Pídele a $name que lo selle de nuevo.';
  }

  @override
  String get fileUnprotected =>
      'Este archivo no tiene protección cuántica, así que no se abrió. Pídele que lo selle de nuevo.';

  @override
  String get gotInviteNotProtected =>
      'Esta invitación es de una versión anterior de Fuzzzy Ink. Empiezas sin protección cuántica; se activa sola en cuanto actualice la otra persona.';

  @override
  String get itemNotQuantumProtected => 'Sin protección cuántica';

  @override
  String get accessKeysMissing =>
      'Faltan las claves de Fuzzzy Ink en el almacenamiento seguro de claves de este dispositivo, pero tus chats o tu caja fuerte siguen aquí. No se borró nada. Inténtalo de nuevo o reinicia el dispositivo. Si las claves siguen faltando, no se puede abrir nada aquí y puedes elegir borrar todo y empezar de nuevo.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Usa al menos $count caracteres. Unas cuantas palabras al azar funcionan bien.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Más segura con $count o más caracteres. Unas cuantas palabras al azar funcionan bien. Aun así puedes usarla.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'El teléfono de $name muestra el nuevo número solo después de abrir uno de tus nuevos mensajes. Compara entonces; hasta entonces, comparar mostraría números diferentes.';
  }

  @override
  String get safetyProtectionUnknown =>
      'No se pudo leer cómo está protegido este chat, así que ahora no se puede marcar como comprobado. Regresa y abre esta pantalla de nuevo.';

  @override
  String get replyDowngraded =>
      'Esta aceptación no es del tipo protegido que pidió tu invitación. Puede haber alguien en medio. No la uses; crea una nueva invitación, mejor en persona.';

  @override
  String get openErrorDowngradedTitle =>
      'No es la aceptación protegida que pidió tu invitación';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Puede haber alguien en medio. No la uses. Si tienes dudas sobre $name, compara los números, mejor en persona.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Puede que sea demasiado antiguo, que ya se haya abierto en este teléfono o que sea para otra persona.';

  @override
  String get historyNotSavedYet =>
      'No se pudo añadir al historial ahora mismo. Está a salvo y se añadirá la próxima vez que desbloquees la app.';

  @override
  String get openErrorKeptTitle => 'Todavía sin abrir';

  @override
  String get fileKeptInHistory =>
      'Está a salvo. Ábrelo desde el historial de esa persona.';

  @override
  String get eraseFailed =>
      'No se pudo borrar todo. Para empezar de nuevo, borra el almacenamiento de Fuzzzy Ink en los ajustes del dispositivo, o elimina la app e instálala de nuevo.';

  @override
  String get lockTextTooLong =>
      'Este texto es demasiado largo para sellarlo como mensaje. Acórtalo, o guárdalo como archivo y sella el archivo.';

  @override
  String get openErrorTooLongLine =>
      'Este texto es más largo de lo que puede ser un mensaje sellado. Si copiaste más que el mensaje, copia solo el mensaje. Si de verdad es un solo mensaje largo, pídele a quien lo envió que guarde el texto como archivo y selle ese archivo.';

  @override
  String get historyTooLargeToKeep =>
      'Este mensaje era demasiado grande para guardarlo en el historial.';

  @override
  String dropForName(String name) {
    return 'Para sellar para $name, o para abrir.';
  }

  @override
  String get dropUnreadable =>
      'No se pudo leer lo que soltaste. Guárdalo primero en esta computadora y luego suéltalo aquí.';

  @override
  String get filesTitle => 'Tus archivos';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos para sellar',
      one: '1 archivo para sellar',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos para abrir',
      one: '1 archivo para abrir',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'No se pueden usar';

  @override
  String get filesNotOpened => 'Sin abrir';

  @override
  String get filesNotLocked => 'Sin sellar';

  @override
  String get filesAdd => 'Añadir archivos';

  @override
  String filesRemove(String file) {
    return 'Quitar $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos ya estaban en la lista.',
      one: '1 archivo ya estaba en la lista.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Sella o abre los otros archivos primero, o quítalos.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Podrás sellar para $name cuando se complete la conexión.';
  }

  @override
  String fileFromOther(String name) {
    return 'De $name, así que va al historial de $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Un mensaje de $name';
  }

  @override
  String get fileInvite => 'Una invitación';

  @override
  String fileReplyFor(String name) {
    return 'Una aceptación de tu invitación para $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Hay dos aceptaciones distintas de tu invitación para $name, así que puede que otra persona la haya aceptado. Pregúntale a $name cuál es la suya y quita la otra.';
  }

  @override
  String get fileIsFolder =>
      'Es una carpeta. Añade los archivos que hay dentro.';

  @override
  String get fileMissing =>
      'Ya no está ahí. Puede que se haya movido o eliminado.';

  @override
  String get fileOnlyNamedLocked =>
      'Termina en .fuzz, pero Fuzzzy Ink no lo selló.';

  @override
  String get fileStopped => 'Se detuvo antes de abrirse.';

  @override
  String get fileNotLocked => 'No se pudo sellar este. Inténtalo de nuevo.';

  @override
  String get fileRead => 'Leer';

  @override
  String fileOpenNamed(String file) {
    return 'Abrir $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Guardar $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Archivo $position de $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estos $count archivos son para Abrir, no para Sellar',
      one: 'Este archivo es para Abrir, no para Sellar',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Sellar de todos modos';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos sellados para $name',
      one: '1 archivo sellado para $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos sellados con contraseña',
      one: '1 archivo sellado con contraseña',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'No se selló nada';

  @override
  String lockedOpenTogether(String name) {
    return 'Pídele a $name que los abra todos juntos, o los más antiguos primero. Quien abra primero los más nuevos ya no podrá abrir los más antiguos.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartir $count archivos sellados',
      one: 'Compartir 1 archivo sellado',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Enviar como archivos';

  @override
  String get shareSendFilesHint => 'Todos juntos';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos necesitan una contraseña',
      one: '1 archivo necesita su contraseña',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Con esa se abrieron algunos. $count archivos necesitan otra contraseña.',
      one: 'Con esa se abrieron los demás. 1 archivo necesita otra contraseña.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Aún sin abrir. Primero hay que abrir uno más antiguo de $name.';
  }

  @override
  String get openOlderTitle => 'Falta algo más antiguo';

  @override
  String openOlderMissing(String name) {
    return 'Hay cosas más antiguas de $name que no están aquí. Si te envió más, ábrelo primero: después de esto, puede que ya no se abra.';
  }

  @override
  String get openAnyway => 'Abrir de todos modos';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Algunos archivos tenían el mismo nombre, así que $count no llegaron. Elígelos de nuevo, uno por uno.',
      one:
          'Dos archivos tenían el mismo nombre, así que solo llegó uno. Elige el otro de nuevo.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La app se bloqueó antes de terminar con $count archivos. Elígelos de nuevo.',
      one:
          'La app se bloqueó antes de terminar con 1 archivo. Elígelo de nuevo.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Ahora envíalos.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Solo $name puede abrirlos, cada uno una vez.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Solo $name puede abrirlos.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Sellando para $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Abriendo archivos de $name';
  }

  @override
  String get queueLockingWithPassword => 'Sellando con contraseña';

  @override
  String get queueOpeningWithPassword => 'Abriendo con contraseña';

  @override
  String queueLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restantes',
      one: '1 restante',
    );
    return '$_temp0';
  }

  @override
  String get queueWaiting => 'En espera';

  @override
  String get queueGoesOn =>
      'Puedes salir de esta pantalla. Los archivos siguen en proceso.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos sellados',
      one: '1 archivo sellado',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos abiertos',
      one: '1 archivo abierto',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin completar',
      one: '1 sin completar',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Quitar estos resultados';

  @override
  String get queueStoppedBeforeLock => 'Detenido antes de sellarlo.';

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
