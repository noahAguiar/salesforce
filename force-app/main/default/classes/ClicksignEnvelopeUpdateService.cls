public class ClicksignEnvelopeUpdateService {

    public static void integrateClicksignEnvelope(Id clicksignEnvelopeId) {

        Logger logger = new Logger();
        logger
            .setClass('ClicksignEnvelopeUpdateService')
            .setApexMethod('integrateClicksignEnvelope')
            .setClicksignEnvelope(clicksignEnvelopeId);

        ClicksignEnvelope__c envelope =
            ClicksignEnvelopeDAO.getInstance().getById(clicksignEnvelopeId);

        try {

            CalloutDTO result;

            // =====================================================
            // 1 - ANEXAR DOCUMENTO PRINCIPAL
            // =====================================================
            if (!envelope.AtivarEnvelope__c) {

                Map<String, Object> envelopePayload = toClicksignEnvelopePayload(envelope);

                result = ClicksignRequest.postSingleEnvelope(
                    envelopePayload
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


                if (result.success) {

                    // Parse do JSON
                    
                    ClicksignResponseDTO.PostEnvelope response =
                        (ClicksignResponseDTO.PostEnvelope)
                        JSON.deserialize(result.responseBody, ClicksignResponseDTO.PostEnvelope.class);

                    String externalId = response.uuid;


                    if (String.isBlank(response.uuid)) {
                        throw new CalloutException('UUID do envelope não retornado pela Clicksign');
                    }

                    TriggerHandler.bypass('ClicksignEnvelopeTriggerHandler');
                    update new ClicksignEnvelope__c(
                        Id = envelope.Id,
                        Envelope_id__c = response.uuid
                    );
                    TriggerHandler.clearBypass('ClicksignEnvelopeTriggerHandler');

                    logger.setSuccess(true);

                } else {
                    logger.setSuccess(false);
                }

                logger.doInsert();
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
    // =====================================================
    // Utilitários
    // =====================================================

}