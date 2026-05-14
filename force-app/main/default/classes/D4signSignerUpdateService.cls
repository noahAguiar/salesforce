public class D4signSignerUpdateService {
    
    public static void integrateD4signSigner(Id d4signSignerId) {

        Logger logger = new Logger();
        logger
            .setClass('D4signSignerUpdateService')
            .setApexMethod('integrateD4signSigner')
            .setD4signSigner(d4signSignerId);

        List<D4signSigner__c> signers =
            D4signSignerDAO.getInstance().getByIds(d4signSignerId);

        try {

            CalloutDTO result;
            
            // =====================================================
            // 1 - POST DE SIGNER (criar signatario na D4sign)
            // =====================================================
            for (D4signSigner__c signer : signers) {
                if (signer.D4sign_key_signer__c == null) {
                    List<D4SignSigner__c> signersToPost = new List<D4SignSigner__c>{signer};
                }
            }

            // todos os signatarios enviados em lote são necessariamente do mesmo documento, entao pego o primeiro para recuperar o id do documento na D4sign
            if (!signersToPost.isEmpty()) {
                String documentId = signersToPost[0].D4signEnvelope__r.uuid_document__c;
                result = D4signRequest.postSigners(documentId,'', signersToPost); // o segundo parametro é o id do grupo, quando não é um signatário a ser inserido, mas sim um grupo já criado na D4sign
            
                logger
                    .setEndpoint(result.endpoint)
                    .setRequestMethod(result.method)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setResponse(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setOperation(result.operation);
            }
            
           

        } catch (Exception e) {
            logger
                .setSuccess(false)
                .setMessage(e.getMessage())
                .setexceptionStackTrace(e.getStackTraceString())
                .doInsert();
        }

    }
}