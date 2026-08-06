public class D4signBinaryFileUpdateService {

    public static void integrateD4signBinaryFiles(List<D4signBinaryFile__c> binaryFiles) {

        Logger logger = new Logger();

        List<D4signBinaryFile__c> updates = new List<D4signBinaryFile__c>();

        for (D4signBinaryFile__c binaryFile : binaryFiles) {

            try {

                CalloutDTO result;

                // ======================================
                // 1 - ANEXAR DOCUMENTO PRINCIPAL
                // ======================================
                if (binaryFile.AdicionarAnexo__c && binaryFile.ContentDocumentId__c != null) {

                    String base64 = getBase64FromDocument(binaryFile.ContentDocumentId__c);

                    result = D4signRequest.postDocument(
                        base64,
                        binaryFile.mimeType__c,
                        binaryFile.Name,
                        binaryFile.D4sign_Uuid_folder__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Upload documento principal')
                        .setApexClass('D4signBinaryFileUpdateService')
                        .setApexMethod('integrateD4signBinaryFiles')
                        .setD4signBinaryFile(binaryFile.Id)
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

                    updates.add(new D4signBinaryFile__c(
                        Id = binaryFile.Id,
                        AdicionarAnexo__c = false,
                        documentId__c = response.uuid
                    ));
                }

                // ======================================
                // 2 - ANEXAR DOCUMENTO FILHO
                // ======================================
                else if (binaryFile.AdicionarAnexoFilho__c && binaryFile.ContentDocumentId__c != null) {

                    if (String.isBlank(binaryFile.documentId__c)) {
                        throw new CalloutException('Documento pai sem ID');
                    }

                    String base64 = getBase64FromDocument(binaryFile.ContentDocumentId__c);

                    result = D4signRequest.postChildDocument(
                        binaryFile.documentId__c,
                        base64,
                        binaryFile.mimeType__c,
                        binaryFile.Name
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Upload documento filho')
                        .setApexClass('D4signBinaryFileUpdateService')
                        .setApexMethod('integrateD4signBinaryFiles')
                        .setD4signBinaryFile(binaryFile.Id)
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

                    updates.add(new D4signBinaryFile__c(
                        Id = binaryFile.Id,
                        AdicionarAnexoFilho__c = false
                    ));
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('D4sign')
                    .setOperation('Erro binary file')
                    .setApexClass('D4signBinaryFileUpdateService')
                    .setApexMethod('integrateD4signBinaryFiles')
                    .setD4signBinaryFile(binaryFile.Id)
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
            TriggerHandler.bypass('D4signBinaryFileTriggerHandler');
            update updates;
            TriggerHandler.clearBypass('D4signBinaryFileTriggerHandler');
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