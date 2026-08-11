public with sharing class ClicksignAutenticacaoUpdateService {
    
    public static void integrateClicksignAutenticacoes(List<ClicksignAutenticacao__c> autenticacoes) {
        Logger logger = new Logger();

        List<ClicksignAutenticacao__c> updates = new List<ClicksignAutenticacao__c>();

        for (ClicksignAutenticacao__c autenticacao : autenticacoes) {
            try {
                CalloutDTO result;

                // ======================================
                // CRIAR AUTENTICAÇÃO
                // ======================================
                if (String.isBlank(autenticacao.ClicksignIDExterno__c) && autenticacao.ClicksignIntegrar__c){
                    Map<String, Object> attributes = new Map<String, Object>();
                    attributes.put('action', 'provide_evidence');
                    attributes.put('auth', autenticacao.ClicksignAuth__c);


                    result = ClicksignRequest.postRequirement(
                        autenticacao.ClicksignEnvelope__r.ClicksignIDExterno__c,
                        'provide_evidence',
                        attributes,
                        autenticacao.ClicksignDocumento__r.ClicksignIDExterno__c,
                        autenticacao.ClicksignSignatario__r.ClicksignIDExterno__c
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando autenticação')
                        .setApexClass('ClicksignAutenticacaoUpdateService')
                        .setApexMethod('integrateClicksignAutenticacoes')
                        .setClicksignAutenticacao(autenticacao.Id)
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
                        throw new CalloutException('ID da autenticação não retornado');
                    }

                updates.add(new ClicksignAutenticacao__c(
                        Id = autenticacao.Id,
                        ClicksignIDExterno__c = externalId
                    ));
                }
            
            
            }catch (Exception e){

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro autenticação')
                    .setApexClass('ClicksignAutenticacaoUpdateService')
                    .setApexMethod('integrateClicksignAutenticacoes')
                    .setClicksignAutenticacao(autenticacao.Id)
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


    public static void deleteClicksignAutenticacoes( List<ClicksignAutenticacao__c> autenticacoes, Map<Id, String> envelopeExternalIdByAutenticacaoId) {

        Logger logger = new Logger();
        
        for (ClicksignAutenticacao__c autenticacao : autenticacoes){
            try{
                if (String.isBlank(autenticacao.ClicksignIDExterno__c)) continue;

                String envelopeExternalId = envelopeExternalIdByAutenticacaoId.get(autenticacao.Id);
                
                if (String.isBlank(envelopeExternalId)) continue;

                CalloutDTO result = ClicksignRequest.deleteRequirement(
                    envelopeExternalId,
                    autenticacao.ClicksignIDExterno__c
                );

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Delete autenticação')
                    .setApexClass('ClicksignAutenticacaoUpdateService')
                    .setApexMethod('deleteClicksignAutenticacoes')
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
                    .setOperation('Erro delete autenticação')
                    .setApexClass('ClicksignAutenticacaoUpdateService')
                    .setApexMethod('deleteClicksignAutenticacoes')
                    .setClicksignAutenticacao(autenticacao.Id)
                    .setSuccess(false)
                    .setErrorMessage(e.getMessage())
                    .setexceptionStackTrace(e.getStackTraceString())
                    .add();
            }
        }
        
        logger.doInsert();
    }
}