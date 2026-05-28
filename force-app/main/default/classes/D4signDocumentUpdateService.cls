public class D4signDocumentUpdateService {

    // @future(callout=true)
    public static void integrateD4signDocument(Id d4signDocumentId) {

        Logger logger = new Logger();

        D4signDocument__c doc =
            D4signDocumentDAO.getInstance().getById(d4signDocumentId);

        try {

            CalloutDTO result;
            CalloutDTO result2;
            
            // =====================================================
            // 1 - ENVIO PARA ASSINATURA
            // =====================================================
            if (doc.Integrar__c && doc.ativar__c) { // se é para enviar para assinatura chama sendDocumentForSignatura

                String signLimitDate =
                    formatDateToDDMMYYYY(doc.sign_limit_date__c);

                result = D4signRequest.sendDocumentForSignature(
                    doc.D4sign_BinaryFile__r.documentId__c,
                    doc.D4sign_skip_email__c,
                    doc.D4signWorkFlow__c,
                    doc.D4sign_message__c,
                    signLimitDate
                );
                
                // LOG ENVIO PARA ASSINATURA
                        logger
                            .setIntegrationName('D4sign')
                            .setClass('D4signDocumentUpdateService')
                            .setApexMethod('integrateD4signDocument')
                            .setD4signDocument(d4signDocumentId)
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
                    logger.setSuccess(false).doInsert();
                    return;
                }

                result2 = D4signRequest.createWebhook(
                    doc.D4sign_BinaryFile__r.documentId__c
                );

                // LOG CRIAÇÃO DE WEBHOOK
                logger
                    .setIntegrationName('D4sign')
                    .setClass('D4signDocumentUpdateService')
                    .setApexMethod('integrateD4signDocument')
                    .setD4signDocument(d4signDocumentId)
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

                if (!result2.success) {
                    logger.setSuccess(false).doInsert();
                    return;
                }

                TriggerHandler.bypass('D4signDocumentTriggerHandler');
                update new D4signDocument__c(
                    Id = doc.Id,
                    Ativar__c = false,
                    Fase__c = '3 - Aguardando Assinaturas'
                );
                TriggerHandler.clearBypass('D4signDocumentTriggerHandler');

                logger.setSuccess(true);

            // =====================================================
            // 2 - REENVIO DE LINK
            // =====================================================
            } else if(doc.Integrar__c && doc.ReenviarLink__c) { 

                String emailOrWhatsapp =
                    doc.EnviarPara__c == 'Email'
                        ? doc.email__c
                        : doc.whatsapp__c;

                result = D4signRequest.resendLinkDocument(
                    doc.D4sign_BinaryFile__r.documentId__c,
                    emailOrWhatsapp,
                    doc.D4sign_signer__r.D4sign_key_signer__c
                );

                logger
                    .setIntegrationName('D4sign')
                    .setClass('D4signDocumentUpdateService')
                    .setApexMethod('integrateD4signDocument')
                    .setEndpoint(result.endpoint)
                    .setRequestMethod(result.method)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setResponse(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setOperation(result.operation);

                if (result.success) {
                    logger.setSuccess(true);

                    TriggerHandler.bypass('D4signDocumentTriggerHandler');
                    update new D4signDocument__c(
                        Id = doc.Id,
                        ReenviarLink__c = false
                    );
                    TriggerHandler.clearBypass('D4signDocumentTriggerHandler');

                } else {
                    logger.setSuccess(false);
                }


            // =====================================================
            // 3 - CANCELAR DOCUMENTO
            // ===================================================== 
            } else if(doc.Integrar__c && doc.cancelarDocumento__c) { // se o documento já foi enviado para assinatura e estiver marcado para ser cancelado, chama cancelDocument para cancelar o documento na D4sign

                result = D4signRequest.cancelDocument(
                    doc.D4sign_BinaryFile__r.documentId__c,
                    doc.motivo_cancelamento__c
                );

                logger
                    .setIntegrationName('D4sign')
                    .setClass('D4signDocumentUpdateService')
                    .setApexMethod('integrateD4signDocument')
                    .setEndpoint(result.endpoint)
                    .setRequestMethod(result.method)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setResponse(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setOperation(result.operation);

                if (result.success) {
                    logger.setSuccess(true);

                    TriggerHandler.bypass('D4signDocumentTriggerHandler');
                    update new D4signDocument__c(
                        Id = doc.Id,
                        cancelarDocumento__c = false,
                        Fase__c = '6 - Cancelado',
                        Integrar__c = false
                    );
                    TriggerHandler.clearBypass('D4signDocumentTriggerHandler');
                } else {
                    logger.setSuccess(false);
                }
            } else {
                return; // se nenhuma das condições for atendida, não faz nada
            }

            Logger.doInsert();

        } catch (Exception e) {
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
