public class D4signSignerUpdateService {

    public static void integrateD4signSigners(List<D4signSigner__c> signers) {

        Logger logger = new Logger();
        List<D4signSigner__c> updates = new List<D4signSigner__c>();

        for (D4signSigner__c signer : signers) {

            try {    

                CalloutDTO result;

                // ======================================
                // 1 - CRIAR SIGNATÁRIO
                // ======================================
                if (signer.D4sign_key_signer__c == null && signer.ClicksignIntegrar__c) {

                    Map<String, String> payload = toD4signPayload(signer);

                    result = D4signRequest.postSingleSigner(
                        signer.documentId__c,
                        payload
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Criar signatário')
                        .setApexClass('D4signSignerUpdateService')
                        .setApexMethod('integrateD4signSigners')
                        .setD4signSigner(signer.Id)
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

                    Map<String, Object> full =
                        (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                    List<Object> messageList =
                        (List<Object>) full.get('message');

                    if (messageList == null || messageList.isEmpty()) {
                        throw new CalloutException('Lista message vazia na D4Sign');
                    }

                    Map<String, Object> data =
                        (Map<String, Object>) messageList[0];

                    String signerKey = (String) data.get('key_signer');

                    if (String.isBlank(signerKey)) {
                        throw new CalloutException('key_signer não retornado');
                    }

                    updates.add(new D4signSigner__c(
                        Id = signer.Id,
                        D4sign_key_signer__c = signerKey,
                        D4signEmailBefore__c = signer.D4signEmail__c
                    ));
                }

                // ======================================
                // 2 - EDITAR SIGNATÁRIO
                // ======================================
                else if (signer.D4sign_key_signer__c != null
                      && signer.ClicksignIntegrar__c
                      && !signer.DeletarSignatario__c) {
                
                    result = D4signRequest.editSigner(
                        signer.documentId__c,
                        signer.D4sign_key_signer__c,
                        signer.D4signEmailBefore__c,
                        signer.D4signEmail__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Editar signatário')
                        .setApexClass('D4signSignerUpdateService')
                        .setApexMethod('integrateD4signSigners')
                        .setD4signSigner(signer.Id)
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

                    updates.add(new D4signSigner__c(
                        Id = signer.Id,
                        D4signEmailBefore__c = signer.D4signEmail__c
                    ));
                }

                // ======================================
                // 3 - DELETAR SIGNATÁRIO
                // ======================================
                else if (signer.D4sign_key_signer__c != null
                      && signer.ClicksignIntegrar__c
                      && signer.DeletarSignatario__c) {
                
                    result = D4signRequest.deleteSigner(
                        signer.documentId__c,
                        signer.D4signEmail__c,
                        signer.D4sign_key_signer__c
                    );

                    logger
                        .setIntegrationName('D4sign')
                        .setOperation('Deletar signatário')
                        .setApexClass('D4signSignerUpdateService')
                        .setApexMethod('integrateD4signSigners')
                        .setD4signSigner(signer.Id)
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

                    updates.add(new D4signSigner__c(
                        Id = signer.Id,
                        D4sign_key_signer__c = null,
                        DeletarSignatario__c = false,
                        ClicksignIntegrar__c = false
                    ));
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('D4sign')
                    .setOperation('Erro signatário')
                    .setApexClass('D4signSignerUpdateService')
                    .setApexMethod('integrateD4signSigners')
                    .setD4signSigner(signer.Id)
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
            TriggerHandler.bypass('D4signSignerTriggerHandler');
            update updates;
            TriggerHandler.clearBypass('D4signSignerTriggerHandler');
        }

        // ======================================
        // LOGGER FINAL
        // ======================================
        logger.doInsert();
    }

    // ======================================
    // PAYLOAD
    // ======================================
    private static Map<String, String> toD4signPayload(D4signSigner__c signer) {

        return new Map<String, String>{
            'email' => signer.D4signEmail__c,
            'act' => signer.D4signAct__c,
            'foreign' => String.valueOf(signer.Foreign__c),
            'certificadoicpbr' => String.valueOf(signer.D4sign_certificadoicpbr__c),
            'assinatura_presencial' => String.valueOf(signer.D4sign_assinatura_presencial__c),
            'docauth' => String.valueOf(signer.D4sign_docauth__c),
            'docauthandselfie' => String.valueOf(signer.DocAuthAndSelfie__c),
            'embed_methodauth' => signer.D4sign_embed_methodauth__c,
            'embed_smsnumber' => signer.D4sign_embed_smsnumber__c,
            'upload_allow' => String.valueOf(signer.D4sign_upload_allow__c),
            'upload_obs' => signer.D4sign_upload_obs__c,
            'whatsapp_number' => signer.D4sign_whatsapp_number__c
        };
    }
}