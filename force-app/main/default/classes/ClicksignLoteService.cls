public with sharing class ClicksignLoteService {

    // =========================================
    // 1. CRIAR ENVELOPES
    // =========================================
    public static void criarEnvelopes(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = new List<ClicksignEnvelope__c>();

        Long timestamp = Datetime.now().getTime();

        for (Integer i = 1; i <= quantidade; i++) {
            envelopes.add(new ClicksignEnvelope__c(
                Name = 'Envelope Teste ' + timestamp + '_' + i,
                ClicksignIntegrar__c = false,
                ClicksignStatus__c = 'draft',
                ClicksignBlock_after_refusal__c = true,
                ClicksignAuto_close__c = true,
                ClicksignLocale__c = 'pt-BR',
                ClicksignRemind_interval__c = '3',
                ClicksignRubric_enabled__c = true,
                ClicksignDefault_message__c = 'Prezado(a), você foi atribuído como signatário do documento.',
                ClicksignDefault_subject__c = 'Você possui um novo documento pendente!'
            ));
        }

        insert envelopes;

        System.debug('Envelopes criados: ' + envelopes.size());
    }


    // =========================================
    // 2. CRIAR DOCUMENTOS
    // =========================================
    public static void criarDocumentos(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = [
            SELECT Id
            FROM ClicksignEnvelope__c
            WHERE ClicksignStatus__c = 'draft'
            AND ClicksignIntegrar__c = false
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        List<ClicksignDocumento__c> docs = new List<ClicksignDocumento__c>();

        Integer i = 1;

        for (ClicksignEnvelope__c env : envelopes) {

            docs.add(new ClicksignDocumento__c(
                Name = 'Documento ' + i,
                ClicksignIntegrar__c = false,
                ClicksignStatus__c = 'draft',
                ClicksignEnvelope__c = env.Id,
                ClicksignContent_base64__c = '069gK00000Bnw2vQAB'
            ));

            i++;
        }

        insert docs;

        System.debug('Documentos criados: ' + docs.size());
    }


    // =========================================
    // 3. CRIAR SIGNATÁRIOS
    // =========================================
    public static void criarSignatarios(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = [
            SELECT Id
            FROM ClicksignEnvelope__c
            WHERE ClicksignStatus__c = 'draft'
            AND ClicksignIntegrar__c = false
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        List<ClicksignSignatario__c> signers = new List<ClicksignSignatario__c>();

        Integer i = 1;

        for (ClicksignEnvelope__c env : envelopes) {

            signers.add(new ClicksignSignatario__c(
                Name = 'Signatário Teste',
                ClicksignIntegrar__c = false,
                ClicksignEnvelope__c = env.Id,
                ClicksignEmail__c = 'email.eng.software.mba' + i + '@teste.gov.br',
                ClicksignGroup__c = 1,
                ClicksignHas_documentation__c = true,
                ClicksignLocation_required_enabled__c = true,
                ClicksignPhone_number__c = '16996420887',
                ClicksignRefusable__c = false,
                ClicksignSignature_reminder__c = 'email',
                ClicksignSignature_request__c = 'email',
                ClicksignInsercaoLote__c = true
            ));

            i++;
        }

        insert signers;

        System.debug('Signatários criados: ' + signers.size());
    }


    // =========================================
    // 4.1 CRIAR QUALIFICAÇÕES
    // =========================================
    public static void criarQualificacoes(Integer quantidade) {

        List<ClicksignSignatario__c> signers = [
            SELECT Id, ClicksignEnvelope__c
            FROM ClicksignSignatario__c
            WHERE ClicksignEnvelope__c IN (
                SELECT Id
                FROM ClicksignEnvelope__c
                WHERE ClicksignStatus__c = 'draft'
                AND ClicksignIntegrar__c = false
            )
            ORDER BY ClicksignEnvelope__c, CreatedDate
            LIMIT :quantidade
        ];

        Set<Id> envelopeIds = new Set<Id>();

        for (ClicksignSignatario__c signer : signers) {
            envelopeIds.add(signer.ClicksignEnvelope__c);
        }

        List<ClicksignDocumento__c> docs = [
            SELECT Id, ClicksignEnvelope__c
            FROM ClicksignDocumento__c
            WHERE ClicksignEnvelope__c IN :envelopeIds
            ORDER BY ClicksignEnvelope__c, CreatedDate
        ];

        Map<Id, ClicksignDocumento__c> documentoPorEnvelope =
            new Map<Id, ClicksignDocumento__c>();

        for (ClicksignDocumento__c doc : docs) {
            documentoPorEnvelope.put(doc.ClicksignEnvelope__c, doc);
        }

        List<ClicksignQualificacao__c> qualificacoes =
            new List<ClicksignQualificacao__c>();

        for (ClicksignSignatario__c signer : signers) {

            ClicksignDocumento__c doc =
                documentoPorEnvelope.get(signer.ClicksignEnvelope__c);

            if (doc == null) {
                continue;
            }

            qualificacoes.add(new ClicksignQualificacao__c(
                Name = 'Qualificação Teste',
                ClicksignEnvelope__c = signer.ClicksignEnvelope__c,
                ClicksignSignatario__c = signer.Id,
                ClicksignDocumento__c = doc.Id,
                ClicksignIntegrar__c = false,
                ClicksignRole__c = 'sign'
            ));
        }

        insert qualificacoes;

        System.debug('Qualificações criadas: ' + qualificacoes.size());
    }


    // =========================================
    // 4.2 CRIAR AUTENTICAÇÕES
    // =========================================
    public static void criarAutenticacoes(Integer quantidade) {

        List<ClicksignSignatario__c> signers = [
            SELECT Id, ClicksignEnvelope__c
            FROM ClicksignSignatario__c
            WHERE ClicksignEnvelope__c IN (
                SELECT Id
                FROM ClicksignEnvelope__c
                WHERE ClicksignStatus__c = 'draft'
                AND ClicksignIntegrar__c = false
            )
            ORDER BY ClicksignEnvelope__c, CreatedDate
            LIMIT :quantidade
        ];

        Set<Id> envelopeIds = new Set<Id>();

        for (ClicksignSignatario__c signer : signers) {
            envelopeIds.add(signer.ClicksignEnvelope__c);
        }

        List<ClicksignDocumento__c> docs = [
            SELECT Id, ClicksignEnvelope__c
            FROM ClicksignDocumento__c
            WHERE ClicksignEnvelope__c IN :envelopeIds
            ORDER BY ClicksignEnvelope__c, CreatedDate
        ];

        Map<Id, ClicksignDocumento__c> documentoPorEnvelope =
            new Map<Id, ClicksignDocumento__c>();

        for (ClicksignDocumento__c doc : docs) {
            documentoPorEnvelope.put(doc.ClicksignEnvelope__c, doc);
        }

        List<ClicksignAutenticacao__c> autenticacoes =
            new List<ClicksignAutenticacao__c>();

        for (ClicksignSignatario__c signer : signers) {

            ClicksignDocumento__c doc =
                documentoPorEnvelope.get(signer.ClicksignEnvelope__c);

            if (doc == null) {
                continue;
            }

            autenticacoes.add(new ClicksignAutenticacao__c(
                Name = 'Autenticação Teste',
                ClicksignEnvelope__c = signer.ClicksignEnvelope__c,
                ClicksignSignatario__c = signer.Id,
                ClicksignDocumento__c = doc.Id,
                ClicksignIntegrar__c = false,
                ClicksignAuth__c = 'handwritten'
            ));
        }

        insert autenticacoes;

        System.debug('Autenticações criadas: ' + autenticacoes.size());
    }


    // =========================================
    // 4.3 CRIAR RUBRICAS
    // =========================================
    public static void criarRubrica(Integer quantidade) {

        List<ClicksignSignatario__c> signers = [
            SELECT Id, ClicksignEnvelope__c
            FROM ClicksignSignatario__c
            WHERE ClicksignEnvelope__c IN (
                SELECT Id
                FROM ClicksignEnvelope__c
                WHERE ClicksignStatus__c = 'draft'
                AND ClicksignIntegrar__c = false
            )
            ORDER BY ClicksignEnvelope__c, CreatedDate
            LIMIT :quantidade
        ];

        Set<Id> envelopeIds = new Set<Id>();

        for (ClicksignSignatario__c signer : signers) {
            envelopeIds.add(signer.ClicksignEnvelope__c);
        }

        List<ClicksignDocumento__c> docs = [
            SELECT Id, ClicksignEnvelope__c
            FROM ClicksignDocumento__c
            WHERE ClicksignEnvelope__c IN :envelopeIds
            ORDER BY ClicksignEnvelope__c, CreatedDate
        ];

        Map<Id, ClicksignDocumento__c> documentoPorEnvelope =
            new Map<Id, ClicksignDocumento__c>();

        for (ClicksignDocumento__c doc : docs) {
            documentoPorEnvelope.put(doc.ClicksignEnvelope__c, doc);
        }

        List<ClicksignRubrica__c> rubricas =
            new List<ClicksignRubrica__c>();

        for (ClicksignSignatario__c signer : signers) {

            ClicksignDocumento__c doc =
                documentoPorEnvelope.get(signer.ClicksignEnvelope__c);

            if (doc == null) {
                continue;
            }

            rubricas.add(new ClicksignRubrica__c(
                Name = 'Rubrica Teste',
                ClicksignEnvelope__c = signer.ClicksignEnvelope__c,
                ClicksignSignatario__c = signer.Id,
                ClicksignDocumento__c = doc.Id,
                ClicksignIntegrar__c = false,
                ClicksignKind__c = 'initials',
                ClicksignPages__c = '1'
            ));
        }

        insert rubricas;

        System.debug('Rubricas criadas: ' + rubricas.size());
    }


    // =========================================
    // 5. CRIAR NOTIFICAÇÕES
    // =========================================
    public static void criarNotificacoes(Integer quantidade) {

        List<ClicksignSignatario__c> signers = [
            SELECT Id, ClicksignEnvelope__c
            FROM ClicksignSignatario__c
            WHERE ClicksignEnvelope__c IN (
                SELECT Id
                FROM ClicksignEnvelope__c
                WHERE ClicksignStatus__c = 'draft'
                AND ClicksignIntegrar__c = false
            )
            ORDER BY ClicksignEnvelope__c, CreatedDate
            LIMIT :quantidade
        ];

        List<ClicksignNotificacao__c> notificacoes =
            new List<ClicksignNotificacao__c>();

        Integer i = 1;

        for (ClicksignSignatario__c signer : signers) {

            notificacoes.add(new ClicksignNotificacao__c(
                Name = 'Notificação Teste',
                ClicksignEnvelope__c = signer.ClicksignEnvelope__c,
                ClicksignSignatario__c = signer.Id,
                ClicksignIntegrar__c = false,
                ClicksignMessage__c = 'Prezado(a), você foi atribuído como signatário do documento. Por favor, verifique sua caixa de entrada.'
            ));

            i++;
        }

        insert notificacoes;

        System.debug('Notificações criadas: ' + notificacoes.size());
    }

    // =========================================
    // 6. INICIAR INTEGRAÇÃO DOS ENVELOPES
    // =========================================
    public static void integrarEnvelopes(Integer quantidade) {

        List<ClicksignEnvelope__c> envelopes = [
            SELECT Id
            FROM ClicksignEnvelope__c
            WHERE ClicksignStatus__c = 'draft'
            AND ClicksignIntegrar__c = false
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        if (envelopes.isEmpty()) {
            System.debug('Nenhum envelope disponível para integração.');
            return;
        }

        for (ClicksignEnvelope__c envelope : envelopes) {
            envelope.ClicksignIntegrar__c = true;
        }

        update envelopes;

        System.debug(
            'Integração iniciada para ' +
            envelopes.size() +
            ' envelopes.'
        );
    }

}