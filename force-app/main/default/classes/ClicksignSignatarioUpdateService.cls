public class ClicksignSignatarioUpdateService {
    public static void integrateClicksignSignatario(Id clicksignSignatarioId){
        Logger logger = new Logger();
        logger
            .setClass('ClicksignSignatarioUpdateService')
            .setApexMethod('integrateClicksignSignatario')
            .setClicksignSignatario(clicksignSignatarioId);

        ClicksignSignatario__c signatario =
            ClicksignSignatarioDAO.getInstance().getById(clicksignSignatarioId);

        
        try{
            CalloutDTO result;
            
             /* =====================================================
               1 - CRIAR SIGNATARIO NA CLICKSIGN
               ===================================================== */
            if(String.isBlank(signatario.Signer_id__c) && signatario.integrar__c){
                
                Map<String, Object> communicateEvents = new Map<String, Object>();

                if (String.isNotBlank(signatario.communicateEvents__c)) {
                    communicateEvents = (Map<String, Object>)
                        JSON.deserializeUntyped(signatario.communicateEvents__c);
                }
                
                result = ClicksignRequest.postSigner(
                    signatario.envelope__r.envelope_id__c,
                    signatario.name,
                    signatario.email__c,
                    signatario.Phone_number__c,
                    signatario.birthday__c,
                    signatario.documentation__c,
                    signatario.Has_documentation__c,
                    signatario.Location_required_enabled__c,
                    signatario.refusable__c,
                    Integer.valueOf(signatario.Group__c),
                    communicateEvents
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

                if(!result.success){
                    logger.setSuccess(false).doInsert();
                    return;
                }

                // Parse da resposta
                Map<String, Object> fullResponse =
                    (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                Map<String, Object> data =
                    (Map<String, Object>) fullResponse.get('data');

                String signatarioExternalId = (String) data.get('id');

                if (String.isBlank(signatarioExternalId)) {
                    throw new CalloutException(
                        'ID do signatario não retornado pela Clicksign'
                    );
                }

                TriggerHandler.bypass('ClicksignSignatarioTriggerHandler');
                update new ClicksignSignatario__c(
                    Id = signatario.Id,
                    Signer_id__c = signatarioExternalId
                );
                TriggerHandler.clearBypass('ClicksignSignatarioTriggerHandler');

                logger.setSuccess(true).doInsert();
            }



            /* =====================================================
               2 - DELETAR SIGNATARIO NA CLICKSIGN
               ===================================================== */
            else if(!String.isBlank(signatario.Signer_id__c) && signatario.DeletarSignatario__c){
                result = ClicksignRequest.deleteSigner(signatario.envelope__r.envelope_id__c, 
                    signatario.Signer_id__c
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
                
                if(!result.success){
                    logger.setSuccess(false).doInsert();
                    return;
                }

                logger.setSuccess(true);
                    TriggerHandler.bypass('ClicksignsignSignatarioTriggerHandler');
                    update new ClicksignSignatario__c(
                        Id = signatario.Id,
                        DeletarSignatario__c = false,
                        integrar__c = false,
                        Signer_id__c = null
                    );
                    TriggerHandler.clearBypass('ClicksignSignatarioTriggerHandler');
            }
        }
        catch (Exception e){
            logger
                .setSuccess(false)
                .setMessage(e.getMessage())
                .setexceptionStackTrace(e.getStackTraceString())
                .doInsert();
        }


    }
}