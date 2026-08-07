public without sharing class ClicksignQualificaQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
    private final List<Id> qualificacaoIds;
    private final Boolean isDelete;
    private final Map<Id, String> envelopeExternalIdByQualificacaoId;

    public ClicksignQualificaQueueableIntegration(
        List<Id> qualificacaoIds,
        Boolean isDelete,
        Map<Id, String> envelopeExternalIdByQualificacaoId
    ) {
        this.qualificacaoIds = qualificacaoIds;
        this.isDelete = isDelete;
        this.envelopeExternalIdByQualificacaoId = envelopeExternalIdByQualificacaoId;
    }

    public void execute(QueueableContext context) {

        // ======================================
        // DELETE FLOW
        // ======================================
        if (isDelete) {

            List<ClicksignQualificacao__c> qualificacoes = [
                SELECT Id, ClicksignIDExterno__c
                FROM ClicksignQualificacao__c
                WHERE Id IN :qualificacaoIds
            ];

            ClicksignQualificacaoUpdateService.deleteClicksignQualificacoes(
                qualificacoes,
                envelopeExternalIdByQualificacaoId
            );

            return;
        }

        // ======================================
        // INSERT / UPDATE FLOW
        // ======================================
        List<ClicksignQualificacao__c> qualificacoes =
            ClicksignQualificacaoDAO.getInstance().getByIds(new Set<Id>(qualificacaoIds));

        ClicksignQualificacaoUpdateService.integrateClicksignQualificacoes(qualificacoes);
    }
}