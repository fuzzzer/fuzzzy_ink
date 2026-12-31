// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fuzzzy_ink_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class FuzzzyInkLocalizationsPt extends FuzzzyInkLocalizations {
  FuzzzyInkLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get fuzzzyInk => 'Fuzzzy Ink';

  @override
  String get back => 'Voltar';

  @override
  String get failedToCreateChat =>
      'Não foi possível adicionar a pessoa. Tente de novo.';

  @override
  String get failedToReadAcceptance => 'Não foi possível ler o aceite.';

  @override
  String get deleteChat => 'Remover pessoa';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Apagar';

  @override
  String get copiedToTheClipboard => 'Copiado para a área de transferência.';

  @override
  String get copy => 'Copiar';

  @override
  String get share => 'Compartilhar';

  @override
  String areYouSureYouWantToDeleteChatWith(Object personName) {
    return 'Remover $personName?';
  }

  @override
  String get failedToGetAcceptance => 'Não foi possível obter o aceite.';

  @override
  String get errorPickingFiles => 'Erro ao escolher arquivos.';

  @override
  String get loading => 'Carregando';

  @override
  String get failedToProcessFiles => 'Falha ao processar arquivos';

  @override
  String get chatWithIndicatedNameAlreadyExists =>
      'Você já tem alguém com esse nome.';

  @override
  String get open => 'Abrir';

  @override
  String get dropFilesHere => 'Solte os arquivos aqui';

  @override
  String get basicEncryption => 'Criptografia básica';

  @override
  String get customKey => 'Chave personalizada';

  @override
  String get enterYourSecretKey => 'Digite sua chave secreta';

  @override
  String get textToEncryptDecrypt =>
      'Texto para criptografar ou descriptografar';

  @override
  String get encryptText => 'Criptografar texto';

  @override
  String get decryptText => 'Descriptografar texto';

  @override
  String get result => 'Resultado';

  @override
  String get processSelectedFiles => 'Processar arquivos selecionados';

  @override
  String get pleaseEnterAKey => 'Digite uma chave';

  @override
  String get pleaseSelectFilesToProcess => 'Selecione arquivos para processar';

  @override
  String get anUnknownErrorOccurred => 'Ocorreu um erro desconhecido';

  @override
  String get textAndKeyCannotBeEmpty =>
      'O texto e a chave não podem ficar vazios';

  @override
  String get encryptionFailed => 'Falha ao criptografar';

  @override
  String get encryptedTextAndKeyCannotBeEmpty =>
      'O texto criptografado e a chave não podem ficar vazios';

  @override
  String get decryptionFailedCheckYourKeyOrEncryptedText =>
      'Falha ao descriptografar. Confira sua chave ou o texto criptografado.';

  @override
  String get next => 'Avançar';

  @override
  String get settings => 'Ajustes';

  @override
  String get invalidLink => 'Este link é inválido ou está corrompido.';

  @override
  String get alreadyConnected => 'Vocês já estão conectados!';

  @override
  String get cantAcceptOwnInvitation =>
      'Você não pode aceitar seu próprio convite.';

  @override
  String get chatNotFoundForAcceptance =>
      'Este aceite não corresponde a nenhum convite que você enviou.';

  @override
  String get failedToProcessAcceptance =>
      'Não foi possível ler este link de aceite.';

  @override
  String get vaultUntitled => 'Sem título';

  @override
  String get vaultSave => 'Salvar';

  @override
  String get vaultPasswords => 'Senhas';

  @override
  String get vaultNotes => 'Notas';

  @override
  String get vaultFiles => 'Arquivos';

  @override
  String get vaultFileLabel => 'Arquivo';

  @override
  String get vaultAll => 'Tudo';

  @override
  String get vaultPasswordLabel => 'Senha';

  @override
  String get vaultNoteLabel => 'Nota';

  @override
  String get vaultIncorrectPassword => 'Senha incorreta';

  @override
  String get vaultForgotPassword =>
      'Esqueceu a senha? Seus dados estão criptografados e não podem ser recuperados.';

  @override
  String get unknownError => 'Erro desconhecido';

  @override
  String get keyStrengthWeak => 'Fraca (curta demais)';

  @override
  String get keyStrengthModerate =>
      'Moderada (tente adicionar números ou letras)';

  @override
  String get keyStrengthStrong => 'Forte';

  @override
  String get keyStrengthGood => 'Boa';

  @override
  String processingFile(Object fileName, Object progress) {
    return 'Processando: $fileName -> $progress%';
  }

  @override
  String get processingFailed => 'Falha no processamento';

  @override
  String get chatUnlockTitle => 'Desbloquear Fuzzzy Ink';

  @override
  String get chatAuthIncorrectPassword => 'Senha incorreta';

  @override
  String get chatAuthUnlock => 'Desbloquear';

  @override
  String get chatAuthResecuringKeys => 'Protegendo suas chaves de novo…';

  @override
  String get benchmarkFileEncryption =>
      'Testar desempenho ao trancar arquivos (dev)';

  @override
  String get benchmarkFileEncryptionDescription =>
      'Tranca e abre um arquivo de teste de 64 MiB e mostra os MB/s';

  @override
  String get benchmarkResult => 'Resultado do teste';

  @override
  String benchmarkResultSummary(Object encrypt, Object decrypt, Object sizeMiB,
      Object encryptKdf, Object decryptKdf, Object device, Object buildMode) {
    return 'Criptografar: $encrypt MB/s · Descriptografar: $decrypt MB/s ($sizeMiB MiB)\nArgon2id: $encryptKdf s / $decryptKdf s (fora dos MB/s)\n$device · build $buildMode';
  }

  @override
  String get close => 'Fechar';

  @override
  String get chatAuthPasswordTooWeak =>
      'A senha é fraca demais. Use uma mais longa com letras, números e símbolos.';

  @override
  String get accessPasswordFirst => 'Digite uma senha primeiro.';

  @override
  String get biometricNotStrongEnough =>
      'A impressão digital ou o desbloqueio facial neste aparelho não são fortes o bastante para proteger sua senha. Continue desbloqueando com sua senha.';

  @override
  String get biometricNotTurnedOn => 'O desbloqueio rápido não foi ativado.';

  @override
  String get vaultBiometricInvalidated =>
      'Sua impressão digital ou seu rosto mudou, então o desbloqueio rápido foi desativado. Ative de novo em Ajustes.';

  @override
  String get invitationAlreadyUsed => 'Este convite já foi usado.';

  @override
  String get invalidInvitation =>
      'Este convite não é válido ou está danificado.';

  @override
  String get invalidAcceptance =>
      'Este aceite não é válido ou está danificado.';

  @override
  String get wrongChatBlob => 'Isso pertence a outra pessoa.';

  @override
  String get corruptBlob => 'Esta não é uma mensagem trancada válida.';

  @override
  String get safetyNumberTitle => 'Número de segurança';

  @override
  String safetyNumberVersion(int version) {
    return 'Versão $version. Se a outra pessoa vir outra versão, ou nenhuma, atualize os dois apps antes de comparar.';
  }

  @override
  String get wrongPasswordFile =>
      'Senha errada: este arquivo não abre com ela.';

  @override
  String get fileStillArriving =>
      'Este arquivo ainda está sendo gravado. Espere até ele chegar por completo e tente de novo.';

  @override
  String get fileCannotBeOpenedAskToResend =>
      'Não é possível abrir este arquivo; peça para quem enviou mandar de novo.';

  @override
  String get basicsWrongPassword =>
      'Chave incorreta: este texto não abre com ela.';

  @override
  String get forwardSecrecyTitle => 'Abre uma vez, neste aparelho';

  @override
  String get forwardSecrecyNotice =>
      'Cada mensagem trancada pode ser aberta uma vez, apenas neste aparelho. Seu histórico fica no app: exporte um arquivo para fazer backup. Um aparelho novo não consegue ler mensagens antigas.';

  @override
  String get aboutEncryptionTitle => 'Sobre a criptografia';

  @override
  String get aboutEncryptionHistoryTitle => 'Seu histórico neste aparelho';

  @override
  String get aboutEncryptionBodyHistory =>
      'Todo texto que você tranca ou abre fica guardado no app, selado por pessoa com uma chave que só este aparelho tem. Sua senha principal protege todas as chaves: se você não tiver nem ela nem sua chave de recuperação, nada guardado aqui pode ser aberto. O Meu cofre abre com a senha principal ou com uma senha própria; definir uma senha própria para ele também cria uma nova chave e uma nova chave de recuperação. Os arquivos ficam guardados do mesmo jeito: o app guarda apenas o arquivo selado e o desbloqueia no momento em que você abre, salva ou compartilha. Um arquivo que você salva ou compartilha é seu: ele sai do app como um arquivo comum, então proteja esse arquivo como qualquer outro. O app se bloqueia sozinho depois do tempo de inatividade que você escolher e quando fica em segundo plano por um tempo. Se você ativar a impressão digital ou o desbloqueio facial, sua senha fica armazenada neste aparelho para que sua impressão digital ou seu rosto possam liberá-la.';

  @override
  String get aboutEncryptionWindowTitle => 'Abrir em ordem';

  @override
  String get aboutEncryptionBodyWindow =>
      'O app guarda chaves para mensagens puladas, mas não sem limite. Uma mensagem que esteja mais de 63 mensagens atrás da mais recente que você já abriu dessa pessoa não pode mais ser aberta (o app diz que é antiga demais), e no máximo 40 mensagens puladas são guardadas de cada vez. Você também não pode abrir as mensagens que enviou; é por isso que o app guarda o que você enviou.';

  @override
  String get aboutEncryptionLinksTitle => 'Links de mensagem';

  @override
  String get aboutEncryptionBodyLinks =>
      'Um link carrega apenas a mensagem trancada, depois do #, a parte que um navegador nunca envia para nenhum servidor. Um link nunca abre nada sozinho: o app mostra de quem é e só abre quando você toca em Abrir. Um link de aceite só conecta vocês quando você toca em Conectar.';

  @override
  String get aboutEncryptionErrorsTitle => 'O que os erros significam';

  @override
  String get aboutEncryptionBodyErrors =>
      '“Já aberta”: esta mensagem já foi aberta neste aparelho antes, ou a chave de uso único dela não existe mais (mais de 40 mensagens antes dela foram puladas, ou a conversa avançou várias rodadas desde então), então ela nunca poderá ser lida aqui. “Não é uma mensagem trancada válida”: ela está danificada, incompleta ou pertence a outra pessoa; o app não consegue diferenciar esses casos. “Antiga demais”: ela está mais de 63 mensagens atrás da mais recente que você já abriu dessa pessoa. “Chave incorreta” / “Senha errada” (Básico): a chave ou a senha não corresponde, ou o texto ou arquivo está danificado; o app também não consegue diferenciar esses casos. Para arquivos, um recebimento que falha ou é cancelado depois de começar já usou a chave de uso único do arquivo: peça para quem enviou mandar o arquivo de novo.';

  @override
  String get aboutEncryptionBodySafetyNumber =>
      'Cada pessoa com quem você se conecta tem quatro figuras de segurança e um número de segurança de 60 dígitos, ambos calculados a partir das chaves de identidade dos dois aparelhos. Falem as figuras em uma ligação ou comparem o número por voz ou pessoalmente: se forem iguais, ninguém ficou no meio quando vocês se conectaram. Quem aceitou o convite vê as figuras depois da primeira mensagem de quem enviou. “Conferido” é uma anotação sua de que você fez isso: o app não pode conferir por você.';

  @override
  String get aboutEncryptionUnderTheHoodTitle => 'Por dentro';

  @override
  String get aboutEncryptionBodyUnderTheHood =>
      'As mensagens usam o double ratchet do Olm (vodozemac, auditado de forma independente): uma chave nova por mensagem, que é o que faz uma mensagem trancada ser de uso único. Arquivos são trancados com XChaCha20-Poly1305 em blocos; um arquivo danificado é recusado e nada fica no disco. Senhas passam pelo Argon2id. Suas chaves secretas ficam no núcleo nativo do app e nunca são enviadas para lugar nenhum. Não há versão web: o núcleo é código nativo.';

  @override
  String get alreadyReceived =>
      'Este arquivo já foi recebido neste aparelho: não pode ser aberto uma segunda vez.';

  @override
  String get fileTooOld =>
      'Este arquivo é antigo demais para abrir: muitas mensagens mais novas foram abertas antes.';

  @override
  String get fileCorrupt =>
      'Este não é um arquivo trancado válido: está danificado, incompleto ou é de outra pessoa.';

  @override
  String get fileCancelled =>
      'O recebimento foi cancelado: este arquivo não pode mais ser aberto neste aparelho; peça para quem enviou mandar de novo.';

  @override
  String get exportChatArchiveFailed =>
      'Não foi possível salvar o histórico como arquivo.';

  @override
  String get exportChatArchiveNothingToExport =>
      'Ainda não há histórico para salvar.';

  @override
  String get exportChatArchiveStoreLocked =>
      'Desbloqueie o Fuzzzy Ink primeiro: seu histórico não pode ser lido enquanto o app estiver bloqueado.';

  @override
  String get couldNotOpenFile => 'Não foi possível abrir o arquivo.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get termsOfUse => 'Termos de uso';

  @override
  String get support => 'Suporte';

  @override
  String get dataDeletion => 'Exclusão dos seus dados';

  @override
  String get couldNotOpenLink => 'Não foi possível abrir o link.';

  @override
  String get biometricUnlockChats =>
      'Confirme que é você para desbloquear o Fuzzzy Ink';

  @override
  String get biometricUnlockVault =>
      'Confirme que é você para abrir o Meu cofre';

  @override
  String get biometricUnlockVaultTitle => 'Abrir o Meu cofre';

  @override
  String get biometricSavePassword =>
      'Confirme que é você para ativar o desbloqueio rápido';

  @override
  String get vaultMoveUnfinishedTitle => 'O Meu cofre não foi movido';

  @override
  String get vaultMoveUnfinishedMessage =>
      'Não foi possível mover o Meu cofre para seu local protegido no app. Nada foi apagado. Feche e reabra o app para tentar de novo.';

  @override
  String get copyRefused => 'Só é possível copiar texto trancado.';

  @override
  String get vaultCopyPassword => 'Copiar senha';

  @override
  String get saveFile => 'Salvar';

  @override
  String get fileSaved => 'Salvo.';

  @override
  String get couldNotSaveFile => 'Não foi possível salvar o arquivo.';

  @override
  String get unfuzzingFile => 'Abrindo…';

  @override
  String get fileNoPreview =>
      'Este arquivo não pode ser mostrado no app. Salve para abrir com outro app.';

  @override
  String get basicsFuzzedFilesTitle => 'Arquivos trancados guardados no app';

  @override
  String get masterPassword => 'Senha principal';

  @override
  String get masterPasswordPreviousData =>
      'Esta versão usa uma senha principal. Pessoas, histórico e Meu cofre da versão de teste anterior não podem ser abertos com ela, por isso serão removidos. Os arquivos que você salvou continuam onde estão.';

  @override
  String get accessSetupInterrupted =>
      'A configuração não terminou da última vez. Uma chave de recuperação que você tenha visto daquela vez não vai funcionar. Você vai receber uma nova.';

  @override
  String get masterPasswordFailed =>
      'Não foi possível criar suas chaves. Tente de novo.';

  @override
  String get recoveryKeyTitle => 'Chave de recuperação';

  @override
  String get recoveryKeySaveFailed => 'A chave de recuperação não foi salva.';

  @override
  String recoveryKeyFileText(String key) {
    return 'Chave de recuperação do Fuzzzy Ink\n\n$key\n\nSe você esquecer sua senha principal, esta chave permite definir uma nova. Guarde em um lugar seguro, longe do aparelho. Sem a sua senha ou esta chave de recuperação, ninguém, nem mesmo nós, pode recuperar seus dados.\n';
  }

  @override
  String get recoveryKeyField => 'Chave de recuperação';

  @override
  String get recoveryKeyTypo =>
      'Esta chave de recuperação tem um erro de digitação. Confira cada grupo de quatro.';

  @override
  String get recoveryKeyWrong => 'Esta chave de recuperação não abre este app.';

  @override
  String get chatUnlockErase => 'Apagar tudo e começar de novo';

  @override
  String get eraseTitle => 'Apagar tudo?';

  @override
  String get eraseMessage =>
      'Suas pessoas, histórico, Meu cofre e ajustes serão apagados deste aparelho para sempre. Não dá para desfazer. Os arquivos que você salvou continuam onde estão.';

  @override
  String get eraseConfirm => 'Apagar tudo';

  @override
  String get storageUnavailable =>
      'O Fuzzzy Ink não consegue ler o armazenamento seguro de chaves deste aparelho, por isso continua bloqueado. Tente de novo; se continuar acontecendo, reinicie o aparelho.';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get appLockNow => 'Bloquear o Fuzzzy Ink';

  @override
  String get autoLockSaveFailed => 'O ajuste não foi salvo.';

  @override
  String get vaultRecoveryUseMasterPassword =>
      'Abrir o Meu cofre com minha senha principal';

  @override
  String get vaultRecoverySubmit => 'Abrir o Meu cofre';

  @override
  String get tabHome => 'Início';

  @override
  String get tabMySafe => 'Meu cofre';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get homeLockTitle => 'Trancar';

  @override
  String get homeLockSubtitle => 'Para uma pessoa';

  @override
  String get homeOpenTitle => 'Abrir';

  @override
  String get homeOpenSubtitle => 'O que você recebeu';

  @override
  String get homePeople => 'Pessoas';

  @override
  String homePeopleCount(int count) {
    return 'Pessoas · $count';
  }

  @override
  String get homeAdd => 'Adicionar';

  @override
  String get homeAddPerson => 'Adicionar uma pessoa';

  @override
  String get homeNoOneYet => 'Ninguém ainda';

  @override
  String get homeLoadError =>
      'Não foi possível carregar suas pessoas. Feche e abra o app de novo.';

  @override
  String get stepYouSendInvite => 'Você envia um convite';

  @override
  String get stepTheyReply => 'A pessoa aceita';

  @override
  String get stepInviteSent => 'Convite enviado';

  @override
  String stepNameReplies(String name) {
    return '$name aceita';
  }

  @override
  String get stepLockForEachOther => 'Trancar um para o outro';

  @override
  String stepsProgress(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String stepsProgressWithLabel(int step, int total, String label) {
    return 'Passo $step de $total · $label';
  }

  @override
  String stepDone(String step) {
    return 'Pronto: $step';
  }

  @override
  String stepNext(String step) {
    return 'Próximo: $step';
  }

  @override
  String get addSendInvite => 'Enviar um convite';

  @override
  String get addYouStart => 'Você começa';

  @override
  String get addGotInvite => 'Recebi um convite';

  @override
  String get addTheyStarted => 'A outra pessoa começou';

  @override
  String get chipWaitingForReply => 'Aguardando aceite';

  @override
  String get chipChecked => 'Conferido';

  @override
  String get chipNotChecked => 'Não conferido';

  @override
  String get personRowWaitingLine =>
      'Depois vocês podem trancar um para o outro';

  @override
  String waitNoteReply(String name) {
    return 'Assim que $name aceitar, vocês podem trancar mensagens um para o outro.';
  }

  @override
  String get waitNoteAnyWay =>
      'Envie o convite como quiser, até em público. Ele continua seguro.';

  @override
  String get linkWhy => 'Por quê?';

  @override
  String get linkHow => 'Como?';

  @override
  String get linkMore => 'Mais';

  @override
  String get linkOpensExplanation => 'Abre uma explicação';

  @override
  String get gotIt => 'Entendi';

  @override
  String get infoNoResetTitle => 'Por que não dá para redefinir?';

  @override
  String get infoNoResetLine1 => 'Sua senha nunca sai deste celular.';

  @override
  String get infoNoResetLine2 =>
      'Não podemos ver sua senha, por isso ninguém pode redefinir.';

  @override
  String get infoNoResetLine3 =>
      'Sua chave de recuperação é a única chave reserva.';

  @override
  String get infoRecoveryKeyTitle => 'Sua chave de recuperação';

  @override
  String get infoRecoveryKeyLine1 =>
      'Sua chave reserva se você esquecer a senha.';

  @override
  String get infoRecoveryKeyLine2 =>
      'Ela abre o Fuzzzy Ink e o Meu cofre também.';

  @override
  String get infoRecoveryKeyLine3 =>
      'Imprima ou salve fora deste celular. Qualquer pessoa com ela e seu celular pode abrir tudo.';

  @override
  String get infoOpensOnceTitle => 'Por que só uma vez?';

  @override
  String get infoOpensOnceLine1 => 'Cada item trancado tem sua própria chave.';

  @override
  String get infoOpensOnceLine2 =>
      'Abrir consome a chave, em qualquer celular.';

  @override
  String get infoOpensOnceLine3 => 'Uma cópia fica no seu histórico, trancada.';

  @override
  String get infoSafeAnywhereTitle => 'Seguro para enviar por qualquer meio';

  @override
  String get infoSafeAnywhereLine1 => 'Um convite não pode abrir nada.';

  @override
  String get infoSafeAnywhereLine2 =>
      'Só o aceite da outra pessoa conecta vocês.';

  @override
  String get infoSafeAnywhereLine3 =>
      'Depois vocês conferem as figuras juntos para ter certeza de que é a pessoa certa.';

  @override
  String get infoCheckNumbersTitle => 'Por que conferir os números?';

  @override
  String get infoCheckNumbersLine1 =>
      'Qualquer pessoa que viu seu convite poderia aceitar.';

  @override
  String get infoCheckNumbersLine2 =>
      'Números iguais nos dois celulares: ninguém ficou entre vocês.';

  @override
  String get infoFilesTitle => 'Para onde vão os arquivos?';

  @override
  String get infoFilesLine1 => 'O Fuzzzy Ink guarda só a cópia trancada.';

  @override
  String get infoFilesLine2 => 'Abrir mostra o arquivo aqui. Nada é salvo.';

  @override
  String get infoFilesLine3 =>
      'Salvar cria uma cópia normal para você. A partir daí, cabe a você protegê-la.';

  @override
  String get infoNoCopyingTitle => 'Por que não dá para copiar?';

  @override
  String get infoNoCopyingLine1 => 'O que você abre fica dentro do Fuzzzy Ink.';

  @override
  String get infoNoCopyingLine2 =>
      'Só dá para copiar texto trancado. Ele é seguro em qualquer lugar.';

  @override
  String get infoPasswordLockingTitle => 'Trancar com senha';

  @override
  String get infoPasswordLockingLine1 =>
      'Qualquer pessoa com a senha pode abrir.';

  @override
  String get infoPasswordLockingLine2 =>
      'Fale a senha. Nunca envie junto com o conteúdo trancado.';

  @override
  String get infoSafePasswordTitle => 'Senha própria do Meu cofre';

  @override
  String get infoSafePasswordLine1 => 'Mais uma senha para lembrar.';

  @override
  String get infoSafePasswordLine2 =>
      'Esqueceu? Sua chave de recuperação também abre o Meu cofre.';

  @override
  String get tagNoCopyNoScreenshots => 'Sem copiar · sem captura de tela';

  @override
  String get tagNoCopy => 'Sem copiar';

  @override
  String get lockWhoTitle => 'Para quem é?';

  @override
  String get lockWithPassword => 'Trancar com senha';

  @override
  String get lockNoInviteNeeded => 'Não precisa de convite';

  @override
  String get lockAddPersonFirst => 'Adicione uma pessoa primeiro';

  @override
  String get orDivider => 'ou';

  @override
  String get openWhatYouGot => 'Abrir o que você recebeu';

  @override
  String get openPasteIt => 'Colar';

  @override
  String get openPasteItHint => 'Texto trancado, convite ou aceite';

  @override
  String get openLinksTip =>
      'Links e códigos QR vêm para cá. Nada abre até você tocar em Abrir.';

  @override
  String get openNothingToPaste =>
      'Nada para colar. Copie o texto trancado primeiro.';

  @override
  String get openLockedWithPassword => 'Trancado com senha';

  @override
  String get lockStepWho => 'Quem';

  @override
  String get lockStepWhat => 'O quê';

  @override
  String lockForName(String name) {
    return 'Trancar para $name';
  }

  @override
  String get lockKindMessage => 'Mensagem';

  @override
  String get lockKindFile => 'Arquivo';

  @override
  String get lockWriteMessageHint => 'Escreva sua mensagem…';

  @override
  String lockOnlyNameOnce(String name) {
    return 'Só $name pode abrir, uma vez.';
  }

  @override
  String get lockChooseFile => 'Escolher arquivos';

  @override
  String get lockDropHint => 'Ou solte aqui no computador';

  @override
  String get lockChangeFile => 'Trocar';

  @override
  String get lockPasswordLabel => 'Senha para isso';

  @override
  String get lockSayPassword => 'Fale a senha. Não envie.';

  @override
  String get lockAction => 'Trancar';

  @override
  String get lockWriteSomethingFirst => 'Escreva algo primeiro.';

  @override
  String get lockChooseFileFirst => 'Escolha um arquivo primeiro.';

  @override
  String get lockPasswordNotGood => 'Precisa chegar a Boa.';

  @override
  String get lockFailed => 'Não deu para trancar. Tente de novo.';

  @override
  String get lockStoppedNothingKept => 'Interrompido. Nada foi guardado.';

  @override
  String get workingLocking => 'Trancando';

  @override
  String get workingOpening => 'Abrindo';

  @override
  String get workingStarting => 'Começando…';

  @override
  String get workingPause => 'Pausar';

  @override
  String get workingGoOn => 'Continuar';

  @override
  String get workingPaused => 'Pausado';

  @override
  String lockedForName(String name) {
    return 'Trancado para $name';
  }

  @override
  String get lockedWithPassword => 'Trancado com senha';

  @override
  String get lockedNowSendIt => 'Agora envie.';

  @override
  String get lockedSentToShareMenu =>
      'Enviado para o seu menu de compartilhamento.';

  @override
  String get lockedShareAgain => 'Compartilhar de novo';

  @override
  String get lockedCopyText => 'Copiar texto trancado';

  @override
  String get lockedSaveFile => 'Salvar arquivo trancado';

  @override
  String get flowDone => 'Pronto';

  @override
  String get openChooseFile => 'Escolher arquivos';

  @override
  String get openChooseFileHint => 'Um ou mais arquivos .fuzz';

  @override
  String get openReading => 'Lendo…';

  @override
  String openLinkTitle(String name) {
    return 'Abrir a mensagem de $name?';
  }

  @override
  String openArrivedFileTitle(String name) {
    return 'Abrir o arquivo de $name?';
  }

  @override
  String get openLinkLine =>
      'Abre uma vez e depois fica no seu histórico com essa pessoa.';

  @override
  String get openLinkOpen => 'Abrir';

  @override
  String get openLinkNotNow => 'Agora não';

  @override
  String replyLinkTitle(String name) {
    return 'Conectar com $name?';
  }

  @override
  String replyLinkLine(String name) {
    return 'Conecte só se $name enviou esse aceite para você.';
  }

  @override
  String get replyLinkConnect => 'Conectar';

  @override
  String get linkWaitsForSafe =>
      'Um link está esperando. Ele abre quando você sair desse item do cofre.';

  @override
  String get fileWaitsForSafe =>
      'Um arquivo está esperando. Ele abre quando você sair desse item do cofre.';

  @override
  String openedFromName(String name) {
    return 'De $name';
  }

  @override
  String openedKeptInHistory(String name) {
    return 'Agora mesmo · guardado no histórico com $name';
  }

  @override
  String get openedWithPassword => 'Aberto com senha';

  @override
  String get openedNotKept => 'Agora mesmo · não guardado';

  @override
  String openedInHistoryNow(String name) {
    return 'Agora está no histórico com $name.';
  }

  @override
  String get openedSaveTip => 'Salvar cria uma cópia normal. Depois é sua.';

  @override
  String get openPasswordTitle => 'Qual é a senha?';

  @override
  String get openPasswordLabel => 'Senha';

  @override
  String get openPasswordWrong =>
      'Essa senha não abre. Confira e tente de novo.';

  @override
  String get openErrorAlreadyTitle => 'Já aberto';

  @override
  String openErrorAlreadyLine(String name) {
    return 'Cada item trancado só abre uma vez. Está no histórico com $name.';
  }

  @override
  String get openErrorNotYoursTitle => 'Não é das suas pessoas';

  @override
  String get openErrorNotYoursLine =>
      'Peça um convite para essa pessoa primeiro.';

  @override
  String get openErrorDamagedTitle => 'Não dá para abrir isso';

  @override
  String get openErrorDamagedLine =>
      'Pode estar incompleto, antigo demais ou ser para outra pessoa. Peça para trancar de novo.';

  @override
  String get openErrorOldTitle => 'Antigo demais para abrir';

  @override
  String openErrorOldLine(String name) {
    return 'Peça para $name trancar de novo.';
  }

  @override
  String get openErrorNewerTitle => 'Precisa de um Fuzzzy Ink mais novo';

  @override
  String get openErrorNewerLine => 'Atualize o app e tente de novo.';

  @override
  String get openErrorOwnTitle => 'Esse é o seu próprio convite';

  @override
  String get openErrorOwnLine => 'Envie para a outra pessoa.';

  @override
  String get openErrorConnectedTitle => 'Conexão já feita';

  @override
  String openErrorConnectedLine(String name) {
    return 'Você e $name já têm uma conexão.';
  }

  @override
  String get openErrorNotFuzzzyTitle => 'Isso não é do Fuzzzy Ink';

  @override
  String get openErrorNotFuzzzyLine =>
      'Abra um texto trancado, um convite ou um aceite.';

  @override
  String get openErrorArrivingTitle => 'Ainda chegando';

  @override
  String get openErrorArrivingLine =>
      'Espere até o arquivo chegar por completo e tente de novo.';

  @override
  String get openErrorResendTitle => 'Esse arquivo não abriu';

  @override
  String get openErrorResendLine =>
      'Não dá para abrir nesse celular agora. Peça para enviar de novo.';

  @override
  String openErrorGoToName(String name) {
    return 'Ir para $name';
  }

  @override
  String get openErrorOk => 'OK';

  @override
  String get openFailed => 'Não deu para abrir. Tente de novo.';

  @override
  String get shareTitleInvite => 'Compartilhar convite';

  @override
  String get shareTitleReply => 'Compartilhar aceite';

  @override
  String get shareTitleMessage => 'Compartilhar mensagem trancada';

  @override
  String get shareTitleFile => 'Compartilhar arquivo trancado';

  @override
  String get shareLineInvite => 'De qualquer jeito. Até em público.';

  @override
  String get shareLineReply => 'Do jeito que você preferir.';

  @override
  String shareLineForName(String name) {
    return 'Só $name pode abrir.';
  }

  @override
  String get shareLinePassword => 'A pessoa precisa da senha.';

  @override
  String get shareSendLink => 'Enviar link';

  @override
  String get shareSendLinkHint => 'Abre no app';

  @override
  String get shareShowQr => 'Mostrar código QR';

  @override
  String get shareShowQrHint => 'A pessoa escaneia';

  @override
  String get shareSendFile => 'Enviar como arquivo';

  @override
  String get shareSendFileHint => 'Um arquivo pequeno';

  @override
  String get shareCopyText => 'Copiar como texto';

  @override
  String get shareCopyTextHint => 'Continua trancado em qualquer lugar';

  @override
  String get shareCopiedStaysLocked => 'Copiado. Continua trancado.';

  @override
  String get qrLabelInvite => 'Seu convite';

  @override
  String get qrLabelReply => 'Seu aceite';

  @override
  String get qrLabelMessage => 'Mensagem trancada';

  @override
  String qrLetNameScan(String name) {
    return 'Deixe $name escanear isso.';
  }

  @override
  String get qrLetThemScan => 'Deixe a pessoa escanear isso.';

  @override
  String get qrSafeToShowAnyone =>
      'É seguro mostrar para qualquer pessoa. Só o aceite dela conecta vocês.';

  @override
  String get qrOnlyRightPerson => 'Mostre só para a pessoa certa.';

  @override
  String get historyYouLockedMessage => 'Você trancou uma mensagem';

  @override
  String get historyYouOpenedMessage => 'Você abriu uma mensagem';

  @override
  String historyYouLockedFile(String file) {
    return 'Você trancou $file';
  }

  @override
  String historyYouOpenedFile(String file) {
    return 'Você abriu $file';
  }

  @override
  String get historyTapToRead => 'toque para ler';

  @override
  String get historyTapToSee => 'toque para ver';

  @override
  String get fileCardLocked => 'Trancado';

  @override
  String get fileCardKeptInSafe => 'Mantido trancado no Meu cofre';

  @override
  String get lockedPreviewLabel => 'Versão trancada · seguro enviar';

  @override
  String get confirmCopied => 'Copiado';

  @override
  String get confirmHandedOver => 'Repassado';

  @override
  String get safetyGridLabel => 'Números de segurança';

  @override
  String lockoutWaitLeft(String time) {
    return 'Espere $time';
  }

  @override
  String get settingsLookAndLanguage => 'Aparência e idioma';

  @override
  String get settingsLook => 'Aparência';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get lookLikeMyPhone => 'Igual ao meu celular';

  @override
  String get lookLight => 'Claro';

  @override
  String get lookDark => 'Escuro';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGeorgian => 'ქართული';

  @override
  String get fuzzzyCast => 'Fuzzzy Cast';

  @override
  String get fuzzzyCastLine =>
      'Minipersonagens vigiam seu cofre e seus cadeados. Só por diversão.';

  @override
  String get fuzzzyCastOn =>
      'Fuzzzy Cast ativado. Seus guardiões estão de olho.';

  @override
  String get softSounds => 'Sons suaves';

  @override
  String get safeLockedTitle => 'Meu cofre está bloqueado';

  @override
  String get safeLockButton => 'Bloquear o Meu cofre';

  @override
  String get safeOpensWithMaster => 'Abre com sua senha principal.';

  @override
  String get safeOpensWithOwn => 'Abre com sua senha do cofre.';

  @override
  String safeOpenWithFingerprint(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Abrir com Face ID',
        'touchId': 'Abrir com Touch ID',
        'fingerprint': 'Abrir com impressão digital',
        'face': 'Abrir com desbloqueio facial',
        'other': 'Abrir com impressão digital ou rosto',
      },
    );
    return '$_temp0';
  }

  @override
  String get safeUseMasterPassword => 'Usar senha principal';

  @override
  String get safeUseSafePassword => 'Usar senha do cofre';

  @override
  String get safePasswordField => 'Senha do cofre';

  @override
  String get safeOpenButton => 'Abrir o Meu cofre';

  @override
  String get safeUseRecoveryKey => 'Usar chave de recuperação';

  @override
  String get safeWrongPassword => 'Não está certa. Tente de novo.';

  @override
  String get safeTooManyTries => 'Muitas tentativas.';

  @override
  String get safeCouldNotOpen =>
      'Não deu para abrir o Meu cofre. Tente de novo.';

  @override
  String get safeRecoveryTitle => 'Digite sua chave de recuperação';

  @override
  String get safeRecoveryLine => 'Espaços e maiúsculas não importam.';

  @override
  String get safeRecoveryNoKey => 'Sem a chave? Então nada consegue abrir.';

  @override
  String get safeRecoveryNewPassword => 'Nova senha do cofre';

  @override
  String get safeSearch => 'Buscar';

  @override
  String get safeAllGroups => 'Todos os grupos';

  @override
  String get safeNewGroup => 'Novo grupo';

  @override
  String get safeEmptyTitle => 'Nada por aqui ainda';

  @override
  String get safeEmptyLine => 'Toque em Adicionar.';

  @override
  String get safeNothingFound => 'Nada encontrado';

  @override
  String get safeTryAnotherWord => 'Tente outra palavra.';

  @override
  String get safeLoadError =>
      'Não deu para carregar o Meu cofre. Bloqueie e abra de novo.';

  @override
  String safeAutoLockTip(int minutes) {
    return 'Bloqueia sozinho após $minutes minutos sem uso';
  }

  @override
  String get safeAdd => 'Adicionar';

  @override
  String get safeAddTitle => 'Adicionar ao Meu cofre';

  @override
  String get safeUsername => 'Usuário ou e-mail';

  @override
  String get safeWebsite => 'Site';

  @override
  String get safeNotes => 'Notas';

  @override
  String get safeShowPassword => 'Mostrar senha';

  @override
  String get safeHidePassword => 'Ocultar senha';

  @override
  String safeCopiedClearsIn(int seconds) {
    return 'Copiado · apaga em $seconds s';
  }

  @override
  String safeCopyRule(int seconds) {
    return 'Senhas copiadas são apagadas após $seconds segundos.';
  }

  @override
  String get safeCleared => 'Apagado.';

  @override
  String get safeCopyOff => 'Copiar está desativado nos Ajustes.';

  @override
  String get safeGroup => 'Grupo';

  @override
  String get safeNoGroup => 'Sem grupo';

  @override
  String get safeMove => 'Mover';

  @override
  String get safeEdit => 'Editar';

  @override
  String safeMoreFor(String title) {
    return 'Mais opções para $title';
  }

  @override
  String get safeSaveTip => 'Salvar cria uma cópia normal. Depois ela é sua.';

  @override
  String get safeMoveToGroup => 'Mover para um grupo';

  @override
  String safeDeleteTitle(String title) {
    return 'Excluir $title?';
  }

  @override
  String get safeDeleteLine =>
      'Sai do Meu cofre para sempre. Não dá para desfazer.';

  @override
  String get safeDeleted => 'Excluído do Meu cofre.';

  @override
  String safeMovedTo(String group) {
    return 'Movido para $group.';
  }

  @override
  String get safeMovedOut => 'Removido do grupo.';

  @override
  String get safeSaved => 'Salvo no Meu cofre.';

  @override
  String get safeItemLoadFailed => 'Não deu para abrir isso. Tente de novo.';

  @override
  String get safeSaveFailed => 'Não deu para salvar. Tente de novo.';

  @override
  String get safeGroupName => 'Nome do grupo';

  @override
  String get safeGroupHint => 'ex.: Família';

  @override
  String get safeAddGroup => 'Adicionar grupo';

  @override
  String get safeNewPasswordTitle => 'Nova senha';

  @override
  String get safeNewNoteTitle => 'Nova nota';

  @override
  String get safeNewFileTitle => 'Novo arquivo';

  @override
  String get safeTitle => 'Título';

  @override
  String get safeTitleHintPassword => 'ex.: App do banco';

  @override
  String get safeTitleHintNote => 'ex.: Número do passaporte';

  @override
  String get safeTitleHintFile => 'ex.: Seguro da casa';

  @override
  String get safeOptional => 'opcional';

  @override
  String get safeNoteHint => 'Qualquer coisa para guardar em segurança';

  @override
  String get safeChooseFile => 'Escolher um arquivo';

  @override
  String get safeOriginalStays => 'Seu arquivo original continua onde está.';

  @override
  String get safeChangeFile => 'Trocar';

  @override
  String get safeChooseFileFirst => 'Escolha um arquivo primeiro.';

  @override
  String get accessWelcomeLine => 'Tranque. Só a outra pessoa pode abrir.';

  @override
  String get accessWelcomeTag => 'Sem contas · nada vai para a internet';

  @override
  String get accessStart => 'Começar';

  @override
  String get accessHowItWorks => 'Como funciona';

  @override
  String get accessHowAddPerson => 'Adicione uma pessoa';

  @override
  String get accessHowLockForThem => 'Tranque para ela';

  @override
  String get accessHowTheyOpenOnce => 'Ela abre, uma vez';

  @override
  String get accessWhyOnce => 'Por que uma vez?';

  @override
  String get accessHowTip =>
      'Uma senha principal protege tudo. Você cria a sua a seguir.';

  @override
  String get accessContinue => 'Continuar';

  @override
  String get accessStepPassword => 'Senha';

  @override
  String get accessMakeMasterPassword => 'Crie uma senha principal';

  @override
  String get accessTypeItAgain => 'Digite de novo';

  @override
  String get accessNoResetBold => 'Sem redefinição.';

  @override
  String get accessNoResetLine =>
      'Se perder a senha e sua chave de recuperação, tudo se perde.';

  @override
  String get accessUnderstandNoAccess =>
      'Entendi: sem senha e sem chave, não há acesso.';

  @override
  String get accessPasswordsDontMatch => 'Ainda não estão iguais.';

  @override
  String get accessStrengthWeak => 'Fraca';

  @override
  String get accessStrengthFair => 'Razoável';

  @override
  String get accessStrengthGood => 'Boa';

  @override
  String get accessStrengthStrong => 'Forte';

  @override
  String get accessStrengthHintEmpty => 'Dica: algumas palavras aleatórias.';

  @override
  String get accessStrengthHintWeak => 'Deixe mais longa.';

  @override
  String get accessStrengthHintWeakAdvice =>
      'Fácil de adivinhar. Algumas palavras aleatórias são mais fortes. Mesmo assim, você pode usar.';

  @override
  String get accessStrengthHintFair => 'Adicione mais algumas palavras.';

  @override
  String get accessStrengthHintFairAdvice =>
      'Pode ficar mais forte. Adicione mais algumas palavras. Mesmo assim, você pode usar.';

  @override
  String get accessStrengthHintGood => 'Difícil de adivinhar.';

  @override
  String get accessStrengthHintStrong => 'Muito difícil de adivinhar.';

  @override
  String accessStrengthLabel(String level) {
    return 'Força da senha: $level';
  }

  @override
  String get accessShowPassword => 'Mostrar senha';

  @override
  String get accessHidePassword => 'Ocultar senha';

  @override
  String get accessYourRecoveryKey => 'Sua chave de recuperação';

  @override
  String get accessRecoverySpare => 'Sua chave reserva, se esquecer a senha.';

  @override
  String get accessPrint => 'Imprimir';

  @override
  String get accessSaveAsFile => 'Salvar';

  @override
  String get accessSaved => 'Salvo';

  @override
  String get accessKeepOffPhone =>
      'Guarde fora deste celular. Qualquer pessoa com ela pode abrir tudo.';

  @override
  String get accessKeptItSafe => 'Já guardei em segurança';

  @override
  String get accessSkipForNow => 'Pular por enquanto';

  @override
  String get accessSkipKeyTitle => 'Pular a chave de recuperação?';

  @override
  String get accessSkipKeyMessage =>
      'Se esquecer a senha sem a chave, tudo se perde. Você pode criar uma depois em Ajustes.';

  @override
  String get accessSkipKeyKeep => 'Guardar agora';

  @override
  String get accessSkipKeyAnyway => 'Pular mesmo assim';

  @override
  String get accessPrintPreview => 'Prévia da impressão';

  @override
  String get accessPrintSheetTitle => 'Fuzzzy Ink · chave de recuperação';

  @override
  String get accessPrintLine1 =>
      'Abre o Fuzzzy Ink e o Meu cofre se você esquecer sua senha.';

  @override
  String get accessPrintLine2 =>
      'Qualquer pessoa com esta chave e seu celular pode abrir tudo. Guarde longe do seu celular.';

  @override
  String get accessPrintLine3 =>
      'Se perder sua senha e esta chave, nada pode ser recuperado.';

  @override
  String accessPrintMade(String date) {
    return 'Criada em $date. Uma nova chave em Ajustes desativa esta.';
  }

  @override
  String get accessPrintHint =>
      'O menu de compartilhamento do seu celular vai abrir. Escolha Imprimir lá, não Salvar nas Fotos nem um app na nuvem.';

  @override
  String get accessPrintHintIos =>
      'Escolha uma impressora. A chave vai direto para ela, sem salvar nenhuma cópia.';

  @override
  String get accessPrintHintMac =>
      'A janela de impressão vai abrir. Escolha sua impressora, não Salvar como PDF.';

  @override
  String get accessPrintFailed =>
      'Não foi possível criar a folha de impressão. Tente “Salvar”.';

  @override
  String get accessStepQuickUnlock => 'Desbloqueio rápido';

  @override
  String accessBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Desbloquear com Face ID?',
        'touchId': 'Desbloquear com Touch ID?',
        'fingerprint': 'Desbloquear com sua impressão digital?',
        'face': 'Desbloquear com seu rosto?',
        'other': 'Desbloquear com sua impressão digital ou seu rosto?',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioLine => 'Sua senha também sempre funciona.';

  @override
  String get accessBioTip => 'Bloqueia sozinho após 5 minutos fora';

  @override
  String accessUseBio(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Usar Face ID',
        'touchId': 'Usar Touch ID',
        'fingerprint': 'Usar impressão digital',
        'face': 'Usar desbloqueio facial',
        'other': 'Usar impressão digital ou rosto',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotNow => 'Agora não';

  @override
  String get accessReadyTitle => 'Tudo pronto';

  @override
  String get accessAddFirstPerson => 'Adicionar sua primeira pessoa';

  @override
  String get accessLookAround => 'Dar uma olhada primeiro';

  @override
  String get accessLockedTitle => 'Fuzzzy Ink está bloqueado';

  @override
  String get accessWrongPassword => 'Não está certa. Tente de novo.';

  @override
  String get accessTooManyTries => 'Muitas tentativas.';

  @override
  String get accessForgotPassword => 'Esqueceu sua senha?';

  @override
  String get accessLinkWaiting =>
      'Um link está esperando. Desbloqueie para abrir.';

  @override
  String get accessFileWaiting =>
      'Um arquivo está esperando. Desbloqueie para abrir.';

  @override
  String accessBioChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId':
            'O Face ID mudou, então o desbloqueio rápido foi desativado. Ative de novo em Ajustes.',
        'touchId':
            'O Touch ID mudou, então o desbloqueio rápido foi desativado. Ative de novo em Ajustes.',
        'fingerprint':
            'Suas impressões digitais mudaram, então o desbloqueio rápido foi desativado. Ative de novo em Ajustes.',
        'face':
            'Seu desbloqueio facial mudou, então o desbloqueio rápido foi desativado. Ative de novo em Ajustes.',
        'other':
            'Sua impressão digital ou seu rosto mudou, então o desbloqueio rápido foi desativado. Ative de novo em Ajustes.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessBioReset =>
      'Uma atualização desativou o desbloqueio rápido para ficar mais seguro. Ative de novo em Ajustes.';

  @override
  String get accessRecoveryKeyHeader => 'Chave de recuperação';

  @override
  String get accessTypeRecoveryKey => 'Digite sua chave de recuperação';

  @override
  String get accessSpacesDontMatter => 'Espaços e maiúsculas não importam.';

  @override
  String get accessNoKeyNothing => 'Sem chave? Então nada pode abrir.';

  @override
  String get accessKeyTooShort => 'Uma chave de recuperação tem 8 grupos de 4.';

  @override
  String get accessKeyDoesntMatch => 'Essa chave não bate. Confira cada grupo.';

  @override
  String get accessNewMasterPassword => 'Nova senha principal';

  @override
  String get accessKeyAccepted => 'Chave aceita.';

  @override
  String get accessSaveNewPassword => 'Salvar nova senha';

  @override
  String get accessNewPasswordSaved => 'Nova senha principal salva.';

  @override
  String get accessSettingsKeepingSafe => 'Mantendo tudo seguro';

  @override
  String get accessChangeIt => 'Trocar';

  @override
  String get accessMakeNewOne => 'Criar uma nova';

  @override
  String get accessNoKeyYet => 'Nenhuma ainda';

  @override
  String accessFingerprintOrFace(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID',
        'touchId': 'Touch ID',
        'fingerprint': 'Impressão digital',
        'face': 'Desbloqueio facial',
        'other': 'Impressão digital ou rosto',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessNotOnThisDevice => 'Indisponível neste aparelho';

  @override
  String get accessLockTheApp => 'Bloquear o app';

  @override
  String accessLockAfter(String time) {
    return 'Após $time';
  }

  @override
  String get accessLockNow => 'Bloquear agora';

  @override
  String get accessLockAfterTitle => 'Bloquear o app após';

  @override
  String get accessRightAway => 'Na hora';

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
  String get accessOpensWith => 'Abre com';

  @override
  String get accessItsOwnPassword => 'Senha própria';

  @override
  String get accessCopyPasswords => 'Copiar senhas';

  @override
  String get accessClearsAfter30 => 'Limpa após 30 segundos';

  @override
  String get accessOff => 'Desativado';

  @override
  String get accessSoftSoundsSoon => 'Chega em uma atualização';

  @override
  String get accessHelp => 'Ajuda';

  @override
  String get accessHowFuzzzyInkWorks => 'Como o Fuzzzy Ink funciona';

  @override
  String get accessPrivacyTermsSupport => 'Privacidade, termos, ajuda';

  @override
  String get accessOpensYourBrowser => 'Abre seu navegador';

  @override
  String get accessBrowserTip =>
      'Abre seu navegador. O app em si nunca acessa a internet.';

  @override
  String get accessDeveloper => 'Desenvolvedor';

  @override
  String accessVersionFooter(String version, String build) {
    return 'Fuzzzy Ink · versão $version (build $build)';
  }

  @override
  String accessTurnOnBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Ativar Face ID',
        'touchId': 'Ativar Touch ID',
        'fingerprint': 'Ativar impressão digital',
        'face': 'Ativar desbloqueio facial',
        'other': 'Ativar impressão digital ou rosto',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnBioLine => 'Digite sua senha principal uma vez.';

  @override
  String accessTurnOnSafeBioTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID para o Meu cofre',
        'touchId': 'Touch ID para o Meu cofre',
        'fingerprint': 'Impressão digital para o Meu cofre',
        'face': 'Desbloqueio facial para o Meu cofre',
        'other': 'Impressão digital ou rosto para o Meu cofre',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessTurnOnSafeBioLine =>
      'Digite a senha própria do Meu cofre uma vez.';

  @override
  String get accessTurnOn => 'Ativar';

  @override
  String accessBioOn(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'faceId': 'Face ID ativado.',
        'touchId': 'Touch ID ativado.',
        'fingerprint': 'Impressão digital ativada.',
        'face': 'Desbloqueio facial ativado.',
        'other': 'Impressão digital ou desbloqueio facial ativado.',
      },
    );
    return '$_temp0';
  }

  @override
  String get accessMySafePassword => 'Senha do Meu cofre';

  @override
  String get accessChangeMasterPassword => 'Trocar senha principal';

  @override
  String get accessCurrentPassword => 'Senha atual';

  @override
  String get accessNewPassword => 'Nova senha';

  @override
  String get accessRecoveryKeepsWorking =>
      'Sua chave de recuperação continua funcionando.';

  @override
  String get accessChangePassword => 'Trocar senha';

  @override
  String get accessMasterPasswordChanged => 'Senha principal trocada.';

  @override
  String get accessMakeNewKey => 'Criar nova chave';

  @override
  String get accessOldKeyStops => 'A chave antiga para de funcionar.';

  @override
  String get accessSafePasswordToo =>
      'O Meu cofre tem senha própria. Digite essa senha também para a nova chave abrir o Meu cofre.';

  @override
  String get accessYourNewKey => 'Sua nova chave';

  @override
  String get accessNoPasswordNoKey => 'Sem senha e sem chave, sem acesso.';

  @override
  String get accessNewKeyKept => 'Sua nova chave de recuperação está definida.';

  @override
  String get accessSafeOpensWith => 'O Meu cofre abre com';

  @override
  String get accessSimplestRecommended => 'Mais simples. Recomendado.';

  @override
  String get accessOneMoreToRemember => 'Mais uma para lembrar';

  @override
  String get accessSafePassword => 'Senha do cofre';

  @override
  String get accessSaveSafePassword => 'Salvar senha do cofre';

  @override
  String get accessSafeHasOwnPassword => 'O Meu cofre agora tem senha própria.';

  @override
  String get accessSafeGetsNewKey =>
      'Em seguida, você recebe uma nova chave de recuperação. Ela abre o Meu cofre, e a chave antiga para de funcionar.';

  @override
  String get accessUseMasterPassword => 'Usar senha principal';

  @override
  String get accessSafeUsesMaster =>
      'O Meu cofre volta a abrir com sua senha principal.';

  @override
  String get accessSafeNotMadeYet =>
      'O Meu cofre ainda não foi criado. Abra uma vez na aba dele.';

  @override
  String get accessMasterPasswordToConfirm =>
      'Sua senha principal, para confirmar';

  @override
  String get accessHowOnceTitle => 'Cada item abre uma vez';

  @override
  String get accessHowOnceBody =>
      'Abrir consome a chave. Uma cópia fica no seu histórico.';

  @override
  String get accessHowHistoryTitle => 'O histórico fica neste celular';

  @override
  String get accessHowHistoryBody =>
      'Trancado com sua senha principal. Um celular novo não consegue ler. Salve o histórico de uma pessoa como arquivo para guardar uma cópia.';

  @override
  String get accessHowOrderTitle => 'Abra os itens na ordem';

  @override
  String get accessHowOrderBody =>
      'Uma mensagem muito antiga pode ficar velha demais para abrir. Nesse caso, peça para a pessoa trancar de novo.';

  @override
  String get accessHowCheckTitle => 'Conferir uma pessoa';

  @override
  String get accessHowCheckBody =>
      'Figuras iguais nos dois celulares: ninguém entrou entre vocês. “Conferido” é uma anotação só sua.';

  @override
  String get accessHowLinksTitle => 'Links';

  @override
  String get accessHowLinksBody =>
      'O que vem depois do # nunca chega ao nosso site.';

  @override
  String get accessHowFilesTitle => 'Arquivos que você salva';

  @override
  String get accessHowFilesBody =>
      'O app guarda só arquivos trancados. Proteger uma cópia salva fica por sua conta.';

  @override
  String get accessHowHoodTitle => 'Por dentro';

  @override
  String get accessHowHoodBody =>
      'As mensagens usam o double ratchet do Olm (vodozemac, auditado de forma independente): uma chave nova para cada mensagem. Os arquivos são selados em partes com XChaCha20-Poly1305. As senhas passam pelo Argon2id. As chaves ficam no núcleo nativo do app e nunca são enviadas para lugar nenhum.';

  @override
  String get accessMoreAboutEncryption => 'Mais sobre criptografia';

  @override
  String personMoreFor(String name) {
    return 'Mais para $name';
  }

  @override
  String get personNotCheckedLead => 'Ainda sem conferência.';

  @override
  String get personNotCheckedAction => 'Conferir figuras.';

  @override
  String get historyFilterAll => 'Tudo';

  @override
  String get historyFilterLocked => 'Trancados';

  @override
  String get historyFilterOpened => 'Abertos';

  @override
  String get historyToday => 'Hoje';

  @override
  String get historyYesterday => 'Ontem';

  @override
  String get historyEmpty => 'Nada por aqui ainda.';

  @override
  String get historyEmptyLocked => 'Nada trancado ainda.';

  @override
  String get historyEmptyOpened => 'Nada aberto ainda.';

  @override
  String get historyStaysLocked => 'O histórico fica trancado neste celular.';

  @override
  String get historyLoadError => 'Não foi possível carregar o histórico.';

  @override
  String waitingCardTitle(String name) {
    return 'Esperando o aceite de $name';
  }

  @override
  String get waitingShareInviteAgain => 'Compartilhar convite de novo';

  @override
  String get waitingGotReply => 'Recebi o aceite';

  @override
  String get personMenuCheckNumbers => 'Conferir figuras';

  @override
  String get personMenuNotCheckedYet => 'Ainda sem conferência';

  @override
  String get personMenuSendReplyAgain => 'Enviar meu aceite de novo';

  @override
  String get personMenuSaveHistory => 'Salvar histórico como arquivo';

  @override
  String get personMenuSaveHistoryHint => 'Trancado com senha';

  @override
  String personMenuRemove(String name) {
    return 'Remover $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String get removePersonBody =>
      'O histórico e os arquivos dessa pessoa saem deste celular. Não dá para desfazer.';

  @override
  String get removePersonConfirm => 'Remover';

  @override
  String removePersonDone(String name) {
    return 'Você removeu $name.';
  }

  @override
  String removePersonFailed(String name) {
    return 'Não foi possível remover $name. Tente de novo.';
  }

  @override
  String exportHistoryTitle(String name) {
    return 'Salvar histórico de $name';
  }

  @override
  String get exportHistoryLine => 'Um arquivo, trancado com esta senha.';

  @override
  String get exportHistoryPassword => 'Senha para o arquivo';

  @override
  String get exportHistorySave => 'Salvar arquivo';

  @override
  String get exportHistorySaved => 'Histórico salvo como arquivo.';

  @override
  String itemForName(String name) {
    return 'Para $name';
  }

  @override
  String itemYouLockedWhen(String day, String time) {
    return 'Você trancou · $day · $time';
  }

  @override
  String itemOpenedWhen(String day, String time) {
    return 'Aberto $day · $time';
  }

  @override
  String get itemShareAgain => 'Compartilhar de novo';

  @override
  String get itemCopyLocked => 'Copiar trancado';

  @override
  String get itemOnlyLockedKept => 'Só a cópia trancada fica guardada.';

  @override
  String get itemSave => 'Salvar';

  @override
  String get itemUnreadable => 'Esta mensagem não pode ser lida neste celular.';

  @override
  String get itemDone => 'Pronto';

  @override
  String get inviteStepName => 'Nome';

  @override
  String get inviteStepSend => 'Enviar';

  @override
  String get inviteWhoFor => 'Para quem é?';

  @override
  String get inviteTheirName => 'Nome da pessoa';

  @override
  String get inviteNameHint => 'ex.: Tamar';

  @override
  String get inviteOnlyYouSee => 'Só você vê.';

  @override
  String get inviteMake => 'Criar convite';

  @override
  String get inviteNameTaken => 'Você já tem alguém com esse nome.';

  @override
  String get inviteMakeFailed =>
      'Não foi possível criar o convite. Tente de novo.';

  @override
  String inviteSendTo(String name) {
    return 'Envie para $name';
  }

  @override
  String get inviteDoneForNow => 'Pronto por enquanto';

  @override
  String inviteGotNameReply(String name) {
    return 'Recebi o aceite de $name';
  }

  @override
  String get inviteSharedLine => 'Enviado para o seu menu de compartilhamento.';

  @override
  String get inviteConnecting => 'Conectando…';

  @override
  String get inviteLoadFailed =>
      'Não foi possível ler o convite. Feche e abra de novo.';

  @override
  String get replyOpenTitle => 'Abrir o aceite';

  @override
  String get pasteItHint => 'Texto ou link copiado';

  @override
  String get chooseFile => 'Escolher um arquivo';

  @override
  String get chooseFileHint => 'O arquivo que a pessoa enviou';

  @override
  String get replyNothingToPaste => 'Nada para colar. Copie o aceite primeiro.';

  @override
  String get inviteNothingToPaste =>
      'Nada para colar. Copie o convite primeiro.';

  @override
  String get notAReply => 'Isso não é um aceite. Confira o que você colou.';

  @override
  String get couldNotReadFile => 'Não foi possível ler esse arquivo.';

  @override
  String get replyNotConnected =>
      'Esse aceite não conectou vocês. Peça de novo.';

  @override
  String get gotStepOpen => 'Abrir';

  @override
  String get gotStepReply => 'Aceite';

  @override
  String get gotOpenTitle => 'Abrir o convite';

  @override
  String get gotInviteGood => 'O convite é válido.';

  @override
  String get gotInviteOlderApp =>
      'Este convite é de um Fuzzzy Ink mais antigo. Você só pode conferir essa pessoa com o número completo.';

  @override
  String get gotWhoSent => 'Quem enviou?';

  @override
  String get gotAccept => 'Aceitar';

  @override
  String get gotOwnInviteTitle => 'Esse é o seu próprio convite';

  @override
  String get gotOwnInviteLine => 'Envie para a outra pessoa.';

  @override
  String get gotAlreadyTitle => 'Vocês já se conectaram';

  @override
  String get gotAlreadyLine => 'Este convite já está aberto neste celular.';

  @override
  String get gotDamagedTitle => 'Não dá para abrir';

  @override
  String get gotDamagedLine =>
      'Pode estar cortado ou ser para outra pessoa. Peça para enviar de novo.';

  @override
  String get gotAcceptFailed =>
      'Não deu para aceitar o convite. Tente de novo.';

  @override
  String replySendTo(String name) {
    return 'Envie seu aceite para $name';
  }

  @override
  String get replySameWay => 'Do mesmo jeito que o convite chegou.';

  @override
  String get replyCheckTip => 'Depois, confira as figuras com a outra pessoa.';

  @override
  String get stepInviteOpened => 'Convite aberto';

  @override
  String get stepYouReply => 'Você aceita';

  @override
  String connectedWith(String name) {
    return 'Conexão feita com $name';
  }

  @override
  String isItReally(String name) {
    return 'É mesmo $name?';
  }

  @override
  String get checkTogether => 'Confira as figuras com a outra pessoa.';

  @override
  String get checkNow => 'Conferir';

  @override
  String get checkLater => 'Depois';

  @override
  String get twiceTitle => 'Outra pessoa pode ter aceitado';

  @override
  String twiceLine(String name) {
    return 'Seu convite para $name foi aceito duas vezes.';
  }

  @override
  String twiceNoteLead(String name) {
    return 'Ainda não tranque nada para $name.';
  }

  @override
  String get twiceNoteRest => 'Confira as figuras primeiro.';

  @override
  String twiceRemove(String name) {
    return 'Remover $name e convidar de novo';
  }

  @override
  String get safetyCompare => 'Compare em uma ligação ou lado a lado.';

  @override
  String get safetySame => 'Números iguais';

  @override
  String get safetyDifferent => 'Números diferentes';

  @override
  String get safetyMarkNotChecked => 'Marcar como não conferido';

  @override
  String safetyCheckedBefore(String name) {
    return 'Você já conferiu a conexão com $name antes.';
  }

  @override
  String safetyNowNotChecked(String name) {
    return 'A conferência com $name agora está como “Não conferido”.';
  }

  @override
  String get safetyLoadFailed =>
      'Não deu para ler os números. Feche e abra de novo.';

  @override
  String get safetySaveFailed => 'Não deu para salvar. Tente de novo.';

  @override
  String get infoCheckPicturesTitle => 'Por que conferir figuras?';

  @override
  String get infoCheckPicturesLine2 =>
      'Mesmas figuras nos dois celulares: ninguém se meteu entre vocês.';

  @override
  String get picturesCompare =>
      'Em uma ligação, cada pessoa diz as quatro figuras.';

  @override
  String get picturesSame => 'Figuras iguais';

  @override
  String get picturesDifferent => 'Figuras diferentes';

  @override
  String picturesWaiting(String name) {
    return 'As figuras aparecem depois da primeira mensagem de $name.';
  }

  @override
  String get picturesBothPhones =>
      'Só são iguais se os dois celulares mostrarem quatro figuras.';

  @override
  String picturesWaitingSent(String name) {
    return '$name já enviou uma mensagem?';
  }

  @override
  String get picturesHeldBackLead => 'Então as figuras deveriam estar aqui.';

  @override
  String get picturesHeldBackRest =>
      'Alguém pode estar entre vocês. Compare o número completo.';

  @override
  String get picturesFullNumberLink =>
      'Muito sigiloso? Compare o número completo.';

  @override
  String get picturesFullNumber => 'Comparar o número completo';

  @override
  String get picturesGridLabel => 'Figuras de segurança';

  @override
  String pictureLabel(int number, String name) {
    return 'Figura $number: $name';
  }

  @override
  String get picturesNone =>
      'Sem figuras para esta conexão. Em vez disso, compare os números.';

  @override
  String get picturesMismatchTitle => 'Alguém pode estar entre vocês';

  @override
  String picturesMismatchLine(String name) {
    return 'As mensagens de $name não batem com o convite que você aceitou.';
  }

  @override
  String get picturesCompareAgain => 'Comparar de novo';

  @override
  String get picturesLoadFailed =>
      'Não deu para carregar as figuras. Feche e abra de novo.';

  @override
  String mismatchLead(String name) {
    return 'Não envie nada para $name.';
  }

  @override
  String get mismatchRest =>
      'Alguém pode estar entre vocês. Remova e adicione de novo, de preferência pessoalmente.';

  @override
  String checkedTitle(String name) {
    return 'É mesmo $name';
  }

  @override
  String get incomingFileUnreadable =>
      'Não deu para ler esse arquivo. Abra de novo de onde ele está.';

  @override
  String get protectionFromStart =>
      'Com proteção quântica desde a primeira mensagem.';

  @override
  String get protectionOnLead => 'Com proteção quântica.';

  @override
  String get protectionOnRest => 'Mensagens anteriores continuam como estavam.';

  @override
  String get protectionSendingLead =>
      'Suas mensagens estão com proteção quântica.';

  @override
  String protectionSendingRest(String name) {
    return 'As de $name ficarão assim que a pessoa abrir uma das suas.';
  }

  @override
  String get protectionUpgradingLead =>
      'A proteção quântica está sendo ativada.';

  @override
  String protectionUpgradingRest(String name) {
    return 'Ela fica ativa assim que você enviar uma mensagem e $name responder.';
  }

  @override
  String get protectionNotYetLead => 'Ainda sem proteção quântica.';

  @override
  String protectionNotYetRest(String name) {
    return 'Tudo continua funcionando. Ela se ativa sozinha assim que $name tiver o Fuzzzy Ink mais recente e cada um de vocês enviar uma mensagem.';
  }

  @override
  String get quantumCheckOfferLead => 'A proteção quântica está ativa.';

  @override
  String get quantumCheckOfferAction => 'Compare o novo número para confirmar.';

  @override
  String get quantumCheckOfferDismiss => 'Agora não';

  @override
  String get safetyNumberV1 =>
      'Versão 1. Se o outro celular mostrar versão 3, enviem uma mensagem cada um e comparem de novo. Se não mostrar nenhuma versão, atualizem os dois apps primeiro.';

  @override
  String get safetyNumberV3FromStart =>
      'Versão 3. O outro celular também precisa mostrar versão 3. Se mostrar versão 1, não marque como conferido: alguém pode estar entre vocês. Remova a pessoa e adicione de novo.';

  @override
  String get safetyNumberV3Upgraded =>
      'Versão 3. Se o outro celular ainda mostrar versão 1, enviem uma mensagem cada um e comparem de novo. Marque como conferido só quando os dois mostrarem versão 3 e os mesmos números.';

  @override
  String safetyQuantumRecheck(String name) {
    return 'Você conferiu a conexão com $name antes de a proteção quântica estar ativa. Compare estes números mais uma vez para confirmar.';
  }

  @override
  String picturesVersion(int version) {
    return 'Versão $version. Os dois celulares precisam mostrar a mesma versão.';
  }

  @override
  String picturesQuantumRecheck(String name) {
    return 'Você conferiu a conexão com $name antes de a proteção quântica estar ativa. Compare o número completo para confirmar.';
  }

  @override
  String get openErrorUnprotectedTitle => 'Sem proteção quântica';

  @override
  String openErrorUnprotectedLine(String name) {
    return 'As mensagens com $name agora estão com proteção quântica, então esta não foi aberta. Peça para $name trancar de novo.';
  }

  @override
  String get fileUnprotected =>
      'Este arquivo está sem proteção quântica, então não foi aberto. Peça para trancar de novo.';

  @override
  String get gotInviteNotProtected =>
      'Este convite é de um Fuzzzy Ink mais antigo. Vocês começam sem proteção quântica; ela se ativa sozinha assim que a pessoa atualizar.';

  @override
  String get itemNotQuantumProtected => 'Sem proteção quântica';

  @override
  String get accessKeysMissing =>
      'As chaves do Fuzzzy Ink estão faltando no armazenamento seguro de chaves deste aparelho, mas suas conversas ou seu cofre ainda estão aqui. Nada foi apagado. Tente de novo ou reinicie o aparelho. Se as chaves continuarem faltando, nada aqui poderá ser aberto, e você pode escolher apagar tudo e recomeçar.';

  @override
  String accessStrengthHintShort(int count) {
    return 'Use pelo menos $count caracteres. Algumas palavras aleatórias funcionam bem.';
  }

  @override
  String accessStrengthHintShortAdvice(int count) {
    return 'Fica mais forte com $count ou mais caracteres. Algumas palavras aleatórias funcionam bem. Você pode usar mesmo assim.';
  }

  @override
  String safetyQuantumWaiting(String name) {
    return 'O celular de $name mostra o novo número só depois de abrir uma das suas novas mensagens. Compare depois disso; até lá, a comparação mostraria números diferentes.';
  }

  @override
  String get safetyProtectionUnknown =>
      'Não deu para ler como esta conversa está protegida, então não dá para marcar como conferido agora. Volte e abra esta tela de novo.';

  @override
  String get replyDowngraded =>
      'Este aceite não é do tipo protegido que seu convite pediu. Alguém pode estar entre vocês. Não use; faça um novo convite, de preferência pessoalmente.';

  @override
  String get openErrorDowngradedTitle =>
      'Não é o aceite protegido que seu convite pediu';

  @override
  String openErrorDowngradedLine(String name) {
    return 'Alguém pode estar entre vocês. Não use. Se tiver dúvida sobre $name, compare os números de vocês, de preferência pessoalmente.';
  }

  @override
  String get openErrorUnplacedLine =>
      'Pode ser antigo demais, já ter sido aberto neste celular ou ser para outra pessoa.';

  @override
  String get historyNotSavedYet =>
      'Não deu para adicionar ao histórico agora. Está guardado com segurança e será adicionado na próxima vez que você desbloquear.';

  @override
  String get openErrorKeptTitle => 'Ainda não foi aberto';

  @override
  String get fileKeptInHistory =>
      'Está guardado com segurança. Abra pelo histórico da pessoa.';

  @override
  String get eraseFailed =>
      'Não deu para apagar tudo. Para recomeçar, limpe o armazenamento do Fuzzzy Ink nos ajustes do aparelho ou desinstale o app e instale de novo.';

  @override
  String get lockTextTooLong =>
      'Este texto é longo demais para trancar como mensagem. Encurte o texto ou salve como arquivo e tranque o arquivo.';

  @override
  String get openErrorTooLongLine =>
      'Este texto é mais longo do que uma mensagem trancada pode ser. Se você copiou mais do que a mensagem, copie só a mensagem. Se for mesmo uma mensagem longa, peça para quem enviou salvar o texto como arquivo e trancar esse arquivo.';

  @override
  String get historyTooLargeToKeep =>
      'Esta mensagem era grande demais para guardar no histórico.';

  @override
  String dropForName(String name) {
    return 'Para trancar para $name, ou para abrir.';
  }

  @override
  String get dropUnreadable =>
      'Não deu para ler o que você soltou. Salve neste computador primeiro e depois solte aqui.';

  @override
  String get filesTitle => 'Seus arquivos';

  @override
  String filesToLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos para trancar',
      one: '1 arquivo para trancar',
    );
    return '$_temp0';
  }

  @override
  String filesToOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos para abrir',
      one: '1 arquivo para abrir',
    );
    return '$_temp0';
  }

  @override
  String get filesNotUsable => 'Não dá para usar';

  @override
  String get filesNotOpened => 'Não abertos';

  @override
  String get filesNotLocked => 'Não trancados';

  @override
  String get filesAdd => 'Adicionar arquivos';

  @override
  String filesRemove(String file) {
    return 'Remover $file';
  }

  @override
  String filesAlreadyListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos já estavam na lista.',
      one: '1 arquivo já estava na lista.',
    );
    return '$_temp0';
  }

  @override
  String get filesFinishOthersFirst =>
      'Tranque ou abra os outros arquivos primeiro, ou remova da lista.';

  @override
  String filesLockWhenConnected(String name) {
    return 'Você pode trancar para $name assim que vocês se conectarem.';
  }

  @override
  String fileFromOther(String name) {
    return 'De $name, então vai para o histórico de $name.';
  }

  @override
  String fileMessageFrom(String name) {
    return 'Uma mensagem de $name';
  }

  @override
  String get fileInvite => 'Um convite';

  @override
  String fileReplyFor(String name) {
    return 'Um aceite do seu convite para $name';
  }

  @override
  String fileRivalReplies(String name) {
    return 'Há dois aceites diferentes do seu convite para $name, então outra pessoa pode ter aceitado. Pergunte para $name qual dos dois enviou e remova o outro.';
  }

  @override
  String get fileIsFolder =>
      'Esta é uma pasta. Adicione os arquivos que estão nela.';

  @override
  String get fileMissing =>
      'Não está mais lá. Pode ter sido movido ou apagado.';

  @override
  String get fileOnlyNamedLocked =>
      'Termina em .fuzz, mas não foi trancado pelo Fuzzzy Ink.';

  @override
  String get fileStopped => 'Interrompido antes de ser aberto.';

  @override
  String get fileNotLocked => 'Não deu para trancar este. Tente de novo.';

  @override
  String get fileRead => 'Ler';

  @override
  String fileOpenNamed(String file) {
    return 'Abrir $file';
  }

  @override
  String fileSaveNamed(String file) {
    return 'Salvar $file';
  }

  @override
  String workingFileOf(int position, int total) {
    return 'Arquivo $position de $total';
  }

  @override
  String lockForOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estes $count arquivos são para Abrir, não para Trancar',
      one: 'Este arquivo é para Abrir, não para Trancar',
    );
    return '$_temp0';
  }

  @override
  String get lockAnyway => 'Trancar mesmo assim';

  @override
  String lockedFilesForName(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos trancados para $name',
      one: '1 arquivo trancado para $name',
    );
    return '$_temp0';
  }

  @override
  String lockedFilesWithPassword(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos trancados com senha',
      one: '1 arquivo trancado com senha',
    );
    return '$_temp0';
  }

  @override
  String get lockedFilesNone => 'Nada foi trancado';

  @override
  String lockedOpenTogether(String name) {
    return 'Peça para $name abrir todos juntos, ou os mais antigos primeiro. Quem abrir os mais novos primeiro não consegue mais abrir os mais antigos.';
  }

  @override
  String shareTitleFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartilhar $count arquivos trancados',
      one: 'Compartilhar 1 arquivo trancado',
    );
    return '$_temp0';
  }

  @override
  String get shareSendFiles => 'Enviar como arquivos';

  @override
  String get shareSendFilesHint => 'Todos juntos';

  @override
  String openPasswordFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos precisam de senha',
      one: '1 arquivo precisa da senha',
    );
    return '$_temp0';
  }

  @override
  String openPasswordOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Essa senha abriu alguns. $count arquivos precisam de outra senha.',
      one: 'Essa senha abriu os outros. 1 arquivo precisa de outra senha.',
    );
    return '$_temp0';
  }

  @override
  String fileHeldBack(String name) {
    return 'Ainda não foi aberto. Um mais antigo de $name precisa abrir primeiro.';
  }

  @override
  String get openOlderTitle => 'Falta algo mais antigo';

  @override
  String openOlderMissing(String name) {
    return 'Coisas mais antigas de $name não estão aqui. Se você recebeu mais alguma coisa, abra primeiro: depois disso, pode não abrir mais.';
  }

  @override
  String get openAnyway => 'Abrir mesmo assim';

  @override
  String filesSameName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alguns arquivos tinham o mesmo nome, então $count deles não chegaram. Escolha esses de novo, um de cada vez.',
      one:
          'Dois arquivos tinham o mesmo nome, então só um chegou. Escolha o outro de novo.',
    );
    return '$_temp0';
  }

  @override
  String filesUnfinishedAtLock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'O app bloqueou antes de terminar $count arquivos. Escolha de novo.',
      one: 'O app bloqueou antes de terminar 1 arquivo. Escolha de novo.',
    );
    return '$_temp0';
  }

  @override
  String get lockedNowSendThem => 'Agora envie.';

  @override
  String lockOnlyNameOnceEach(String name) {
    return 'Só $name pode abrir, cada um uma vez.';
  }

  @override
  String shareLineFilesForName(String name) {
    return 'Só $name pode abrir estes arquivos.';
  }

  @override
  String queueLockingFor(String name) {
    return 'Trancando para $name';
  }

  @override
  String queueOpeningFrom(String name) {
    return 'Abrindo arquivos de $name';
  }

  @override
  String get queueLockingWithPassword => 'Trancando com senha';

  @override
  String get queueOpeningWithPassword => 'Abrindo com senha';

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
  String get queueWaiting => 'Aguardando';

  @override
  String get queueGoesOn =>
      'Você pode sair desta tela. Os arquivos continuam em andamento.';

  @override
  String queueLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos trancados',
      one: '1 arquivo trancado',
    );
    return '$_temp0';
  }

  @override
  String queueOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos abertos',
      one: '1 arquivo aberto',
    );
    return '$_temp0';
  }

  @override
  String queueNotDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count não concluídos',
      one: '1 não concluído',
    );
    return '$_temp0';
  }

  @override
  String get queueDismiss => 'Limpar estes resultados';

  @override
  String get queueStoppedBeforeLock => 'Interrompido antes de ser trancado.';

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
