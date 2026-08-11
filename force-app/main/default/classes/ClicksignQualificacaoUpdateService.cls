public with sharing class ClicksignQualificacaoUpdateService {
    
    public static void integrateClicksignQualificacoes(List<ClicksignQualificacao__c> qualificacoes) {
        Logger logger = new Logger();

        List<ClicksignQualificacao__c> updates = new List<ClicksignQualificacao__c>();

        for (ClicksignQualificacao__c qualificacao : qualificacoes) {
            try {
                CalloutDTO result;

                // ======================================
                // CRIAR QUALIFICAÇÃO
                // ======================================
                if (String.isBlank(qualificacao.ClicksignIDExterno__c) && qualificacao.ClicksignIntegrar__c){
                    Map<String, Object> attributes = new Map<String, Object>();
                    attributes.put('action', 'agree');
                    attributes.put('role', qualificacao.ClicksignRole__c);


                    result = ClicksignRequest.postRequirement(
                        qualificacao.ClicksignEnvelope__r.ClicksignIDExterno__c,
                        'agree',
                        attributes,
                        qualificacao.ClicksignDocumento__r.ClicksignIDExterno__c,
                        qualificacao.ClicksignSignatario__r.ClicksignIDExterno__c
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando qualificação')
                        .setApexClass('ClicksignQualificacaoUpdateService')
                        .setApexMethod('integrateClicksignQualificacoes')
                        .setClicksignQualificacao(qualificacao.Id)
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
                        throw new CalloutException('ID da qualificação não retornado');
                    }

                updates.add(new ClicksignQualificacao__c(
                        Id = qualificacao.Id,
                        ClicksignIDExterno__c = externalId
                    ));
                }
            
            
            }catch (Exception e){

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro qualificação')
                    .setApexClass('ClicksignQualificacaoUpdateService')
                    .setApexMethod('integrateClicksignQualificacoes')
                    .setClicksignQualificacao(qualificacao.Id)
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


    public static void deleteClicksignQualificacoes( List<ClicksignQualificacao__c> qualificacoes, Map<Id, String> envelopeExternalIdByQualificacaoId) {

        Logger logger = new Logger();
        
        for (ClicksignQualificacao__c qualificacao : qualificacoes){
            try{
                if (String.isBlank(qualificacao.ClicksignIDExterno__c)) continue;

                String envelopeExternalId = envelopeExternalIdByQualificacaoId.get(qualificacao.Id);
                
                if (String.isBlank(envelopeExternalId)) continue;

                CalloutDTO result = ClicksignRequest.deleteRequirement(
                    envelopeExternalId,
                    qualificacao.ClicksignIDExterno__c
                );

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Delete qualificação')
                    .setApexClass('ClicksignQualificacaoUpdateService')
                    .setApexMethod('deleteClicksignQualificacoes')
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
                    .setOperation('Erro delete qualificação')
                    .setApexClass('ClicksignQualificacaoUpdateService')
                    .setApexMethod('deleteClicksignQualificacoes')
                    .setClicksignQualificacao(qualificacao.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }
        logger.doInsert();
    }
}