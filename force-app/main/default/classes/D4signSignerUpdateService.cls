public class D4signsignerUpdateService {

    public static void integrateD4signSigner(Id d4signSignerId) {

        Logger logger = new Logger()
            .setClass('D4signSignerUpdateService')
            .setApexMethod('integrateD4signSigner')
            .setD4signSigner(d4signSignerId);

        D4signSigner__c signer = D4signSignerDAO.getInstance().getById(d4signSignerId);
        
        try {    

            CalloutDTO result;

            // =====================================================
            // 1 - ADICIONAR SIGNATÁRIO
            // =====================================================
            if (signer.D4sign_key_signer__c == null && signer.AdicionarSignatario__c == true) { // se o campo de chave do signatário estiver vazio, significa que ele ainda não foi criado na D4Sign, então chama o endpoint de criação de signatário
                String documentId = signer.documentId__c;

                Map<String, String> signerPayload = toD4signPayload(signer);

                result = D4signRequest.postSingleSigner(documentId, signerPayload);

                logger
                    .setEndpoint(result.endpoint)
                    .setRequestMethod(result.method)
                    .setRequest(result.request != null ? result.request.getBody() : null)
                    .setResponse(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setOperation(result.operation)
                    .doInsert();

                if (result.success) {
                    // Parse do JSON
                    D4signResponseDTO.Signer response =
                        (D4signResponseDTO.Signer)
                        JSON.deserialize(result.responseBody, D4signResponseDTO.Signer.class);

                    String signerKey = response.key_signer;

                    if (String.isBlank(signerKey)) {
                        throw new CalloutException('Chave do signatário não retornada pela D4Sign');
                    }

                    TriggerHandler.bypass('D4signSignerTriggerHandler');
                    update new D4signSigner__c(
                        Id = signer.Id,
                        D4sign_key_signer__c = signerKey
                    );
                    TriggerHandler.clearBypass('D4signSignerTriggerHandler');

                    logger.setSuccess(true);
                } else {
                    logger.setSuccess(false);
                }
            }


            // =====================================================
            // 2 - EDITAR SIGNATÁRIO
            // =====================================================
            else {

            }


        } catch (Exception e) {
            logger
                .setSuccess(false)
                .setMessage(e.getMessage())
                .setexceptionStackTrace(e.getStackTraceString())
                .doInsert();
        }
    }

    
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
