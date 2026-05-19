public class ClicksignDocumentoUpdateService {
    public static void integrateClicksignDocumento(Id clicksignDocumentoId) {
        Logger logger = new Logger();
        logger
            .setClass('ClicksignDocumentoUpdateService')
            .setApexMethod('integrateClicksignDocumento')
            .setClicksignDocumento(clicksignDocumentoId);

        ClicksignDocumento__c documento = 
            ClicksignDocumentoDAO.getInstance().getById(clicksignDocumentoId);

        try{
            CalloutDTO result;
            

            /* =====================================================
               1 - CRIAR DOCUMENTO NA CLICKSIGN
               ===================================================== */
            if(String.IsBlank(documento.ContentDocumentId__c) || documento.Integrar__c == false){
                return;
            }

            if (String.IsBlank(documento.Document_id__c)){

                String base64 = getBase64FromDocument(documento.ContentDocumentId__c);

                result = ClicksignRequest.postDocument(
                    documento.Envelope__r.Envelope_id__c,
                    documento.Name,
                    base64,
                    ''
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
                
                if(!result.success){
                    logger.setSuccess(false).doInsert();
                    return;
                }

                // Parse da resposta
                Map<String, Object> fullResponse =
                    (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                Map<String, Object> data =
                    (Map<String, Object>) fullResponse.get('data');

                String documentoExternalId = (String) data.get('id');

                if (String.isBlank(documentoExternalId)) {
                    throw new CalloutException(
                        'ID do documento não retornado pela Clicksign'
                    );
                }

                TriggerHandler.bypass('ClicksignDocumentoTriggerHandler');
                update new ClicksignEnvelope__c(
                    Id = documento.Id,
                    Documento_id__c = documentoExternalId,
                    EnviarDocumento__c = false
                );
                TriggerHandler.clearBypass('ClicksignDocumentoTriggerHandler');

                logger.setSuccess(true).doInsert();
            }


            /* =====================================================
               2 - ATUALIZAR DOCUMENTO NA CLICKSIGN
               ===================================================== */

            else{
                result = ClicksignRequest.patchDocument(documento.Envelope__r.Envelope_id__c, documento.Document_id__c, documento.Status__c);
                logger
                    .setEndpoint(result.endpoint)
                        .setRequestMethod(result.method)
                        .setRequest(result.request != null ? result.request.getBody() : null)
                        .setResponse(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setOperation(result.operation);
                
                if(!result.success){
                    logger.setSuccess(false).doInsert();
                    return;
                }

                logger.setSuccess(true);
                    TriggerHandler.bypass('ClicksignsignDocumentoTriggerHandler');
                    update new ClicksignDocumento__c(
                        Id = documento.Id,
                        Integrar__c = false
                    );
                    TriggerHandler.clearBypass('ClicksignDocumentoTriggerHandler');
            }
            
        }
    }

    // =====================================================
    // Utilitários
    // =====================================================
    private static String getBase64FromDocument(String contentDocumentId) {
        ContentVersion cv = [
            SELECT VersionData
            FROM ContentVersion
            WHERE ContentDocumentId = :contentDocumentId
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        return EncodingUtil.base64Encode(cv.VersionData);
    }
}