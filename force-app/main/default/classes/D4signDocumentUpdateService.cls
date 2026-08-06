public class D4signDocumentUpdateService {

    public static void integrateD4signDocuments(List<D4signDocument__c> docs) {

        Logger logger = new Logger();

        List<D4signDocument__c> updates = new List<D4signDocument__c>();

        for (D4signDocument__c doc : docs) {

            try {

                CalloutDTO result;
                CalloutDTO result2;

                // ======================================
                // 1 - ENVIO PARA ASSINATURA
                // ======================================
                if (doc.ClicksignIntegrar__c && doc.Ativar__c) {

                    String signLimitDate =
                        formatDateToDDMMYYYY(doc.sign_limit_date__c);

                    result = D4signRequest.sendDocumentForSignature(
                        doc.D4sign_BinaryFile__r.documentId__c,
                        doc.D4sign_skip_email__c,
                        doc.D4signWorkFlow__c,
                        doc.D4sign_message__c,
                        signLimitDate
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Enviar para assinatura')
                        .setApexClass('D4signDocumentUpdateService')
                        .setApexMethod('integrateD4signDocuments')
                        .setD4signDocument(doc.Id)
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
                        doc.D4sign_BinaryFile__r.documentId__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Criar webhook')
                        .setApexClass('D4signDocumentUpdateService')
                        .setApexMethod('integrateD4signDocuments')
                        .setD4signDocument(doc.Id)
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

                    updates.add(new D4signDocument__c(
                        Id = doc.Id,
                        Ativar__c = false,
                        Fase__c = '3 - Aguardando Assinaturas'
                    ));
                }

                // ======================================
                // 2 - REENVIO DE LINK
                // ======================================
                else if (doc.ClicksignIntegrar__c && doc.ReenviarLink__c) {

                    String destino =
                        doc.EnviarPara__c == 'Email'
                            ? doc.Email__c
                            : doc.Whatsapp__c;

                    result = D4signRequest.resendLinkDocument(
                        doc.D4sign_BinaryFile__r.documentId__c,
                        destino,
                        doc.D4sign_signer__r.D4sign_key_signer__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Reenviar link')
                        .setApexClass('D4signDocumentUpdateService')
                        .setApexMethod('integrateD4signDocuments')
                        .setD4signDocument(doc.Id)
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

                    updates.add(new D4signDocument__c(
                        Id = doc.Id,
                        ReenviarLink__c = false
                    ));
                }

                // ======================================
                // 3 - CANCELAR DOCUMENTO
                // ======================================
                else if (doc.ClicksignIntegrar__c && doc.CancelarDocumento__c) {

                    result = D4signRequest.cancelDocument(
                        doc.D4sign_BinaryFile__r.documentId__c,
                        doc.motivo_cancelamento__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Cancelar documento')
                        .setApexClass('D4signDocumentUpdateService')
                        .setApexMethod('integrateD4signDocuments')
                        .setD4signDocument(doc.Id)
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

                    updates.add(new D4signDocument__c(
                        Id = doc.Id,
                        CancelarDocumento__c = false,
                        Fase__c = '6 - Cancelado',
                        ClicksignIntegrar__c = false
                    ));
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('D4sign')
                    .setOperation('Erro documento')
                    .setApexClass('D4signDocumentUpdateService')
                    .setApexMethod('integrateD4signDocuments')
                    .setD4signDocument(doc.Id)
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
            TriggerHandler.bypass('D4signDocumentTriggerHandler');
            update updates;
            TriggerHandler.clearBypass('D4signDocumentTriggerHandler');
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