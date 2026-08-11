public with sharing class ClicksignRubricaUpdateService {
    
    public static void integrateClicksignRubricas(List<ClicksignRubrica__c> rubricas) {
        Logger logger = new Logger();

        List<ClicksignRubrica__c> updates = new List<ClicksignRubrica__c>();

        for (ClicksignRubrica__c rubrica : rubricas) {
            try {
                CalloutDTO result;

                // ======================================
                // CRIAR RUBRICA
                // ======================================
                if (String.isBlank(rubrica.ClicksignIDExterno__c) && rubrica.ClicksignIntegrar__c){
                    Map<String, Object> attributes = new Map<String, Object>();
                    attributes.put('action', 'rubricate');
                    attributes.put('pages', rubrica.ClicksignPages__c);
                    attributes.put('kind', rubrica.ClicksignKind__c);


                    result = ClicksignRequest.postRequirement(
                        rubrica.ClicksignEnvelope__r.ClicksignIDExterno__c,
                        'rubricate',
                        attributes,
                        rubrica.ClicksignDocumento__r.ClicksignIDExterno__c,
                        rubrica.ClicksignSignatario__r.ClicksignIDExterno__c
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando rubrica')
                        .setApexClass('ClicksignRubricaUpdateService')
                        .setApexMethod('integrateClicksignRubricas')
                        .setClicksignRubrica(rubrica.Id)
                        .setEndpoint(result.endpoint)
                        .setMethod(result.method)
                        .setRequestBody(result.request != null ? result.request.getBody() : null)
                        .setResponseBody(result.responseBody)
                        .setStatusCode(result.statusCode)
                        .setDurationMs(result.durationMs)
                        .setExecutedAt(result.executedAt)
                        .setSuccess(result.success)
                        .add();

                    if(!result.success) continue;

                    Map<String, Object> res =
                        (Map<String, Object>) JSON.deserializeUntyped(result.responseBody);

                    String externalId =
                        (String) ((Map<String, Object>) res.get('data')).get('id');

                    if (String.isBlank(externalId)) {
                        throw new CalloutException('ID da rubrica não retornado');
                    }

                updates.add(new ClicksignRubrica__c(
                        Id = rubrica.Id,
                        ClicksignIDExterno__c = externalId
                    ));
                }
            
            
            }catch (Exception e){

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro rubrica')
                    .setApexClass('ClicksignRubricaUpdateService')
                    .setApexMethod('integrateClicksignRubricas')
                    .setClicksignRubrica(rubrica.Id)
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


    public static void deleteClicksignRubricas( List<ClicksignRubrica__c> rubricas, Map<Id, String> envelopeExternalIdByRubricaId) {

        Logger logger = new Logger();
        
        for (ClicksignRubrica__c rubrica : rubricas){
            try{
                if (String.isBlank(rubrica.ClicksignIDExterno__c)) continue;

                String envelopeExternalId = envelopeExternalIdByRubricaId.get(rubrica.Id);
                
                if (String.isBlank(envelopeExternalId)) continue;

                CalloutDTO result = ClicksignRequest.deleteRequirement(
                    envelopeExternalId,
                    rubrica.ClicksignIDExterno__c
                );

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Delete rubrica')
                    .setApexClass('ClicksignRubricaUpdateService')
                    .setApexMethod('deleteClicksignRubricas')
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
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro delete rubrica')
                    .setApexClass('ClicksignRubricaUpdateService')
                    .setApexMethod('deleteClicksignRubricas')
                    .setClicksignRubrica(rubrica.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }

        logger.doInsert();
    }
}