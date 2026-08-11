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
                ClicksignStatus__c = 'draft',
                ClicksignBlock_after_refusal__c = true,
                ClicksignAuto_close__c = true,
                ClicksignLocale__c = 'pt-BR',
                ClicksignRemind_interval__c = '3',
                ClicksignRubric_enabled__c = false,
                ClicksignDefault_message__c = 'Prezado(a), você foi atribuído como signatário do documento.',
                ClicksignDefault_subject__c = 'Você possui um novo documento pendente!'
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
                ClicksignStatus__c = 'draft',
                ClicksignEnvelope__c = env.Id, 
                ClicksignContent_base64__c = '069bm00000KLOLaAAP'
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
                ClicksignEnvelope__c = env.Id,
                ClicksignEmail__c = 'email.eng.software.mba' + i + '@teste.gov.br',
                ClicksignGroup__c = 1,
                ClicksignHas_documentation__c = true,
                ClicksignLocation_required_enabled__c = true,
                ClicksignPhone_number__c = '16996420887',
                ClicksignRefusable__c = false,
                ClicksignSignature_reminder__c = 'email',
                ClicksignSignature_request__c = 'email'
            ));

            i++;
        }

        insert signers;

        System.debug('Signatários criados: ' + signers.size());
    }

    // =========================================
    // 4.1 CRIAR QUALIFICACAO (BUSCA ENVELOPE, SIGNATARIO E DOCUMENTO)
    // =========================================




    // =========================================
    // 4.2 CRIAR AUTENTICACAO (BUSCA ENVELOPE, SIGNATARIO E DOCUMENTO)
    // =========================================



    // =========================================
    // 4.3 CRIAR RUBRICA (BUSCA ENVELOPE, SIGNATARIO E DOCUMENTO)
    // =========================================

    


    // =========================================
    // 6. ATIVAR ENVELOPES
    // =========================================
    public static void ativarEnvelopes(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = [
            SELECT Id
            FROM ClicksignEnvelope__c
            WHERE ClicksignStatus__c = 'draft'
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        for (ClicksignEnvelope__c env : envelopes) {
            env.ClicksignStatus__c = 'running';
        }

        update envelopes;

        System.debug('Envelopes ativados: ' + envelopes.size());
    }
}