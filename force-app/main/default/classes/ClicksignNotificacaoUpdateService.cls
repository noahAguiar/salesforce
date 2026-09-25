public class ClicksignNotificacaoUpdateService {

    public static void integrateClicksignNotificacoes(
        List<ClicksignNotificacao__c> notificacoes
    ) {

        Logger logger = new Logger();

        List<ClicksignNotificacao__c> updates =
            new List<ClicksignNotificacao__c>();


        // ============================================================
        // CALL OUTS
        // ============================================================

        for (
            ClicksignNotificacao__c notificacao :
            notificacoes
        ) {

            try {

                if (
                    String.isBlank(
                        notificacao.ClicksignIDExterno__c
                    ) &&
                    notificacao.ClicksignIntegrar__c
                ) {

                    CalloutDTO result =
                        ClicksignRequest.postNotification(
                            notificacao
                                .ClicksignEnvelope__r
                                .ClicksignIDExterno__c,

                            notificacao
                                .ClicksignSignatario__r
                                .ClicksignIDExterno__c,

                            notificacao.ClicksignMessage__c
                        );


                    // ====================================================
                    // LOG
                    // ====================================================

                    logger
                    .setIntegrationName('Clicksign')
                    .setOperation('Criar notificação')
                    .setApexClass('ClicksignNotificacaoUpdateService')
                    .setApexMethod('integrateClicksignNotificacoes')
                    .setClicksignNotificacao(notificacao.Id)   // vincula o log ao registro
                    .setEndpoint(result.endpoint)
                    .setMethod(result.method)
                    .setRequestBody(result.request != null ? result.request.getBody() : null)
                    .setResponseBody(result.responseBody)
                    .setStatusCode(result.statusCode)
                    .setDurationMs(result.durationMs)
                    .setExecutedAt(result.executedAt)
                    .setSuccess(result.success)
                    .add();   // <-- faltava

                if (!result.success) {
                    continue;
                }


                    // ====================================================
                    // SE O CALLOUT FALHOU
                    // ====================================================

                    if (
                        !result.success
                    ) {
                        continue;
                    }


                    // ====================================================
                    // EXTRAI ID EXTERNO
                    // ====================================================

                    Map<String, Object> res =
                        (Map<String, Object>)
                            JSON.deserializeUntyped(
                                result.responseBody
                            );


                    Map<String, Object> data =
                        res.containsKey('data')
                            ? (Map<String, Object>) res.get('data')
                            : null;

                    String externalId =
                        data != null &&
                        data.containsKey('id')
                            ? (String) data.get('id')
                            : null;


                    if (
                        String.isBlank(externalId)
                    ) {

                        throw new CalloutException(
                            'ID da notificação não retornado pela Clicksign.'
                        );
                    }


                    // ====================================================
                    // PREPARA UPDATE
                    //
                    // NÃO FAZ DML AQUI.
                    // Todos os callouts precisam terminar primeiro.
                    // ====================================================

                    updates.add(
                        new ClicksignNotificacao__c(
                            Id = notificacao.Id,
                            ClicksignIDExterno__c = externalId
                        )
                    );
                }

            } catch (Exception e) {

                logger
                    .setIntegrationName('Clicksign')
                    .setOperation(
                        'Erro ao criar notificação'
                    )
                    .setApexClass(
                        'ClicksignNotificacaoUpdateService'
                    )
                    .setApexMethod(
                        'integrateClicksignNotificacoes'
                    )
                    .setClicksignNotificacao(
                        notificacao.Id
                    )
                    .setSuccess(false)
                    .setErrorMessage(
                        e.getMessage()
                    )
                    .setexceptionStackTrace(
                        e.getStackTraceString()
                    )
                    .add();
            }
        }


        // ============================================================
        // DML
        //
        // Todos os callouts acima já terminaram.
        // Agora podemos atualizar os registros.
        // ============================================================

        if (!updates.isEmpty()) {
            TriggerHandler.bypass('ClicksignNotificacaoTriggerHandler');
            try {
                update updates;
            } finally {
                TriggerHandler.clearBypass('ClicksignNotificacaoTriggerHandler');
            }
        }


        // ============================================================
        // SALVA LOGS
        // ============================================================

        logger.doInsert();
    }
}