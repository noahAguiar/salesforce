public class D4SignDocumentoUpdateService {

    private static AssinaturaDigital__mdt getD4SignSettings(){
        AssinaturaDigital__mdt d4signSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, token__c, secret__c FROM AssinaturaDigital__mdt WHERE DeveloperName = 'D4Sign' LIMIT 1];
        return d4signSettings;
    }

    public static void integrateD4SignDocumentos(List<D4signDocumento__c> documentos) {

        AssinaturaDigital__mdt d4signSettings = getD4SignSettings();
        String uuidFolder = d4signSettings.host__c;

        Logger logger = new Logger();

        List<D4signDocumento__c> updates = new List<D4signDocumento__c>();

        for (D4signDocumento__c documento : documentos) {

            try {

                CalloutDTO result;

                // ======================================
                // 1 - ANEXAR DOCUMENTO PRINCIPAL
                // ======================================
                if (documento.D4SignTipoAnexo__c == 'Anexo principal' && documento.D4SignBase64_binary_file__c != null) {

                    String base64 = getBase64FromDocument(Documento.D4SignBase64_binary_file__c);

                    result = D4signRequest.postDocument(
                        base64,
                        documento.D4SignMime_type__c,
                        documento.Name,
                        uuidFolder
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Upload documento principal')
                        .setApexClass('D4signDocumentoUpdateService')
                        .setApexMethod('integrateD4signDocumentos')
                        .setD4SignDocumento(documento.Id)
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

                    D4signResponseDTO.PostDocument response =
                        (D4signResponseDTO.PostDocument)
                        JSON.deserialize(result.responseBody, D4signResponseDTO.PostDocument.class);

                    if (String.isBlank(response.uuid)) {
                        throw new CalloutException('UUID não retornado');
                    }

                    updates.add(new D4signDocumento__c(
                        Id = documento.Id,
                        D4SignTipoAnexo__c = '',
                        D4SignUuid_document__c = response.uuid,
                        D4SignIntegrar__c = false
                    ));
                }

                // ======================================
                // 2 - ANEXAR DOCUMENTO FILHO
                // ======================================
                else if (documento.D4SignTipoAnexo__c == 'Anexo filho' && documento.D4SignBase64_binary_file__c != null) {

                    if (String.isBlank(documento.D4SignUuid_document__c)) {
                        throw new CalloutException('Documento pai sem ID');
                    }

                    String base64 = getBase64FromDocument(documento.D4SignBase64_binary_file__c);

                    result = D4signRequest.postChildDocument(
                        documento.D4SignUuid_document__c,
                        base64,
                        documento.D4SignMime_type__c,
                        documento.Name
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Upload documento filho')
                        .setApexClass('D4signDocumentoUpdateService')
                        .setApexMethod('integrateD4signDocumentos')
                        .setD4SignDocumento(documento.Id)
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

                    updates.add(new D4signDocumento__c(
                        Id = documento.Id,
                        D4SignTipoAnexo__c = '',
                        D4SignIntegrar__c = false
                    ));
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('D4sign')
                    .setOperation('Erro binary file')
                    .setApexClass('D4signDocumentoUpdateService')
                    .setApexMethod('integrateD4signDocumentos')
                    .setD4SignDocumento(documento.Id)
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
            TriggerHandler.bypass('D4signDocumentoTriggerHandler');
            update updates;
            TriggerHandler.clearBypass('D4signDocumentoTriggerHandler');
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