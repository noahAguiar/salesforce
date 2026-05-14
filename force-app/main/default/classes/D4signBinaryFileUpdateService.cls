public class D4signBinaryFileUpdateService {

    public static void integrateD4signBinaryFile(Id d4signBinaryFileId) {

        Logger logger = new Logger();
        logger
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
                    .setRequestMethod(result.method)
                    .setEndpoint(result.endpoint)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setStatusCode(result.statusCode)
                    .setResponse(result.responseBody);

                if (result.statusCode == 200 || result.statusCode == 201) {

                    // Parse do JSON
                    D4signUploadResponseDTO response =
                        (D4signUploadResponseDTO) JSON.deserialize(
                            result.responseBody,
                            D4signUploadResponseDTO.class
                        );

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

                    logger.setStatus('Sucesso');

                } else {
                    logger.setStatus('Erro');
                }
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
                    .setRequestMethod(result.method)
                    .setEndpoint(result.endpoint)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setStatusCode(result.statusCode)
                    .setResponse(result.responseBody);

                if (result.statusCode == 200 || result.statusCode == 201) {

                    TriggerHandler.bypass('D4signBinaryFileTriggerHandler');
                    update new D4signBinaryFile__c(
                        Id = binaryFile.Id,
                        AdicionarAnexoFilho__c = false
                    );
                    TriggerHandler.clearBypass('D4signBinaryFileTriggerHandler');

                    logger.setStatus('Sucesso');

                } else {
                    logger.setStatus('Erro');
                }
            }
        }
        catch (Exception e) {
            logger
                .setMessage(e.getMessage() + ' ' + e.getStackTraceString())
                .setStatus('Erro')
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