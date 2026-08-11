public class ClicksignNotificacaoUpdateService {

    public static void integrateClicksignNotificacoes(List<ClicksignNotificacao__c> notificacoes){

        Logger logger = new Logger();

        List<ClicksignNotificacao__c> updates = new List<ClicksignNotificacao__c>();


        for (ClicksignNotificacao__c notificacao : notificacoes){

            try{
                CalloutDTO result;

                // ======================================
                // CRIAR SIGNATARIO
                // ======================================
                if (String.isBlank(notificacao.ClicksignIDExterno__c) && notificacao.ClicksignIntegrar__c){

                    result = ClicksignRequest.postNotification(
                        notificacao.ClicksignEnvelope__r.ClicksignIDExterno__c,
                        notificacao.ClicksignSignatario__r.ClicksignIDExterno__c,
                        notificacao.ClicksignMessage__c
                    );

                    logger
                        .setIntegrationName('Clicksign')
                        .setOperation('Criando notificação')
                        .setApexClass('ClicksignNotificacaoUpdateService')
                        .setApexMethod('integrateClicksignNotificacoes')
                        .setClicksignNotificacao(notificacao.Id)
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
                        throw new CalloutException('ID do notificação não retornado');
                    }


                    // acumula update
                    updates.add(new ClicksignNotificacao__c(
                        Id = notificacao.Id,
                        ClicksignIDExterno__c = externalId
                    ));
                }
            } catch (Exception e){

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Erro notificação')
                    .setApexClass('ClicksignNotificacaoUpdateService')
                    .setApexMethod('integrateClicksignNotificacoes')
                    .setClicksignNotificacao(notificacao.Id)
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
}