public class D4SignSignatarioUpdateService {

    public static void integrateD4SignSignatarios(List<D4SignSignatario__c> signatarios) {

        Logger logger = new Logger();
        List<D4SignSignatario__c> updates = new List<D4SignSignatario__c>();

        for (D4SignSignatario__c signatario : signatarios) {

            try {    

                CalloutDTO result;

                // ======================================
                // 1 - CRIAR SIGNATÁRIO
                // ======================================
                if (String.isBlank(signatario.D4SignKey_signer__c) && signatario.D4SignIntegrar__c) {

                    Map<String, String> payload = toD4SignPayload(signatario);

                    result = D4SignRequest.postSingleSigner(
                        signatario.D4SignEnvelope__r.D4SignDocumento__r.D4SignUuid_document__c,
                        payload
                    );

                    logger
                        .setIntegrationName('D4Sign')
                        .setOperation('Criar signatário')
                        .setApexClass('D4SignSignerUpdateService')
                        .setApexMethod('integrateD4SignSignatarios')
                        .setD4SignSignatario(signatario.Id)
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

                    String signatarioKey = (String) data.get('key_signatario');

                    if (String.isBlank(signatarioKey)) {
                        throw new CalloutException('key_signatario não retornado');
                    }

                    updates.add(new D4SignSignatario__c(
                        Id = signatario.Id,
                        D4SignKey_signer__c = signatarioKey,
                        D4SignEmailBefore__c = signatario.D4SignEmail__c,
                        D4SignIntegrar__c = false
                    ));
                }

                // ======================================
                // 2 - EDITAR SIGNATÁRIO
                // ======================================
                else if (signatario.D4SignKey_signer__c != null
                      && signatario.D4SignIntegrar__c) {
                
                    result = D4SignRequest.editSigner(
                        signatario.D4SignEnvelope__r.D4SignDocumento__r.D4SignUuid_document__c,
                        signatario.D4SignKey_signer__c,
                        signatario.D4SignEmailBefore__c,
                        signatario.D4SignEmail__c
                    );

                    logger
                        .setIntegrationName('D4Sign')
                        .setOperation('Editar signatário')
                        .setApexClass('D4SignSignerUpdateService')
                        .setApexMethod('integrateD4SignSignatarios')
                        .setD4SignSignatario(signatario.Id)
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

                    updates.add(new D4SignSignatario__c(
                        Id = signatario.Id,
                        D4SignEmailBefore__c = signatario.D4SignEmail__c,
                        D4SignIntegrar__c = false
                    ));
                }

                

            } catch (Exception e) {

                logger
                    .setIntegrationName('D4Sign')
                    .setOperation('Erro signatário')
                    .setApexClass('D4SignSignerUpdateService')
                    .setApexMethod('integrateD4SignSignatarios')
                    .setD4SignSignatario(signatario.Id)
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
            TriggerHandler.bypass('D4SignSignatarioTriggerHandler');
            update updates;
            TriggerHandler.clearBypass('D4SignSignatarioTriggerHandler');
        }

        // ======================================
        // LOGGER FINAL
        // ======================================
        logger.doInsert();
    }


    public static void deleteD4SignSignatarios(List<D4SignSignatario__c> signatarios, Map<Id, String> envelopeExternalIdBySignatarioId ){
        Logger logger = new Logger();

        for(D4SignSignatario__c signatario : signatarios){

            try{

                if (String.isBlank(signatario.D4SignKey_signer__c)){
                    continue;
                }

                String envelopeExternalId = envelopeExternalIdBySignatarioId.get(signatario.Id);

                if (String.isBlank(envelopeExternalId)) {
                    continue;
                }

                CalloutDTO result =
                    D4SignRequest.deleteSigner(
                        envelopeExternalId, 
                        signatario.D4SignEmail__c, 
                        signatario.D4SignKey_signer__c
                    );
                
                logger
                    .setIntegrationName('D4Sign')
                    .setOperation('Delete signatário')
                    .setApexClass('D4SignSignatarioUpdateService')
                    .setApexMethod('deleteClicksignSignatarios')
                    .setEndpoint(result.endpoint)
                    .setMethod(result.method)
                    .setRequestBody(result.request != null ? result.request.getBody() : null)
                    .setResponseBody(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setSuccess(result.success)
                    .add();

            }catch (Exception e){
                logger
                    .setIntegrationName('D4Sign')
                    .setOperation('Erro delete signatário')
                    .setApexClass('D4SignSignatarioUpdateService')
                    .setApexMethod('deleteD4SignSignatarios')
                    .setClicksignSignatario(signatario.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(
                        e.getStackTraceString()
                    )
                    .add();
            }
        }

        logger.doInsert();
    }



    // ======================================
    // PAYLOAD
    // ======================================
    private static Map<String, String> toD4SignPayload(D4SignSignatario__c signatario) {

        return new Map<String, String>{
            'email' => signatario.D4SignEmail__c,
            'act' => signatario.D4SignAct__c,
            'foreign' => String.valueOf(signatario.D4SignForeign__c),
            'certificadoicpbr' => String.valueOf(signatario.D4SignCertificadoicpbr__c),
            'assinatura_presencial' => String.valueOf(signatario.D4signAssinatura_presencial__c),
            'embed_smsnumber' => signatario.D4SignSms_number__c
            // ,
            // 'whatsapp_number' => signatario.D4SignSms_number__c // WHATSAPP NÃO ATIVADO PARA CONTA FREE DO D4SIGN
        };
    }
}