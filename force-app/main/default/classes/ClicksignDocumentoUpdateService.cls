public class ClicksignDocumentoUpdateService {

    public static void integrateClicksignDocumentos(List<ClicksignDocumento__c> documentos) {

        Logger logger = new Logger();

        List<ClicksignDocumento__c> docUpdates = new List<ClicksignDocumento__c>();
        List<ClicksignEnvelope__c> envUpdates = new List<ClicksignEnvelope__c>();

        for (ClicksignDocumento__c documento : documentos){

            try {

                CalloutDTO result;

                // ======================================
                // VALIDAÇÃO INICIAL
                // ======================================
                if (String.isBlank(documento.ContentDocumentId__c) || !documento.Integrar__c) {
                    continue;
                }

                // ======================================
                // CRIAR DOCUMENTO
                // ======================================
                if (String.isBlank(documento.Document_id__c)) {

                    String base64 = getBase64FromDocument(documento.ContentDocumentId__c);

                    Map<String, Object> metadata = new Map<String, Object>();
                    if (String.isNotBlank(documento.Metadata__c)) {
                        metadata = (Map<String, Object>)
                            JSON.deserializeUntyped(documento.Metadata__c);
                    }

                    result = ClicksignRequest.postDocument(
                        documento.Envelope__r.Envelope_id__c,
                        documento.Name,
                        base64,
                        metadata
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando documento')
                        .setClass('ClicksignDocumentoUpdateService')
                        .setApexMethod('integrateClicksignDocumentos')
                        .setClicksignDocumento(documento.Id)
                        .setEndpoint(result.endpoint)
                        .setRequestMethod(result.method)
                        .setRequest(result.request != null ? result.request.getBody() : null)
                        .setResponse(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .add();

                    if (!result.success) continue;

                    Map<String, Object> res =
                        (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                    String externalId =
                        (String) ((Map<String, Object>) res.get('data')).get('id');

                    if (String.isBlank(externalId)) {
                        throw new CalloutException('ID do documento não retornado');
                    }

                    docUpdates.add(new ClicksignDocumento__c(
                        Id = documento.Id,
                        Document_id__c = externalId
                    ));
                }

                // ======================================
                // CANCELAR DOCUMENTO
                // ======================================
                else if (documento.CancelarDocumento__c) {

                    result = ClicksignRequest.patchDocument(
                        documento.Envelope__r.Envelope_id__c,
                        documento.Document_id__c,
                        'canceled'
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Cancelando documento')
                        .setClass('ClicksignDocumentoUpdateService')
                        .setApexMethod('integrateClicksignDocumentos')
                        .setClicksignDocumento(documento.Id)
                        .setEndpoint(result.endpoint)
                        .setRequestMethod(result.method)
                        .setResponse(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .add();

                    if (!result.success) continue;

                    // update documento
                    docUpdates.add(new ClicksignDocumento__c(
                        Id = documento.Id,
                        Integrar__c = false,
                        Status__c = 'canceled'
                    ));

                    // update envelope
                    envUpdates.add(new ClicksignEnvelope__c(
                        Id = documento.Envelope__c,
                        Integrar__c = false,
                        Fase__c = 'Cancelado'
                    ));
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro documento')
                    .setClass('ClicksignDocumentoUpdateService')
                    .setApexMethod('integrateClicksignDocumentos')
                    .setClicksignDocumento(documento.Id)
                    .setSuccess(false)
                    .setMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }

        // ======================================
        // DML ÚNICO - DOCUMENTOS
        // ======================================
        if (!docUpdates.isEmpty()) {
            TriggerHandler.bypass('ClicksignDocumentoTriggerHandler');
            update docUpdates;
            TriggerHandler.clearBypass('ClicksignDocumentoTriggerHandler');
        }

        // ======================================
        // DML ÚNICO - ENVELOPES
        // ======================================
        if (!envUpdates.isEmpty()) {
            TriggerHandler.bypass('ClicksignEnvelopeTriggerHandler');
            update envUpdates;
            TriggerHandler.clearBypass('ClicksignEnvelopeTriggerHandler');
        }

        // ======================================
        // LOGGER FINAL
        // ======================================
        logger.doInsert();
    }

    // ======================================
    // UTIL
    // ======================================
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