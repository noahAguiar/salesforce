public class D4signDocumentUpdateService {

    // @future(callout=true)
    public static void integrateD4signDocument(Id d4signDocumentId) {

        Logger logger = new Logger();
        logger
            .setClass('D4signDocumentUpdateService')
            .setApexMethod('integrateD4signDocument')
            .setD4signDocument(d4signDocumentId);

        D4signDocument__c doc =
            D4signDocumentDAO.getInstance().getById(d4signDocumentId);

        try {

            CalloutDTO result;
            
            // =====================================================
            // 1 - ENVIO PARA ASSINATURA
            // =====================================================
            if (!doc.EnviadoAssinatura__c) { // se ainda não foi enviado para assinatura chama sendDocumentForSignatura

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
                    .setRequestMethod(result.method)
                    .setEndpoint(result.endpoint)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setStatusCode(result.statusCode)
                    .setResponse(result.responseBody);

                if (result.statusCode == 200 || result.statusCode == 201) {

                    TriggerHandler.bypass('D4signDocumentTriggerHandler');
                    update new D4signDocument__c(
                        Id = doc.Id,
                        EnviadoAssinatura__c = true,
                        Fase__c = '3 - Aguardando Assinaturas'
                    );
                    TriggerHandler.clearBypass('D4signDocumentTriggerHandler');

                    logger.setStatus('Sucesso');
                } else {
                    logger.setStatus('Erro');
                }

            // =====================================================
            // 2 - REENVIO DE LINK
            // =====================================================
            } else if(doc.EnviarParaAssinatura__c) { // se o documento já foi enviado para assinatura e a opção "Enviar Para Assinatura" estiver marcada, chama resendLinkDocument para reenviar o link de assinatura por email ou whatsapp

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
                    .setRequestMethod(result.method)
                    .setEndpoint(result.endpoint)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setStatusCode(result.statusCode)
                    .setResponse(result.responseBody);

                if (result.statusCode == 200 || result.statusCode == 204) {
                    logger.setStatus('Sucesso');

                    TriggerHandler.bypass('D4signDocumentTriggerHandler');
                    update new D4signDocument__c(
                        Id = doc.Id,
                        EnviarParaAssinatura__c = false
                    );
                    TriggerHandler.clearBypass('D4signDocumentTriggerHandler');

                } else {
                    logger.setStatus('Erro');
                }


            // =====================================================
            // 3 - CANCELAR DOCUMENTO
            // ===================================================== 
            } else if(doc.cancelarDocumento__c) { // se o documento já foi enviado para assinatura e estiver marcado para ser cancelado, chama cancelDocument para cancelar o documento na D4sign

                result = D4signRequest.cancelDocument(
                    doc.D4sign_BinaryFile__r.documentId__c,
                    doc.motivo_cancelamento__c
                );

                logger
                    .setRequestMethod(result.method)
                    .setEndpoint(result.endpoint)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setStatusCode(result.statusCode)
                    .setResponse(result.responseBody);

                if (result.statusCode == 200 || result.statusCode == 204) {
                    logger.setStatus('Sucesso');

                    TriggerHandler.bypass('D4signDocumentTriggerHandler');
                    update new D4signDocument__c(
                        Id = doc.Id,
                        cancelarDocumento__c = false,
                        Fase__c = '6 - Cancelado'
                    );
                    TriggerHandler.clearBypass('D4signDocumentTriggerHandler');
                } else {
                    logger.setStatus('Erro');
                }
            } else {
                return; // se nenhuma das condições for atendida, não faz nada
            }

            Logger.doInsert();

        } catch (Exception e) {
            logger
                .setMessage(e.getMessage() + ' ' + e.getStackTraceString())
                .setStatus('Erro')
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
