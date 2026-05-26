public class D4signBinaryFileUpdateService {

    public static void integrateD4signBinaryFile(Id d4signBinaryFileId) {

        Logger logger = new Logger();
        logger
            .setIntegrationName('D4sign')
            .setClass('D4signBinaryFileUpdateService')
            .setApexMethod('integrateD4signBinaryFile')
            .setD4signBinaryFile(d4signBinaryFileId);

        D4signBinaryFile__c binaryFile =
            D4signBinaryFileDAO.getInstance().getById(d4signBinaryFileId);

        try {

            CalloutDTO result;

            // =====================================================
            // 1 - ANEXAR DOCUMENTO PRINCIPAL
            // =====================================================
            if (binaryFile.AdicionarAnexo__c && binaryFile.ContentDocumentId__c != null) {

                String base64 = getBase64FromDocument(binaryFile.ContentDocumentId__c);

                result = D4signRequest.postDocument(
                    base64,
                    binaryFile.mimeType__c,
                    binaryFile.Name,
                    binaryFile.D4sign_Uuid_folder__c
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


                if (result.success) {

                    // Parse do JSON
                    
                    D4signResponseDTO.PostDocument response =
                        (D4signResponseDTO.PostDocument)
                        JSON.deserialize(result.responseBody, D4signResponseDTO.PostDocument.class);

                    String externalId = response.uuid;


                    if (String.isBlank(response.uuid)) {
                        throw new CalloutException('UUID do documento não retornado pela D4Sign');
                    }

                    TriggerHandler.bypass('D4signBinaryFileTriggerHandler');
                    update new D4signBinaryFile__c(
                        Id = binaryFile.Id,
                        AdicionarAnexo__c = false,
                        documentId__c = response.uuid
                    );
                    TriggerHandler.clearBypass('D4signBinaryFileTriggerHandler');

                    logger.setSuccess(true);

                } else {
                    logger.setSuccess(false);
                }

                logger.doInsert();
            }

            // =====================================================
            // 2 - ANEXAR DOCUMENTO FILHO
            // =====================================================
            else if (binaryFile.AdicionarAnexoFilho__c && binaryFile.ContentDocumentId__c != null) {

                if (String.isBlank(binaryFile.documentId__c)) {
                    throw new CalloutException('Documento pai não possui documentId__c');
                }

                String base64 = getBase64FromDocument(binaryFile.ContentDocumentId__c);

                result = D4signRequest.postChildDocument(
                    binaryFile.documentId__c, // UUID do documento pai
                    base64,
                    binaryFile.mimeType__c,
                    binaryFile.Name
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

                if (result.success) {

                    logger.setSuccess(true);

                    TriggerHandler.bypass('D4signBinaryFileTriggerHandler');
                    update new D4signBinaryFile__c(
                        Id = binaryFile.Id,
                        AdicionarAnexoFilho__c = false
                    );
                    TriggerHandler.clearBypass('D4signBinaryFileTriggerHandler');

                    logger.setSuccess(true);

                } else {
                    logger.setSuccess(false);
                }

                logger.doInsert();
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