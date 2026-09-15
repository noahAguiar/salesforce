public class ClicksignDocumentoUpdateService {

    public static void integrateClicksignDocumentos(List<ClicksignDocumento__c> documentosOriginais) {

        // Processa sempre os mais antigos primeiro, evita starvation
        List<ClicksignDocumento__c> documentos = new List<ClicksignDocumento__c>(documentosOriginais);
        documentos.sort(); // usa CompareTo se implementado, ou troque por ORDER BY na query de origem

        Integer slots = ClicksignRateLimiter.reserveSlots(documentos.size());

        if (slots == 0) {
            // Nada a fazer agora; registros continuam com ClicksignIntegrar__c = true
            // e serão pegos pelo ClicksignRetrySchedulable na próxima janela.
            return;
        }

        List<ClicksignDocumento__c> paraProcessar = new List<ClicksignDocumento__c>();

        Integer limite = Math.min(documentos.size(), slots);

        for (Integer i = 0; i < limite; i++) {
            paraProcessar.add(documentos[i]);
        }

        Logger logger = new Logger();

        List<ClicksignDocumento__c> docUpdates = new List<ClicksignDocumento__c>();
        List<ClicksignEnvelope__c> envUpdates = new List<ClicksignEnvelope__c>();

        for (ClicksignDocumento__c documento : paraProcessar) {

            try {

                CalloutDTO result;
                // ======================================
                // VALIDAÇÃO INICIAL
                // ======================================
                if (String.isBlank(documento.ClicksignContent_base64__c) || !documento.ClicksignIntegrar__c) {
                    continue;
                }

                // ======================================
                // CRIAR DOCUMENTO
                // ======================================
                if (String.isBlank(documento.ClicksignIDExterno__c)) {

                    String base64 = getBase64FromDocument(documento.ClicksignContent_base64__c);

                    result = ClicksignRequest.postDocument(
                        documento.ClicksignEnvelope__r.ClicksignIDExterno__c,
                        documento.ClicksignFilename__c,
                        base64
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando documento')
                        .setApexClass('ClicksignDocumentoUpdateService')
                        .setApexMethod('integrateClicksignDocumentos')
                        .setClicksignDocumento(documento.Id)
                        .setEndpoint(result.endpoint)
                        .setMethod(result.method)
                        .setRequestBody(result.request != null ? result.request.getBody() : null)
                        .setResponseBody(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .setErrorMessage(result.errorMessage)
                        .setExceptionStackTrace(result.exceptionStackTrace)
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
                        ClicksignIDExterno__c = externalId
                    ));
                }

                // ======================================
                // CANCELAR DOCUMENTO
                // ======================================
                else if (documento.ClicksignStatus__c == 'canceled') {

                    result = ClicksignRequest.patchDocument(
                        documento.ClicksignEnvelope__r.ClicksignIDExterno__c,
                        documento.ClicksignIDExterno__c,
                        'canceled'
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Cancelando documento')
                        .setApexClass('ClicksignDocumentoUpdateService')
                        .setApexMethod('integrateClicksignDocumentos')
                        .setClicksignDocumento(documento.Id)
                        .setEndpoint(result.endpoint)
                        .setMethod(result.method)
                        .setRequestBody(result.request != null ? result.request.getBody() : null)
                        .setResponseBody(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .setErrorMessage(result.errorMessage)
                        .setExceptionStackTrace(result.exceptionStackTrace)
                        .add();

                    if (!result.success) continue;

                    // update documento
                    docUpdates.add(new ClicksignDocumento__c(
                        Id = documento.Id,
                        ClicksignIntegrar__c = false
                    ));

                    // update envelope
                    envUpdates.add(new ClicksignEnvelope__c(
                        Id = documento.ClicksignEnvelope__c,
                        ClicksignIntegrar__c = false,
                        ClicksignStatus__c = 'canceled'
                    ));
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro documento')
                    .setApexClass('ClicksignDocumentoUpdateService')
                    .setApexMethod('integrateClicksignDocumentos')
                    .setClicksignDocumento(documento.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setExceptionStackTrace(e.getStackTraceString())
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