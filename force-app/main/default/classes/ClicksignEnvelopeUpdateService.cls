public class ClicksignEnvelopeUpdateService {

    private static AssinaturaDigital__mdt getClicksignSettings() {

        return [
            SELECT
                cryptKey__c,
                host__c,
                uuid_safe__c,
                token__c,
                secret__c
            FROM AssinaturaDigital__mdt
            WHERE DeveloperName = 'Clicksign'
            LIMIT 1
        ];
    }

    public static Set<Id> integrateClicksignEnvelopes(
        List<ClicksignEnvelope__c> envelopes
    ) {

        Logger logger = new Logger();

        List<ClicksignEnvelope__c> updates =
            new List<ClicksignEnvelope__c>();

        Set<Id> envelopesAtivados =
            new Set<Id>();

        AssinaturaDigital__mdt settings =
            getClicksignSettings();

        String pastaId =
            settings.uuid_safe__c != null
                ? settings.uuid_safe__c
                : null;

        for (
            ClicksignEnvelope__c envelope :
            envelopes
        ) {

            try {

                CalloutDTO result;

                // ======================================
                // CRIAR ENVELOPE
                // ======================================
                if (
                    String.isBlank(
                        envelope.ClicksignIDExterno__c
                    ) &&
                    envelope.ClicksignIntegrar__c
                ) {

                    result =
                        ClicksignRequest.postEnvelope(
                            envelope.Name,
                            envelope.ClicksignDefault_subject__c,
                            envelope.ClicksignDefault_message__c,
                            envelope.ClicksignLocale__c,
                            envelope.ClicksignAuto_close__c,
                            envelope.ClicksignRemind_Interval__c,
                            envelope.ClicksignBlock_after_refusal__c,
                            pastaId
                        );

                    logger
                        .setIntegrationName('Clicksign')
                        .setApexClass(
                            'ClicksignEnvelopeUpdateService'
                        )
                        .setApexMethod(
                            'integrateClicksignEnvelopes'
                        )
                        .setClicksignEnvelope(envelope.Id)
                        .setEndpoint(result.endpoint)
                        .setMethod(result.method)
                        .setRequestBody(
                            result.request != null
                                ? result.request.getBody()
                                : null
                        )
                        .setResponseBody(
                            result.responseBody
                        )
                        .setStatusCode(
                            result.statusCode
                        )
                        .setDurationMs(
                            result.durationMs
                        )
                        .setExecutedAt(
                            result.executedAt
                        )
                        .setOperation(
                            result.operation
                        )
                        .setSuccess(
                            result.success
                        )
                        .add();

                    if (!result.success) {
                        continue;
                    }

                    Map<String, Object> res =
                        (Map<String, Object>)
                            JSON.deserializeUntyped(
                                result.responseBody
                            );

                    String externalId =
                        (String)
                            (
                                (Map<String, Object>)
                                    res.get('data')
                            ).get('id');

                    if (
                        !String.isBlank(externalId)
                    ) {

                        updates.add(
                            new ClicksignEnvelope__c(
                                Id = envelope.Id,
                                ClicksignIDExterno__c =
                                    externalId
                            )
                        );
                    }
                }

                // ======================================
                // ATIVAR ENVELOPE
                // ======================================
                else if (
                    envelope.ClicksignIntegrar__c &&
                    !String.isBlank(
                        envelope.ClicksignIDExterno__c
                    ) &&
                    envelope.ClicksignStatus__c != 'running'
                ) {

                    result =
                        ClicksignRequest.patchEnvelope(
                            envelope.ClicksignIDExterno__c,
                            envelope.Name,
                            envelope.ClicksignDefault_subject__c,
                            envelope.ClicksignDefault_message__c,
                            envelope.ClicksignLocale__c,
                            envelope.ClicksignAuto_close__c,
                            envelope.ClicksignRemind_Interval__c,
                            envelope.ClicksignBlock_after_refusal__c,
                            'running',
                            pastaId
                        );

                    logger
                        .setIntegrationName('Clicksign')
                        .setApexClass(
                            'ClicksignEnvelopeUpdateService'
                        )
                        .setApexMethod(
                            'integrateClicksignEnvelopes'
                        )
                        .setClicksignEnvelope(envelope.Id)
                        .setEndpoint(result.endpoint)
                        .setMethod(result.method)
                        .setRequestBody(
                            result.request != null
                                ? result.request.getBody()
                                : null
                        )
                        .setResponseBody(
                            result.responseBody
                        )
                        .setStatusCode(
                            result.statusCode
                        )
                        .setDurationMs(
                            result.durationMs
                        )
                        .setExecutedAt(
                            result.executedAt
                        )
                        .setOperation(
                            result.operation
                        )
                        .setSuccess(
                            result.success
                        )
                        .add();

                    if (!result.success) {
                        continue;
                    }

                    // ======================================
                    // PATCH CONCLUÍDO COM SUCESSO
                    // ======================================

                    envelopesAtivados.add(
                        envelope.Id
                    );

                    updates.add(
                        new ClicksignEnvelope__c(
                            Id = envelope.Id,
                            ClicksignStatus__c = 'running',
                            ClicksignIntegrar__c = false
                        )
                    );
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro')
                    .setApexClass(
                        'ClicksignEnvelopeUpdateService'
                    )
                    .setApexMethod(
                        'integrateClicksignEnvelopes'
                    )
                    .setClicksignEnvelope(
                        envelope.Id
                    )
                    .setSuccess(false)
                    .setErrorMessage(
                        e.getMessage()
                    )
                    .setexceptionStackTrace(
                        e.getStackTraceString()
                    )
                    .add();
            }
        }

        // ======================================
        // DML ÚNICO
        // ======================================
        if (!updates.isEmpty()) {

            TriggerHandler.bypass(
                'ClicksignEnvelopeTriggerHandler'
            );

            try {

                update updates;

            } finally {

                TriggerHandler.clearBypass(
                    'ClicksignEnvelopeTriggerHandler'
                );
            }
        }

        // ======================================
        // LOGGER
        // ======================================
        logger.doInsert();

        return envelopesAtivados;
    }

    public static void deleteClicksignEnvelopes(
        List<ClicksignEnvelope__c> envelopes
    ) {

        Logger logger = new Logger();

        for (
            ClicksignEnvelope__c envelope :
            envelopes
        ) {

            try {

                if (
                    String.isBlank(
                        envelope.ClicksignIDExterno__c
                    )
                ) {
                    continue;
                }

                CalloutDTO result =
                    ClicksignRequest.deleteEnvelope(
                        envelope.ClicksignIDExterno__c
                    );

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation(
                        'Delete envelope'
                    )
                    .setApexClass(
                        'ClicksignEnvelopeUpdateService'
                    )
                    .setApexMethod(
                        'deleteClicksignEnvelopes'
                    )
                    .setClicksignEnvelope(
                        envelope.Id
                    )
                    .setEndpoint(
                        result.endpoint
                    )
                    .setMethod(
                        result.method
                    )
                    .setRequestBody(
                        result.request != null
                            ? result.request.getBody()
                            : null
                    )
                    .setResponseBody(
                        result.responseBody
                    )
                    .setStatusCode(
                        result.statusCode
                    )
                    .setDurationMs(
                        result.durationMs
                    )
                    .setExecutedAt(
                        result.executedAt
                    )
                    .setSuccess(
                        result.success
                    )
                    .add();

            } catch (Exception e) {

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation(
                        'Erro delete envelope'
                    )
                    .setApexClass(
                        'ClicksignEnvelopeUpdateService'
                    )
                    .setApexMethod(
                        'deleteClicksignEnvelopes'
                    )
                    .setClicksignEnvelope(
                        envelope.Id
                    )
                    .setSuccess(false)
                    .setErrorMessage(
                        e.getMessage()
                    )
                    .setexceptionStackTrace(
                        e.getStackTraceString()
                    )
                    .add();
            }
        }
    }
}