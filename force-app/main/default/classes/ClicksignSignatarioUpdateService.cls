public class ClicksignSignatarioUpdateService {

    public static void integrateClicksignSignatarios(List<ClicksignSignatario__c> signatarios){

        Logger logger = new Logger();

        List<ClicksignSignatario__c> updates = new List<ClicksignSignatario__c>();


        for (ClicksignSignatario__c signatario : signatarios){

            try{
                CalloutDTO result;

                // ======================================
                // CRIAR SIGNATARIO
                // ======================================
                if (String.isBlank(signatario.ClicksignIDExterno__c) && signatario.ClicksignIntegrar__c){

                    result = ClicksignRequest.postSigner(
                        signatario.ClicksignEnvelope__r.ClicksignIDExterno__c,
                        signatario.Name,
                        signatario.ClicksignEmail__c,
                        signatario.ClicksignPhone_number__c,
                        signatario.ClicksignBirthday__c,
                        signatario.ClicksignDocumentation__c,
                        signatario.ClicksignHas_documentation__c,
                        signatario.ClicksignLocation_required_enabled__c,
                        signatario.ClicksignRefusable__c,
                        Integer.valueOf(signatario.ClicksignGroup__c)
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando signatário')
                        .setApexClass('ClicksignSignatarioUpdateService')
                        .setApexMethod('integrateClicksignSignatarios')
                        .setClicksignSignatario(signatario.Id)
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

                    Map<String, Object> res =
                        (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                    String externalId =
                        (String) ((Map<String, Object>) res.get('data')).get('id');

                    if (String.isBlank(externalId)) {
                        throw new CalloutException('ID do signatário não retornado');
                    }


                    // acumula update
                    updates.add(new ClicksignSignatario__c(
                        Id = signatario.Id,
                        ClicksignIDExterno__c = externalId
                    ));
                }
            } catch (Exception e){

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro signatário')
                    .setApexClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('integrateClicksignSignatarios')
                    .setClicksignSignatario(signatario.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }

        if (!updates.isEmpty()){
            update updates;
        }

        logger.doInsert();
    }

    public static void deleteClicksignSignatarios( List<ClicksignSignatario__c> signatarios, Map<Id, String> envelopeExternalIdBySignatarioId) {

        Logger logger = new Logger();

        for (ClicksignSignatario__c signatario : signatarios){
            try{
                if (String.isBlank(signatario.ClicksignIDExterno__c)) continue;

                String envelopeExternalId = envelopeExternalIdBySignatarioId.get(signatario.Id);

                if (String.isBlank(envelopeExternalId)) continue;

                CalloutDTO result = ClicksignRequest.deleteSigner(
                    envelopeExternalId,
                    signatario.ClicksignIDExterno__c
                );

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Delete signatário')
                    .setApexClass('ClicksignSignatarioUpdateService')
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

            } catch (Exception e){

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro delete signatário')
                    .setApexClass('ClicksignSignatarioUpdateService')
                    .setApexMethod('deleteClicksignSignatarios')
                    .setClicksignSignatario(signatario.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }

        logger.doInsert();
    }
}