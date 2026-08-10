public without sharing class ClicksignAutenticaQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
    private final List<Id> autenticacaoIds;
    private final Boolean isDelete;
    private final Map<Id, String> envelopeExternalIdByAutenticacaoId;

    public ClicksignAutenticaQueueableIntegration(
        List<Id> autenticacaoIds,
        Boolean isDelete,
        Map<Id, String> envelopeExternalIdByAutenticacaoId
    ) {
        this.autenticacaoIds = autenticacaoIds;
        this.isDelete = isDelete;
        this.envelopeExternalIdByAutenticacaoId = envelopeExternalIdByAutenticacaoId;
    }

    public void execute(QueueableContext context) {

        // ======================================
        // DELETE FLOW
        // ======================================
        if (isDelete) {

            List<ClicksignAutenticacao__c> autenticacoes = [
                SELECT Id, ClicksignIDExterno__c
                FROM ClicksignAutenticacao__c
                WHERE Id IN :autenticacaoIds
            ];

            ClicksignAutenticacaoUpdateService.deleteClicksignAutenticacoes(
                autenticacoes,
                envelopeExternalIdByAutenticacaoId
            );

            return;
        }

        // ======================================
        // INSERT / UPDATE FLOW
        // ======================================
        List<ClicksignAutenticacao__c> autenticacoes =
            ClicksignAutenticacaoDAO.getInstance().getByIds(new Set<Id>(autenticacaoIds));

        ClicksignAutenticacaoUpdateService.integrateClicksignAutenticacoes(autenticacoes);
    }
}