public without sharing class ClicksignNotificacaoTriggerHandler
    extends TriggerHandler {

    public override void afterInsert() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        enqueueIntegration(Trigger.new);
    }

    private static void enqueueIntegration(
        List<ClicksignNotificacao__c> notificacoes
    ) {

        Set<Id> notificacaoIds = new Set<Id>();

        for (
            ClicksignNotificacao__c notificacao :
            notificacoes
        ) {

            if (
                notificacao.Id != null &&
                notificacao.ClicksignIntegrar__c
            ) {
                notificacaoIds.add(notificacao.Id);
            }
        }

        if (notificacaoIds.isEmpty()) {
            return;
        }

        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                new List<Id>(notificacaoIds),
                'NOTIFICACAO',
                false
            )
        );
    }
}