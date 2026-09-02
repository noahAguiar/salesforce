public with sharing class D4signLoteService {

    // =========================================
    // CRIAR LOTE COMPLETO
    // =========================================

    public static List<D4SignEnvelope__c> criarLote(Integer quantidade) {

        if (quantidade == null || quantidade <= 0) {
            throw new IllegalArgumentException('A quantidade deve ser maior que zero.');
        }


        // =========================================
        // 1. CRIAR ENVELOPES
        // =========================================
        List<D4SignEnvelope__c> envelopes = criarEnvelopes(quantidade);
        System.debug('Envelopes criados: ' + envelopes.size());


        // =========================================
        // 2. CRIAR DOCUMENTOS
        // =========================================
        List<D4SignDocumento__c> documentos = criarDocumentos(quantidade, envelopes);
        System.debug('Documentos criados: ' + documentos.size());


        // =========================================
        // 3. CRIAR SIGNATÁRIOS
        // =========================================
        List<D4SignSignatario__c> signatarios = criarSignatarios(quantidade, envelopes);
        System.debug('Signatários criados: ' + signatarios.size());


        // =========================================
        // 4. ATUALIZAR ENVELOPES
        // =========================================
        // Cada envelope recebe:
        // - Documento relacionado
        // - Signatário relacionado
        // =========================================

        List<D4SignEnvelope__c> envelopesUpdate = new List<D4SignEnvelope__c>();

        for (Integer i = 0; i < envelopes.size(); i++) {
            envelopesUpdate.add(
                new D4SignEnvelope__c(
                    Id = envelopes[i].Id,
                    D4SignDocumento__c = documentos[i].Id,
                    D4SignSignatario__c = signatarios[i].Id,
                    D4SignComandos__c = 'Ativar'
                )
            );
        }

        if (!envelopesUpdate.isEmpty()) {
            update envelopesUpdate;
        }

        System.debug('Envelopes atualizados: ' + envelopesUpdate.size());

        return envelopesUpdate;
    }


    // =========================================
    // 1. CRIAR DOCUMENTOS
    // =========================================
    public static List<D4SignDocumento__c> criarDocumentos(Integer quantidade, List<D4SignEnvelope__c> envelopes) {

        List<D4SignDocumento__c> documentos = new List<D4SignDocumento__c>();

        for (Integer i = 0; i < quantidade; i++) {

            documentos.add(
                new D4SignDocumento__c(
                    Name = 'Documento Teste ' + Datetime.now().getTime() + '_' + (i + 1),
                    D4SignIntegrar__c = false,
                    D4SignBase64_binary_file__c = '069gK00000Bnw2vQAB',
                    D4SignMime_type__c = 'application/pdf',
                    D4SignTipoAnexo__c = 'Anexo principal',
                    // Vincula o documento ao envelope
                    D4SignEnvelope__c = envelopes[i].Id
                )
            );
        }

        insert documentos;

        System.debug('Documentos criados: ' + documentos.size());

        return documentos;
    }


    // =========================================
    // 2. CRIAR SIGNATÁRIOS
    // =========================================
    public static List<D4SignSignatario__c> criarSignatarios( Integer quantidade, List<D4SignEnvelope__c> envelopes) {

        List<D4SignSignatario__c> signatarios = new List<D4SignSignatario__c>();

        for (Integer i = 0; i < quantidade; i++) {

            signatarios.add(
                new D4SignSignatario__c(

                    Name = 'Signatário Teste',
                    D4SignSms_number__c = '16996420887',
                    D4SignAct__c = '1 = Assinar',
                    D4signEmail__c = 'email.usp.esalq' + (i + 1) + '@teste.com',
                    D4SignEmailBefore__c = 'email.usp.esalq' + (i + 1) + '@teste.com',
                    D4signAssinatura_presencial__c = '0 = Não presencial',
                    D4SignCertificadoicpbr__c = '0 = Assinatura padrão D4Sign',
                    D4SignEnvio__c = 'email',
                    D4SignForeign__c = '0 = Possui CPF',
                    D4SignForeign_lang__c = 'pt = Português',
                    D4SignIntegrar__c = false,
                    // Vincula o signatário ao envelope
                    D4SignEnvelope__c = envelopes[i].Id
                )
            );
        }

        insert signatarios;

        System.debug('Signatários criados: ' + signatarios.size());

        return signatarios;
    }


    // =========================================
    // 3. CRIAR ENVELOPES
    // =========================================
    public static List<D4SignEnvelope__c> criarEnvelopes(Integer quantidade) {

        List<D4SignEnvelope__c> envelopes = new List<D4SignEnvelope__c>();

        for (Integer i = 0; i < quantidade; i++) {

            envelopes.add(
                new D4SignEnvelope__c(
                    Name = 'Envelope Teste ' + Datetime.now().getTime() + '_' + (i + 1),
                    D4SignIntegrar__c = false,
                    D4SignMessage__c = 'Prezado, favor assinar o documento digitalmente',
                    D4SignSign_limit_date__c = Date.today().addDays(7),
                    D4SignSkip_email__c = '0',
                    D4SignStatus__c = 'draft',
                    D4SignWorkflow__c ='0'
                )
            );
        }

        insert envelopes;

        System.debug('Envelopes criados: ' + envelopes.size());

        return envelopes;
    }
}