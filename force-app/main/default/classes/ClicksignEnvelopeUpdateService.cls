public class ClicksignEnvelopeUpdateService {

    public static void integrateClicksignEnvelope(Id clicksignEnvelopeId) {

        Logger logger = new Logger();

        ClicksignEnvelope__c envelope =
            ClicksignEnvelopeDAO.getInstance().getById(clicksignEnvelopeId);

        try {
            CalloutDTO result;
            CalloutDTO result2;

            String pastaId = ( envelope.pasta__c != null? envelope.pasta__r.Folder_Id__c : '');

            /* =====================================================
               1 - CRIAR ENVELOPE NA CLICKSIGN
               ===================================================== */
            if (String.isBlank(envelope.Envelope_id__c) && envelope.Integrar__c) {

                result = ClicksignRequest.postEnvelope(
                    envelope.Name,
                    envelope.Default_subject__c,
                    envelope.Default_message__c,
                    envelope.Locale__c,
                    envelope.Auto_close__c,
                    envelope.Remind_interval__c,
                    envelope.Block_after_refusal__c,
                    pastaId
                );

                logger
                    .setIntegrationName('Clicksign')
                    .setClass('ClicksignEnvelopeUpdateService')
                    .setApexMethod('integrateClicksignEnvelope')
                    .setClicksignEnvelope(clicksignEnvelopeId)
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

                if (!result.success) {
                    logger.doInsert();
                    return;
                }

                // Parse da resposta
                Map<String, Object> fullResponse =
                    (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                Map<String, Object> data =
                    (Map<String, Object>) fullResponse.get('data');

                String envelopeExternalId = (String) data.get('id');

                if (String.isBlank(envelopeExternalId)) {
                    throw new CalloutException(
                        'ID do envelope não retornado pela Clicksign'
                    );
                }

                TriggerHandler.bypass('ClicksignEnvelopeTriggerHandler');
                update new ClicksignEnvelope__c(
                    Id = envelope.Id,
                    Envelope_id__c = envelopeExternalId
                );
                TriggerHandler.clearBypass('ClicksignEnvelopeTriggerHandler');

                logger.doInsert();
            }

            /* =====================================================
               2 - ATUALIZAR ENVELOPE NA CLICKSIGN
               ===================================================== */
            else if (envelope.AtivarEnvelope__c && envelope.integrar__c) {

                List<ClicksignSignatario__c> signatarios =
                    ClicksignEnvelopeDAO.getInstance().getSignersByEnvelope(clicksignEnvelopeId);

                String SignerId = signatarios[0].signer_Id__c;

                result = ClicksignRequest.patchEnvelope(
                    envelope.Envelope_id__c,
                    envelope.Name,
                    envelope.Default_subject__c,
                    envelope.Default_message__c,
                    envelope.Locale__c,
                    envelope.Auto_close__c,
                    envelope.Remind_interval__c,
                    envelope.Block_after_refusal__c,
                    'running',
                    pastaId
                );

                logger
                    .setIntegrationName('Clicksign')
                    .setClass('ClicksignEnvelopeUpdateService')
                    .setApexMethod('integrateClicksignEnvelope')
                    .setClicksignEnvelope(clicksignEnvelopeId)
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

                if (!result.success) {
                    logger.doInsert();
                    return;
                }

                // SE ATIVOU COM SUCESSO, CRIAR NOTIFICAÇÃO
                result2 = ClicksignRequest.postNotification(
                    envelope.envelope_id__c,
                    SignerId
                );

                logger
                    .setIntegrationName('Clicksign')
                    .setClass('ClicksignEnvelopeUpdateService')
                    .setApexMethod('integrateClicksignEnvelope')
                    .setClicksignEnvelope(clicksignEnvelopeId)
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

                if(!result2.success){
                    logger.doInsert();
                    return;
                }

                TriggerHandler.bypass('ClicksignEnvelopeTriggerHandler');
                update new ClicksignEnvelope__c(
                    Id = envelope.Id,
                    Status__c = 'running',
                    Fase__c = 'Aguardando signatários'
                );
                TriggerHandler.clearBypass('ClicksignEnvelopeTriggerHandler');

                logger.doInsert();


            }
        }
        catch (Exception e) {
            logger
                .setIntegrationName('Clicksign')
                .setClass('ClicksignEnvelopeUpdateService')
                .setApexMethod('integrateClicksignEnvelope')
                .setClicksignEnvelope(clicksignEnvelopeId)
                .setSuccess(false)
                .setMessage(e.getMessage())
                .setexceptionStackTrace(e.getStackTraceString())
                .doInsert();
        }
    }
}