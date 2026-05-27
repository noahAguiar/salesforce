public class ClicksignEnvelopeUpdateService {

    public static void integrateClicksignEnvelope(Id clicksignEnvelopeId) {

        Logger logger = new Logger();
        logger
            .setIntegrationName('Clicksign')
            .setClass('ClicksignEnvelopeUpdateService')
            .setApexMethod('integrateClicksignEnvelope')
            .setClicksignEnvelope(clicksignEnvelopeId);

        ClicksignEnvelope__c envelope =
            ClicksignEnvelopeDAO.getInstance().getById(clicksignEnvelopeId);

        try {
            CalloutDTO result;
            CalloutDTO result2;

            String pastaId = ( envelope.pasta__c != null? envelope.pasta__r.Folder_Id__c : '');

            /* =====================================================
               1 - CRIAR ENVELOPE NA CLICKSIGN
               ===================================================== */
            if (String.isBlank(envelope.Envelope_id__c) && envelope.EnviarEnvelope__c) {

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
                    .setEndpoint(result.endpoint)
                    .setRequestMethod(result.method)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setResponse(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setOperation(result.operation);

                if (!result.success) {
                    logger.setSuccess(false).doInsert();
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
                    Envelope_id__c = envelopeExternalId,
                    EnviarEnvelope__c = false
                );
                TriggerHandler.clearBypass('ClicksignEnvelopeTriggerHandler');

                logger.setSuccess(true).doInsert();
            }

            /* =====================================================
               2 - ATUALIZAR ENVELOPE NA CLICKSIGN
               ===================================================== */
            else if (envelope.AtivarEnvelope__c) {

                result = ClicksignRequest.patchEnvelope(
                    envelope.Envelope_id__c,
                    envelope.Name,
                    envelope.Default_subject__c,
                    envelope.Default_message__c,
                    envelope.Locale__c,
                    envelope.Auto_close__c,
                    envelope.Remind_interval__c,
                    envelope.Block_after_refusal__c,
                    envelope.Status__c,
                    pastaId
                );

                logger
                    .setEndpoint(result.endpoint)
                    .setRequestMethod(result.method)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setResponse(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setOperation(result.operation)
                    .setSuccess(result.success)

                if (!result.success) {
                    logger.setSuccess(false).doInsert();
                    return;
                }

                // SE ATIVOU COM SUCESSO, CRIAR NOTIFICAÇÃO PARA O PRIMEIRO SIGNATÁRIO DE ACORDO COM A ORDEM DE ASSINATURA
                // PENDENTE

                TriggerHandler.bypass('ClicksignEnvelopeTriggerHandler');
                update new ClicksignEnvelope__c(
                    Id = envelope.Id,
                    Fase__c = 'Aguardando signatários'
                );
                TriggerHandler.clearBypass('ClicksignEnvelopeTriggerHandler');

                logger.setSuccess(true).doInsert();


            }
        }
        catch (Exception e) {
            logger
                .setSuccess(false)
                .setMessage(e.getMessage())
                .setexceptionStackTrace(e.getStackTraceString())
                .doInsert();
        }
    }
}