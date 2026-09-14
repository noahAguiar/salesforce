public class ClicksignSignatarioUpdateService {

    public static void integrateClicksignSignatarios(
        List<ClicksignSignatario__c> signatarios
    ) {

        Logger logger = new Logger();

        List<ClicksignSignatario__c> updates =
            new List<ClicksignSignatario__c>();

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
                ClicksignDocumento__r.ClicksignIDExterno__c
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
                ClicksignAuth__c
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
                ClicksignPages__c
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

                CalloutDTO result;
                CalloutDTO resultBulkRequirements;

                // Busca os requisitos relacionados ao signatário
                ClicksignQualificacao__c qualificacao = qualificacaoBySignatario.get(signatario.Id);

                ClicksignAutenticacao__c autenticacao = autenticacaoBySignatario.get(signatario.Id);

                ClicksignRubrica__c rubrica = rubricaBySignatario.get(signatario.Id);

                // ======================================================
                // CRIAR SIGNATÁRIO
                // ======================================================

                if ( String.isBlank(signatario.ClicksignIDExterno__c) && signatario.ClicksignIntegrar__c) {

                    result = ClicksignRequest.postSigner(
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
                        continue;
                    }

                    // ==================================================
                    // OBTÉM ID EXTERNO DO SIGNATÁRIO
                    // ==================================================

                    Map<String, Object> res = (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                    String externalId = (String)((Map<String, Object>)res.get('data')).get('id');

                    if (String.isBlank(externalId)) {
                        throw new CalloutException(
                            'ID do signatário não retornado'
                        );
                    }

                    // ==================================================
                    // CRIAR REQUISITOS EM LOTE
                    // ==================================================

                    /*
                     * Se:
                     *
                     * 1. ClicksignInsercaoLote__c = true
                     * 2. Existir pelo menos um requisito relacionado
                     */

                    if (
                        signatario.ClicksignInsercaoLote__c &&
                        (
                            qualificacao != null &&
                            autenticacao != null 
                        )
                    ) {

                        String documentoExternalId = null;
                        String role = '';
                        String auth = '';
                        String pages = '';

                        if (qualificacao != null) {
                            documentoExternalId = qualificacao.ClicksignDocumento__r.ClicksignIDExterno__c;
                            role = qualificacao.ClicksignRole__c;
                        }

                        if (autenticacao != null) {
                            auth = autenticacao.ClicksignAuth__c;
                        }

                        if (rubrica != null) {
                            pages = rubrica.ClicksignPages__c;
                        }

                        resultBulkRequirements =
                            ClicksignRequest.postBulkRequirements( signatario.ClicksignEnvelope__r.ClicksignIDExterno__c, documentoExternalId, externalId, role, auth, pages );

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
                    }

                    // ==================================================
                    // ACUMULAR UPDATE
                    // ==================================================

                    updates.add(
                        new ClicksignSignatario__c(
                            Id = signatario.Id,
                            ClicksignIDExterno__c = externalId
                        )
                    );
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
            update updates;
        }

        logger.doInsert();
    }


    public static void deleteClicksignSignatarios(List<ClicksignSignatario__c> signatarios, Map<Id, String> envelopeExternalIdBySignatarioId) {

        Logger logger = new Logger();

        for (ClicksignSignatario__c signatario : signatarios) {

            try {

                if ( String.isBlank(signatario.ClicksignIDExterno__c)) {
                    continue;
                }

                String envelopeExternalId = envelopeExternalIdBySignatarioId.get(signatario.Id);

                if (String.isBlank(envelopeExternalId)) {
                    continue;
                }

                CalloutDTO result =
                    ClicksignRequest.deleteSigner(
                        envelopeExternalId,
                        signatario.ClicksignIDExterno__c
                    );

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Delete signatário')
                    .setApexClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('deleteClicksignSignatarios')
                    .setEndpoint(result.endpoint)
                    .setMethod(result.method)
                    .setRequestBody(result.request != null ? result.request.getBody() : null)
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
                    .setClicksignSignatario(signatario.Id)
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