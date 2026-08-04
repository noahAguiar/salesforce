public class ClicksignSignatarioUpdateService {

    public static void integrateClicksignSignatarios(List<ClicksignSignatario__c> signatarios){

        Logger logger = new Logger();

        List<ClicksignSignatario__c> updates = new List<ClicksignSignatario__c>();

        // cache documentos por envelope (evita SOQL no loop)
        Map<String, String> envelopeToDocumentMap = new Map<String, String>();

        Set<String> envelopeIds = new Set<String>();

        for (ClicksignSignatario__c s : signatarios) {
            if (s.Envelope__r != null && s.Envelope__r.Envelope_id__c != null) {
                envelopeIds.add(s.Envelope__r.Envelope_id__c);
            }
        }

        if (!envelopeIds.isEmpty()) {
            for (ClicksignDocumento__c doc : [
                SELECT Document_id__c, Envelope__r.Envelope_id__c
                FROM ClicksignDocumento__c
                WHERE Envelope__r.Envelope_id__c IN :envelopeIds
                ORDER BY CreatedDate DESC
            ]) {
                // pega o mais recente por envelope
                if (!envelopeToDocumentMap.containsKey(doc.Envelope__r.Envelope_id__c)) {
                    envelopeToDocumentMap.put(
                        doc.Envelope__r.Envelope_id__c,
                        doc.Document_id__c
                    );
                }
            }
        }

        for (ClicksignSignatario__c signatario : signatarios){

            try{
                CalloutDTO result;
                CalloutDTO result2;

                // ======================================
                // CRIAR SIGNATARIO
                // ======================================
                if (String.isBlank(signatario.Signer_id__c) && signatario.Integrar__c){

                    Map<String, Object> communicateEvents = new Map<String, Object>();

                    if (String.isNotBlank(signatario.communicateEvents__c)) {
                        communicateEvents = (Map<String, Object>)
                            JSON.deserializeUntyped(signatario.communicateEvents__c);
                    }

                    String documentId = envelopeToDocumentMap.get(
                        signatario.Envelope__r.Envelope_id__c
                    );

                    result = ClicksignRequest.postSigner(
                        signatario.Envelope__r.Envelope_id__c,
                        signatario.Name,
                        signatario.Email__c,
                        signatario.Phone_number__c,
                        signatario.Birthday__c,
                        signatario.Documentation__c,
                        signatario.Has_documentation__c,
                        signatario.Location_required_enabled__c,
                        signatario.Refusable__c,
                        Integer.valueOf(signatario.Group__c),
                        communicateEvents
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando signatário')
                        .setClass('ClicksignSignatarioUpdateService')
                        .setApexMethod('integrateClicksignSignatarios')
                        .setClicksignSignatario(signatario.Id)
                        .setEndpoint(result.endpoint)
                        .setMethod(result.method)
                        .setRequestBody(result.request != null ? result.request.getBody() : null)
                        .setResponseBody(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .add();

                    if (!result.success) continue;

                    Map<String, Object> res =
                        (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                    String externalId =
                        (String) ((Map<String, Object>) res.get('data')).get('id');

                    if (String.isBlank(externalId)) {
                        throw new CalloutException('ID do signatário não retornado');
                    }

                    // REQUIREMENTS
                    result2 = ClicksignRequest.postBulkRequirements(
                        signatario.Envelope__r.Envelope_id__c,
                        documentId,
                        externalId,
                        signatario.Role__c,
                        signatario.Auth__c,
                        'all'
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Requirements signatário')
                        .setClass('ClicksignSignatarioUpdateService')
                        .setApexMethod('integrateClicksignSignatarios')
                        .setClicksignSignatario(signatario.Id)
                        .setEndpoint(result2.endpoint)
                        .setMethod(result2.method)
                        .setRequestBody(result2.request != null ? result2.request.getBody() : null)
                        .setResponseBody(result2.responseBody)
                        .setStatusCode(result2.statusCode)
                        .setDurationMs(result2.durationMs)
                        .setExecutedAt(result2.executedAt)
                        .setSuccess(result2.success)
                        .add();

                    // acumula update
                    updates.add(new ClicksignSignatario__c(
                        Id = signatario.Id,
                        Signer_id__c = externalId
                    ));
                }

                // ======================================
                // DELETAR SIGNATARIO
                // ======================================
                else if (!String.isBlank(signatario.Signer_id__c) && signatario.DeletarSignatario__c){

                    result = ClicksignRequest.deleteSigner(
                        signatario.Envelope__r.Envelope_id__c,
                        signatario.Signer_id__c
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Delete signatário')
                        .setClass('ClicksignSignatarioUpdateService')
                        .setApexMethod('integrateClicksignSignatarios')
                        .setClicksignSignatario(signatario.Id)
                        .setEndpoint(result.endpoint)
                        .setMethod(result.method)
                        .setRequestBody(result.request != null ? result.request.getBody() : null)
                        .setResponseBody(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .add();

                    if (!result.success) continue;

                    updates.add(new ClicksignSignatario__c(
                        Id = signatario.Id,
                        DeletarSignatario__c = false,
                        Integrar__c = false,
                        Signer_id__c = null
                    ));
                }

            } catch (Exception e){

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro signatário')
                    .setClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('integrateClicksignSignatarios')
                    .setClicksignSignatario(signatario.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }

        // ======================================
        // DML ÚNICO
        // ======================================
        if (!updates.isEmpty()){
            TriggerHandler.bypass('ClicksignSignatarioTriggerHandler');
            update updates;
            TriggerHandler.clearBypass('ClicksignSignatarioTriggerHandler');
        }

        // ======================================
        // LOGGER FINAL
        // ======================================
        logger.doInsert();
    }
}