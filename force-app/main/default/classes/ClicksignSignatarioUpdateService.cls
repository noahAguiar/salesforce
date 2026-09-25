public class ClicksignSignatarioUpdateService {

    public static void integrateClicksignSignatarios(
        List<ClicksignSignatario__c> signatarios
    ) {

        Logger logger = new Logger();

        List<ClicksignSignatario__c> updates =
            new List<ClicksignSignatario__c>();

        List<ClicksignQualificacao__c> qualificacaoUpdates =
            new List<ClicksignQualificacao__c>();

        List<ClicksignAutenticacao__c> autenticacaoUpdates =
            new List<ClicksignAutenticacao__c>();

        List<ClicksignRubrica__c> rubricaUpdates =
            new List<ClicksignRubrica__c>();

        List<Id> signatarioIdsParaRetry =
            new List<Id>();

        // ============================================================
        // IDS DOS SIGNATÁRIOS
        // ============================================================

        Set<Id> signatarioIds = new Set<Id>();

        for (ClicksignSignatario__c signatario : signatarios) {
            if (signatario.Id != null) {
                signatarioIds.add(signatario.Id);
            }
        }

        // ============================================================
        // BUSCAR REQUISITOS
        // ============================================================

        Map<Id, ClicksignQualificacao__c> qualificacaoBySignatario = new Map<Id, ClicksignQualificacao__c>();

        Map<Id, ClicksignAutenticacao__c> autenticacaoBySignatario = new Map<Id, ClicksignAutenticacao__c>();

        Map<Id, ClicksignRubrica__c> rubricaBySignatario = new Map<Id, ClicksignRubrica__c>();

        // Qualificação
        for (ClicksignQualificacao__c qualificacao : [
            SELECT Id,
                ClicksignSignatario__c,
                ClicksignRole__c,
                ClicksignDocumento__c,
                ClicksignDocumento__r.ClicksignIDExterno__c,
                ClicksignIDExterno__c
            FROM ClicksignQualificacao__c
            WHERE ClicksignSignatario__c IN :signatarioIds
        ]) {
            qualificacaoBySignatario.put(
                qualificacao.ClicksignSignatario__c,
                qualificacao
            );
        }

        // Autenticação
        for (ClicksignAutenticacao__c autenticacao : [
            SELECT
                Id,
                ClicksignSignatario__c,
                ClicksignAuth__c,
                ClicksignIDExterno__c
            FROM ClicksignAutenticacao__c
            WHERE ClicksignSignatario__c IN :signatarioIds
        ]) {
            autenticacaoBySignatario.put(
                autenticacao.ClicksignSignatario__c,
                autenticacao
            );
        }

        // Rubrica (busca para todos - signatário sem rubrica simplesmente não aparece no mapa)
        for (ClicksignRubrica__c rubrica : [
            SELECT
                Id,
                ClicksignSignatario__c,
                ClicksignPages__c,
                ClicksignIDExterno__c
            FROM ClicksignRubrica__c
            WHERE ClicksignSignatario__c IN :signatarioIds
        ]) {
            rubricaBySignatario.put(
                rubrica.ClicksignSignatario__c,
                rubrica
            );
        }

        // ============================================================
        // INTEGRAÇÃO
        // ============================================================

        for (ClicksignSignatario__c signatario : signatarios) {

            try {

                if (!signatario.ClicksignIntegrar__c) {
                    continue;
                }

                // Busca os requisitos relacionados ao signatário
                ClicksignQualificacao__c qualificacao = qualificacaoBySignatario.get(signatario.Id);

                ClicksignAutenticacao__c autenticacao = autenticacaoBySignatario.get(signatario.Id);

                ClicksignRubrica__c rubrica = rubricaBySignatario.get(signatario.Id);

                Boolean temRequisitosCompletos =
                    signatario.ClicksignInsercaoLote__c &&
                    qualificacao != null &&
                    autenticacao != null;

                // Já foi enviado no bulk numa tentativa anterior?
                // (carimbamos ClicksignIDExterno__c dos requisitos com
                // o ID do signatário quando o bulk dá certo — a
                // Clicksign não devolve ID por requisito individual)
                Boolean requisitoPendente =
                    temRequisitosCompletos &&
                    (
                        String.isBlank(qualificacao.ClicksignIDExterno__c) ||
                        String.isBlank(autenticacao.ClicksignIDExterno__c)
                    );

                String externalId =
                    signatario.ClicksignIDExterno__c;

                // ======================================================
                // CRIAR SIGNATÁRIO (SE AINDA NÃO EXISTE)
                // ======================================================

                if (String.isBlank(externalId)) {

                    CalloutDTO result = ClicksignRequest.postSigner(
                        signatario.ClicksignEnvelope__r.ClicksignIDExterno__c,
                        signatario.Name,
                        signatario.ClicksignEmail__c,
                        signatario.ClicksignPhone_number__c,
                        signatario.ClicksignBirthday__c,
                        signatario.ClicksignDocumentation__c,
                        signatario.ClicksignHas_documentation__c,
                        signatario.ClicksignLocation_required_enabled__c,
                        signatario.ClicksignRefusable__c,
                        Integer.valueOf(signatario.ClicksignGroup__c)
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando signatário')
                        .setApexClass('ClicksignSignatarioUpdateService')
                        .setApexMethod('integrateClicksignSignatarios')
                        .setClicksignSignatario(signatario.Id)
                        .setEndpoint(result.endpoint)
                        .setMethod(result.method)
                        .setRequestBody( result.request != null ? result.request.getBody() : null )
                        .setResponseBody(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .add();

                    // Se não criou o signatário, não tenta criar requisitos
                    if (!result.success) {

                        // ==============================================
                        // 429 DA CLICKSIGN: REAGENDA ESTE SIGNATÁRIO
                        // ==============================================
                        //
                        // Como ClicksignIDExterno__c continua vazio, um
                        // retry completo (criar signatário + requisitos)
                        // é seguro — nada foi criado na Clicksign ainda.
                        //
                        // ==============================================

                        if (result.statusCode == 429) {

                            signatarioIdsParaRetry.add(
                                signatario.Id
                            );
                        }

                        continue;
                    }

                    // ==================================================
                    // OBTÉM ID EXTERNO DO SIGNATÁRIO
                    // ==================================================

                    Map<String, Object> res = (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                    externalId = (String)((Map<String, Object>)res.get('data')).get('id');

                    if (String.isBlank(externalId)) {
                        throw new CalloutException(
                            'ID do signatário não retornado'
                        );
                    }

                    updates.add(
                        new ClicksignSignatario__c(
                            Id = signatario.Id,
                            ClicksignIDExterno__c = externalId
                        )
                    );
                }

                // ======================================================
                // CRIAR REQUISITOS EM LOTE (SE AINDA PENDENTE)
                // ======================================================
                //
                // Roda tanto para signatário recém-criado agora quanto
                // para um que já existia de uma tentativa anterior mas
                // cujo bulk de requisitos ainda não tinha sido enviado
                // com sucesso (ex.: bateu 429 da última vez).
                //
                // ======================================================

                if (requisitoPendente) {

                    String documentoExternalId =
                        qualificacao.ClicksignDocumento__r.ClicksignIDExterno__c;

                    String role =
                        qualificacao.ClicksignRole__c;

                    String auth =
                        autenticacao.ClicksignAuth__c;

                    String pages =
                        rubrica != null
                            ? rubrica.ClicksignPages__c
                            : '';

                    CalloutDTO resultBulkRequirements =
                        ClicksignRequest.postBulkRequirements(
                            signatario.ClicksignEnvelope__r.ClicksignIDExterno__c,
                            documentoExternalId,
                            externalId,
                            role,
                            auth,
                            pages
                        );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando requisitos do signatário')
                        .setApexClass('ClicksignSignatarioUpdateService')
                        .setApexMethod('integrateClicksignSignatarios')
                        .setClicksignSignatario(signatario.Id)
                        .setEndpoint(resultBulkRequirements.endpoint)
                        .setMethod(resultBulkRequirements.method)
                        .setRequestBody(resultBulkRequirements.request != null ? resultBulkRequirements.request.getBody() : null)
                        .setResponseBody(resultBulkRequirements.responseBody)
                        .setStatusCode(resultBulkRequirements.statusCode)
                        .setDurationMs(resultBulkRequirements.durationMs)
                        .setExecutedAt(resultBulkRequirements.executedAt)
                        .setSuccess(resultBulkRequirements.success)
                        .add();

                    if (resultBulkRequirements.success) {

                        // ==============================================
                        // MARCA COMO "NÃO PENDENTE"
                        // ==============================================
                        //
                        // A Clicksign não devolve ID externo por
                        // requisito no bulk — carimbamos o ID do
                        // SIGNATÁRIO pra sinalizar que já foi enviado.
                        //
                        // ==============================================

                        qualificacaoUpdates.add(
                            new ClicksignQualificacao__c(
                                Id = qualificacao.Id,
                                ClicksignIDExterno__c = externalId
                            )
                        );

                        autenticacaoUpdates.add(
                            new ClicksignAutenticacao__c(
                                Id = autenticacao.Id,
                                ClicksignIDExterno__c = externalId
                            )
                        );

                        if (rubrica != null) {

                            rubricaUpdates.add(
                                new ClicksignRubrica__c(
                                    Id = rubrica.Id,
                                    ClicksignIDExterno__c = externalId
                                )
                            );
                        }

                    } else if (resultBulkRequirements.statusCode == 429) {

                        // ==============================================
                        // 429 NOS REQUISITOS: REAGENDA O SIGNATÁRIO
                        // ==============================================
                        //
                        // O signatário já existe (externalId
                        // preenchido) — o calculateSignatarios() do
                        // rate limiter detecta sozinho, na próxima
                        // passada, que só falta o bulk de requisitos e
                        // NÃO tenta recriar o signatário.
                        //
                        // ==============================================

                        signatarioIdsParaRetry.add(
                            signatario.Id
                        );
                    }
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro signatário')
                    .setApexClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('integrateClicksignSignatarios')
                    .setClicksignSignatario(signatario.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(
                        e.getStackTraceString()
                    )
                    .add();
            }
        }

        // ============================================================
        // UPDATE DOS SIGNATÁRIOS
        // ============================================================

        if (!updates.isEmpty()) {

            TriggerHandler.bypass(
                'ClicksignSignatarioTriggerHandler'
            );

            try {
                update updates;
            } finally {
                TriggerHandler.clearBypass(
                    'ClicksignSignatarioTriggerHandler'
                );
            }
        }

        // ============================================================
        // UPDATE DOS REQUISITOS (MARCA COMO ENVIADO)
        // ============================================================
        //
        // ClicksignQualificacaoTriggerHandler,
        // ClicksignAutenticacaoTriggerHandler e
        // ClicksignRubricaTriggerHandler enfileiram integração própria
        // sempre que ClicksignIntegrar__c = true — independente do
        // ClicksignIDExterno__c. Sem bypass, este update dispararia
        // uma integração individual duplicada por cima do bulk que
        // acabou de rodar.
        //
        // ============================================================

        if (
            !qualificacaoUpdates.isEmpty() ||
            !autenticacaoUpdates.isEmpty() ||
            !rubricaUpdates.isEmpty()
        ) {

            TriggerHandler.bypass('ClicksignQualificacaoTriggerHandler');
            TriggerHandler.bypass('ClicksignAutenticacaoTriggerHandler');
            TriggerHandler.bypass('ClicksignRubricaTriggerHandler');

            try {

                if (!qualificacaoUpdates.isEmpty()) {
                    update qualificacaoUpdates;
                }

                if (!autenticacaoUpdates.isEmpty()) {
                    update autenticacaoUpdates;
                }

                if (!rubricaUpdates.isEmpty()) {
                    update rubricaUpdates;
                }

            } finally {

                TriggerHandler.clearBypass('ClicksignQualificacaoTriggerHandler');
                TriggerHandler.clearBypass('ClicksignAutenticacaoTriggerHandler');
                TriggerHandler.clearBypass('ClicksignRubricaTriggerHandler');
            }
        }

        // ============================================================
        // REAGENDA SIGNATÁRIOS QUE BATERAM 429
        // ============================================================

        if (!signatarioIdsParaRetry.isEmpty()) {

            ClicksignRateLimitRetryScheduler.scheduleRetry(
                signatarioIdsParaRetry,
                'SIGNATARIO',
                false,
                System.now().addSeconds(11),
                null,
                null
            );
        }

        logger.doInsert();
    }


    public static void deleteClicksignSignatarios(
        List<Id> signatarioIds,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdBySignatarioId
    ) {

        Logger logger = new Logger();

        if (signatarioIds == null || signatarioIds.isEmpty()) {
            return;
        }

        for (Id signatarioId : signatarioIds) {

            try {

                String signatarioExternalId =
                    signatarioExternalIdById != null
                        ? signatarioExternalIdById.get(signatarioId)
                        : null;

                if (String.isBlank(signatarioExternalId)) {
                    continue;
                }

                String envelopeExternalId =
                    envelopeExternalIdBySignatarioId != null
                        ? envelopeExternalIdBySignatarioId.get(signatarioId)
                        : null;

                if (String.isBlank(envelopeExternalId)) {
                    continue;
                }

                CalloutDTO result =
                    ClicksignRequest.deleteSigner(
                        envelopeExternalId,
                        signatarioExternalId
                    );

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Delete signatário')
                    .setApexClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('deleteClicksignSignatarios')
                    .setClicksignSignatario(signatarioId)
                    .setEndpoint(result.endpoint)
                    .setMethod(result.method)
                    .setRequestBody(
                        result.request != null
                            ? result.request.getBody()
                            : null
                    )
                    .setResponseBody(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setSuccess(result.success)
                    .add();

            } catch (Exception e) {

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro delete signatário')
                    .setApexClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('deleteClicksignSignatarios')
                    .setClicksignSignatario(signatarioId)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(
                        e.getStackTraceString()
                    )
                    .add();
            }
        }

        logger.doInsert();
    }
}