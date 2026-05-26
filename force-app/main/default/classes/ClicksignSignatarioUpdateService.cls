public class ClicksignSignatarioUpdateService {

    public static void integrateClicksignSignatario(Id clicksignSignatarioId){

        Logger logger = new Logger();

        ClicksignSignatario__c signatario =
            ClicksignSignatarioDAO.getInstance().getById(clicksignSignatarioId);

        try{
            CalloutDTO result;
            CalloutDTO result2;

            /* =====================================================
               1 - CRIAR SIGNATARIO NA CLICKSIGN
               ===================================================== */
            if(String.isBlank(signatario.Signer_id__c) && signatario.integrar__c){

                Map<String, Object> communicateEvents = new Map<String, Object>();

                if (String.isNotBlank(signatario.communicateEvents__c)) {
                    communicateEvents = (Map<String, Object>)
                        JSON.deserializeUntyped(signatario.communicateEvents__c);
                }

                ClicksignDocumento__c doc = [
                    SELECT Id, Document_id__c
                    FROM ClicksignDocumento__c
                    WHERE envelope__r.envelope_id__c = :signatario.envelope__r.envelope_id__c
                    ORDER BY CreatedDate DESC
                    LIMIT 1
                ];

                String documentId = doc.Document_id__c;

                result = ClicksignRequest.postSigner(
                    signatario.envelope__r.envelope_id__c,
                    signatario.name,
                    signatario.email__c,
                    signatario.Phone_number__c,
                    signatario.birthday__c,
                    signatario.documentation__c,
                    signatario.Has_documentation__c,
                    signatario.Location_required_enabled__c,
                    signatario.refusable__c,
                    Integer.valueOf(signatario.Group__c),
                    communicateEvents
                );

                // LOG SIGNER
                logger
                    .setIntegrationName('Clicksign')
                    .setClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('integrateClicksignSignatario')
                    .setClicksignSignatario(clicksignSignatarioId)
                    .setEndpoint(result.endpoint)
                    .setRequestMethod(result.method)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setResponse(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setOperation(result.operation)
                    .setSuccess(result.success)
                    .add();

                if(!result.success){
                    logger.doInsert();
                    return;
                }

                // parse resposta
                Map<String, Object> fullResponse =
                    (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                Map<String, Object> data =
                    (Map<String, Object>) fullResponse.get('data');

                String signatarioExternalId = (String) data.get('id');

                if (String.isBlank(signatarioExternalId)) {
                    throw new CalloutException('ID do signatario não retornado');
                }

                // ===== REQUIREMENTS =====
                result2 = ClicksignRequest.postBulkRequirements(
                    signatario.envelope__r.envelope_id__c,
                    documentId,
                    signatarioExternalId,
                    signatario.role__c,
                    signatario.auth__c,
                    '0'
                );

                logger
                    .setIntegrationName('Clicksign')
                    .setClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('integrateClicksignSignatario')
                    .setClicksignSignatario(clicksignSignatarioId)
                    .setEndpoint(result2.endpoint)
                    .setRequestMethod(result2.method)
                    .setRequest(result2.request != null ? result2.request.getBody() : null)
                    .setResponse(result2.responseBody)
                    .setStatusCode(result2.statusCode)
                    .setDurationMs(result2.durationMs)
                    .setExecutedAt(result2.executedAt)
                    .setOperation(result2.operation)
                    .setSuccess(result2.success)
                    .add();

                // UPDATE
                TriggerHandler.bypass('ClicksignSignatarioTriggerHandler');

                update new ClicksignSignatario__c(
                    Id = signatario.Id,
                    Signer_id__c = signatarioExternalId
                );

                TriggerHandler.clearBypass('ClicksignSignatarioTriggerHandler');

                logger.doInsert();
            }

            /* =====================================================
               2 - DELETAR SIGNATARIO
               ===================================================== */
            else if(!String.isBlank(signatario.Signer_id__c) && signatario.DeletarSignatario__c){

                result = ClicksignRequest.deleteSigner(
                    signatario.envelope__r.envelope_id__c,
                    signatario.Signer_id__c
                );

                // LOG DELETE
                logger
                    .setIntegrationName('Clicksign')
                    .setClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('integrateClicksignSignatario')
                    .setClicksignSignatario(clicksignSignatarioId)
                    .setEndpoint(result.endpoint)
                    .setRequestMethod(result.method)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setResponse(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setOperation(result.operation)
                    .setSuccess(result.success)
                    .add();

                if(!result.success){
                    logger.doInsert();
                    return;
                }

                TriggerHandler.bypass('ClicksignSignatarioTriggerHandler');

                update new ClicksignSignatario__c(
                    Id = signatario.Id,
                    DeletarSignatario__c = false,
                    integrar__c = false,
                    Signer_id__c = null
                );

                TriggerHandler.clearBypass('ClicksignSignatarioTriggerHandler');

                logger.doInsert();
            }
        }
        catch (Exception e){

            logger
                .setIntegrationName('Clicksign')
                .setClass('ClicksignSignatarioUpdateService')
                .setApexMethod('integrateClicksignSignatario')
                .setClicksignSignatario(clicksignSignatarioId)
                .setSuccess(false)
                .setMessage(e.getMessage())
                .setexceptionStackTrace(e.getStackTraceString())
                .add();

            logger.doInsert();
        }
    }
}