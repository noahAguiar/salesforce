public without sharing class ClicksignNotificacaoQueueableIntegration
    implements Queueable, Database.AllowsCallouts {

    private final List<Id> notificacaoIds;


    // ============================================================
    // CONSTRUTOR
    // ============================================================

    public ClicksignNotificacaoQueueableIntegration(
        List<Id> notificacaoIds
    ) {
        this.notificacaoIds = notificacaoIds;
    }


    // ============================================================
    // EXECUTE
    // ============================================================

    public void execute(
        QueueableContext context
    ) {

        if (
            notificacaoIds == null ||
            notificacaoIds.isEmpty()
        ) {
            return;
        }


        List<ClicksignNotificacao__c> notificacoes =
            ClicksignNotificacaoDAO.getInstance()
                .getByIds(
                    new Set<Id>(notificacaoIds)
                );

        if (
            notificacoes == null ||
            notificacoes.isEmpty()
        ) {
            return;
        }


        ClicksignNotificacaoUpdateService.integrateClicksignNotificacoes(notificacoes);
    }
}