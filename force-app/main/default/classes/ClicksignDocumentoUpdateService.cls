public class ClicksignDocumentoUpdateService {
    public static void integrateClicksignDocumento(Id clicksignDocumentoId) {
        Logger logger = new Logger();
        logger
            .setIntegrationName('Clicksign')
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
                // String que vem do campo (JSON)
                Map<String, Object> metadata = new Map<String, Object>();

                if (String.isNotBlank(documento.Metadata__c)) {
                    metadata = (Map<String, Object>)
                        JSON.deserializeUntyped(documento.Metadata__c);
                }

                // Chamada do método
                result = ClicksignRequest.postDocument(
                    documento.Envelope__r.Envelope_id__c,
                    documento.Name,
                    base64,
                    metadata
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
                update new ClicksignDocumento__c(
                    Id = documento.Id,
                    Document_id__c = documentoExternalId
                );
                logger.setSuccess(true).doInsert();
                TriggerHandler.clearBypass('ClicksignDocumentoTriggerHandler');
            }


            /* =====================================================
               2 - ATUALIZAR DOCUMENTO NA CLICKSIGN
               ===================================================== */

            else if (documento.CancelarDocumento__c){
                result = ClicksignRequest.patchDocument(documento.Envelope__r.Envelope_id__c, documento.Document_id__c, 'canceled');
                logger
                    .setEndpoint(result.endpoint)
                        .setRequestMethod(result.method)
                        .setRequest(result.request != null ? result.request.getBody() : null)
                        .setResponse(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .setOperation('Cancelando documento na Clicksign');
                
                if(!result.success){
                    logger.setSuccess(false).doInsert();
                    return;
                }

                    TriggerHandler.bypass('ClicksignsignDocumentoTriggerHandler');
                    update new ClicksignDocumento__c(
                        Id = documento.Id,
                        Integrar__c = false,
                        Status__c = 'canceled'
                    );
                    logger.setSuccess(true).doInsert();
                    TriggerHandler.clearBypass('ClicksignDocumentoTriggerHandler');

                    TriggerHandler.bypass('ClicksignEnvelopeTriggerHandler');
                    update new ClicksignEnvelope__c(
                        Id = documento.Envelope__c,
                        Integrar__c = false,
                        Fase__c = 'Cancelado'
                    );
                    TriggerHandler.clearBypass('ClicksignEnvelopeTriggerHandler');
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