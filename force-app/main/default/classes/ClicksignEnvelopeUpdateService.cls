public class ClicksignEnvelopeUpdateService {

    public static void integrateClicksignEnvelopes(List<ClicksignEnvelope__c> envelopes) {

        Logger logger = new Logger();
        List<ClicksignEnvelope__c> updates = new List<ClicksignEnvelope__c>();

        for (ClicksignEnvelope__c envelope : envelopes) {

            try {

                CalloutDTO result;
                CalloutDTO result2;

                String pastaId = (envelope.Pasta__r != null
                    ? envelope.Pasta__r.Folder_Id__c
                    : null);

                // ======================================
                // CRIAR ENVELOPE
                // ======================================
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
                        .setClicksignEnvelope(envelope.id)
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

                    if (!result.success) continue;

                    Map<String, Object> res =
                        (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                    String externalId =
                        (String) ((Map<String, Object>) res.get('data')).get('id');

                    if (!String.isBlank(externalId)) {
                        updates.add(new ClicksignEnvelope__c(
                            Id = envelope.Id,
                            Envelope_id__c = externalId
                        ));
                    }
                }

                // ======================================
                // ATIVAR ENVELOPE
                // ======================================
                else if (envelope.AtivarEnvelope__c && envelope.Integrar__c) {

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
                        .setClicksignEnvelope(envelope.id)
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

                    if (!result.success) continue;

                    updates.add(new ClicksignEnvelope__c(
                        Id = envelope.Id,
                        Status__c = 'running',
                        Fase__c = 'Aguardando signatários'
                    ));

                    // notificação
                    List<ClicksignSignatario__c> signers =
                        ClicksignEnvelopeDAO.getInstance().getSignersByEnvelope(envelope.Id);

                    if (!signers.isEmpty()) {

                        result2 = ClicksignRequest.postNotification(
                            envelope.Envelope_id__c,
                            signers[0].Signer_id__c
                        );

                        logger
                            .setIntegrationName('Clicksign')
                            .setOperation('Notificação')
                            .setClass('ClicksignEnvelopeUpdateService')
                            .setApexMethod('integrateClicksignEnvelopes')
                            .setClicksignEnvelope(envelope.Id)
                            .setEndpoint(result2.endpoint)
                            .setRequestMethod(result2.method)
                            .setResponse(result2.responseBody)
                            .setStatusCode(result2.statusCode)
                            .setDurationMs(result2.durationMs)
                            .setExecutedAt(result2.executedAt)
                            .setSuccess(result2.success)
                            .add();
                    }
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro')
                    .setClass('ClicksignEnvelopeUpdateService')
                    .setApexMethod('integrateClicksignEnvelopes')
                    .setClicksignEnvelope(envelope.Id)
                    .setSuccess(false)
                    .setMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }

        // DML único (bypass trigger)
        if (!updates.isEmpty()) {
            TriggerHandler.bypass('ClicksignEnvelopeTriggerHandler');
            update updates;
            TriggerHandler.clearBypass('ClicksignEnvelopeTriggerHandler');
        }

        // INSERT DO LOGGER (SEMPRE RODA)
        logger.doInsert();
    }
}