public class D4SignEnvelopeUpdateService {

    public static void integrateD4SignEnvelopes(List<D4SignEnvelope__c> envs) {

        Logger logger = new Logger();

        List<D4SignEnvelope__c> updates = new List<D4SignEnvelope__c>();

        for (D4SignEnvelope__c env : envs) {

            try {

                CalloutDTO result;
                CalloutDTO result2;

                // ======================================
                // 1 - ENVIO PARA ASSINATURA
                // ======================================
                if (env.D4SignIntegrar__c && env.D4SignComandos__c == 'Ativar' && env.D4SignStatus__c == 'draft') {

                    String signLimitDate =
                        formatDateToDDMMYYYY(env.D4SignSign_limit_date__c);

                    result = D4signRequest.sendDocumentForSignature(
                        env.D4SignDocumento__r.D4SignUuid_document__c,
                        env.D4SignSkip_email__c,
                        env.D4signWorkFlow__c,
                        env.D4SignMessage__c,
                        signLimitDate
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Enviar para assinatura')
                        .setApexClass('D4SignEnvelopeUpdateService')
                        .setApexMethod('integrateD4SignEnvelopes')
                        .setD4SignEnvelope(env.Id)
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

                    result2 = D4signRequest.createWebhook(
                        env.D4SignDocumento__r.D4SignUuid_document__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Criar webhook')
                        .setApexClass('D4SignEnvelopeUpdateService')
                        .setApexMethod('integrateD4SignEnvelopes')
                        .setD4SignEnvelope(env.Id)
                        .setEndpoint(result2.endpoint)
                        .setMethod(result2.method)
                        .setRequestBody(result2.request != null ? result2.request.getBody() : null)
                        .setResponseBody(result2.responseBody)
                        .setStatusCode(result2.statusCode)
                        .setDurationMs(result2.durationMs)
                        .setExecutedAt(result2.executedAt)
                        .setSuccess(result2.success)
                        .add();

                    if (!result2.success) continue;

                    updates.add(new D4SignEnvelope__c(
                        Id = env.Id,
                        D4SignComandos__c = '',
                        D4SignStatus__c = 'running',
                        D4SignIntegrar__c = false
                    ));
                }

                // ======================================
                // 2 - REENVIO DE LINK
                // ======================================
                else if (env.D4SignIntegrar__c && env.D4SignComandos__c == 'Reenviar para assinatura') {

                    String destino =
                        env.D4SignSignatario__r.D4SignEnvio__c == 'email'
                            ? env.D4SignSignatario__r.D4SignEmail__c
                            : env.D4SignSignatario__r.D4SignSms_number__c;

                    result = D4signRequest.resendLinkDocument(
                        env.D4SignDocumento__r.D4SignUuid_document__c,
                        destino,
                        env.D4SignSignatario__r.D4SignKey_signer__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Reenviar link')
                        .setApexClass('D4SignEnvelopeUpdateService')
                        .setApexMethod('integrateD4SignEnvelopes')
                        .setD4SignEnvelope(env.Id)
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

                    updates.add(new D4SignEnvelope__c(
                        Id = env.Id,
                        D4SignComandos__c = '',
                        D4SignIntegrar__c = false
                    ));
                }

                // ======================================
                // 3 - CANCELAR DOCUMENTO
                // ======================================
                else if (env.D4SignIntegrar__c && env.D4SignComandos__c == 'Cancelar documento') {

                    result = D4signRequest.cancelDocument(
                        env.D4SignDocumento__r.D4SignUuid_document__c,
                        env.D4SignMotivoCancelamento__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Cancelar documento')
                        .setApexClass('D4SignEnvelopeUpdateService')
                        .setApexMethod('integrateD4SignEnvelopes')
                        .setD4SignEnvelope(env.Id)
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

                    updates.add(new D4SignEnvelope__c(
                        Id = env.Id,
                        D4SignComandos__c = '',
                        D4SignStatus__c = 'canceled',
                        D4SignIntegrar__c = false
                    ));

                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('D4sign')
                    .setOperation('Erro envelope')
                    .setApexClass('D4SignEnvelopeUpdateService')
                    .setApexMethod('integrateD4SignEnvelopes')
                    .setD4SignEnvelope(env.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }

        // ======================================
        // DML ÚNICO
        // ======================================
        if (!updates.isEmpty()) {
            TriggerHandler.bypass('D4SignEnvelopeTriggerHandler');
            update updates;
            TriggerHandler.clearBypass('D4SignEnvelopeTriggerHandler');
        }

        // ======================================
        // LOGGER FINAL
        // ======================================
        logger.doInsert();
    }

    // ======================================
    // UTIL
    // ======================================
    private static String formatDateToDDMMYYYY(Date d) {
        if (d == null) return null;

        return
            twoDigits(d.day()) + '-' +
            twoDigits(d.month()) + '-' +
            String.valueOf(d.year());
    }

    private static String twoDigits(Integer n) {
        return n < 10 ? '0' + String.valueOf(n) : String.valueOf(n);
    }
}