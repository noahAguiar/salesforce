public with sharing class ClicksignLoteService {

    // =========================================
    // 1. CRIAR ENVELOPES
    // =========================================
    public static void criarEnvelopes(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = new List<ClicksignEnvelope__c>();

        for (Integer i = 1; i <= quantidade; i++) {
            envelopes.add(new ClicksignEnvelope__c(
                Name = 'Envelope Teste ' + Datetime.now().getTime() + '_' + i,
                ClicksignIntegrar__c = true,
                Status__c = 'draft',
                ContentDocumentId__c = '069bm00000KLOLaAAP',
                Block_after_refusal__c = true,
                Auto_close__c = true,
                Fase__c = 'Rascunho',
                Locale__c = 'pt-BR',
                Remind_interval__c = '3',
                Rubric_enabled__c = false,
                Default_message__c = 'Prezado(a), você foi atribuído como signatário do documento.',
                Default_subject__c = 'Você possui um novo documento pendente!',
                AtivarEnvelope__c = false
            ));
        }

        insert envelopes;

        System.debug('Envelopes criados: ' + envelopes.size());
    }


    // =========================================
    // 2. CRIAR DOCUMENTOS (BUSCA ENVELOPE)
    // =========================================
    public static void criarDocumentos(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = [
            SELECT Id
            FROM ClicksignEnvelope__c
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        List<ClicksignDocumento__c> docs = new List<ClicksignDocumento__c>();

        Integer i = 1;

        for (ClicksignEnvelope__c env : envelopes) {

            docs.add(new ClicksignDocumento__c(
                Name = 'Documento ' + i + '.pdf',
                ClicksignIntegrar__c = true,
                Status__c = 'draft',
                Envelope__c = env.Id, 
                ContentDocumentId__c = '069bm00000KLOLaAAP'
            ));

            i++;
        }

        insert docs;

        System.debug('Documentos criados: ' + docs.size());
    }


    // =========================================
    // 3. CRIAR SIGNATÁRIOS (BUSCA ENVELOPE)
    // =========================================
    public static void criarSignatarios(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = [
            SELECT Id
            FROM ClicksignEnvelope__c
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        List<ClicksignSignatario__c> signers = new List<ClicksignSignatario__c>();

        Integer i = 1;

        for (ClicksignEnvelope__c env : envelopes) {

            signers.add(new ClicksignSignatario__c(
                Name = 'Signatário Teste',
                ClicksignIntegrar__c = true,
                Envelope__c = env.Id,
                Role__c = 'sign',
                Auth__c = 'handwritten',
                Email__c = 'email' + i + '@teste.com',
                Group__c = 1,
                Has_documentation__c = true,
                Location_required_enabled__c = true,
                Phone_number__c = '16996420887',
                Refusable__c = false,
                Signature_reminder__c = 'email',
                Signature_request__c = 'email'
            ));

            i++;
        }

        insert signers;

        System.debug('Signatários criados: ' + signers.size());
    }


    // =========================================
    // 4. ATIVAR ENVELOPES
    // =========================================
    public static void ativarEnvelopes(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = [
            SELECT Id, AtivarEnvelope__c
            FROM ClicksignEnvelope__c
            WHERE AtivarEnvelope__c = false
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        for (ClicksignEnvelope__c env : envelopes) {
            env.AtivarEnvelope__c = true;
        }

        update envelopes;

        System.debug('Envelopes ativados: ' + envelopes.size());
    }
}