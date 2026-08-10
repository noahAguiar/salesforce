public without sharing class ClicksignNotificacaoQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
    private final List<Id> notificacaoIds;
    private final Boolean isDelete;
    private final Map<Id, String> envelopeExternalIdByNotificacaoId;

    public ClicksignNotificacaoQueueableIntegration(
        List<Id> notificacaoIds
    ) {
        this.notificacaoIds = notificacaoIds;
        this.isDelete = isDelete;
        this.envelopeExternalIdByNotificacaoId = envelopeExternalIdByNotificacaoId;
    }

    public void execute(QueueableContext context) {

        // ======================================
        // INSERT / UPDATE FLOW
        // ======================================
        List<ClicksignNotificacao__c> notificacoes =
            ClicksignNotificacaoDAO.getInstance().getByIds(new Set<Id>(notificacaoIds));

        ClicksignNotificacaoUpdateService.integrateClicksignNotificacoes(notificacoes);
    }
}