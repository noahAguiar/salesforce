public without sharing class ClicksignRubricaQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
    private final List<Id> rubricaIds;
    private final Boolean isDelete;
    private final Map<Id, String> envelopeExternalIdByRubricaId;

    public ClicksignRubricaQueueableIntegration(
        List<Id> rubricaIds,
        Boolean isDelete,
        Map<Id, String> envelopeExternalIdByRubricaId
    ) {
        this.rubricaIds = rubricaIds;
        this.isDelete = isDelete;
        this.envelopeExternalIdByRubricaId = envelopeExternalIdByRubricaId;
    }

    public void execute(QueueableContext context) {

        // ======================================
        // DELETE FLOW
        // ======================================
        if (isDelete) {

            List<ClicksignRubrica__c> rubricas = [
                SELECT Id, ClicksignIDExterno__c
                FROM ClicksignRubrica__c
                WHERE Id IN :rubricaIds
            ];

            ClicksignRubricaUpdateService.deleteClicksignRubricas(
                rubricas,
                envelopeExternalIdByRubricaId
            );

            return;
        }

        // ======================================
        // INSERT / UPDATE FLOW
        // ======================================
        List<ClicksignRubrica__c> rubricas =
            ClicksignRubricaDAO.getInstance().getByIds(new Set<Id>(rubricaIds));

        ClicksignRubricaUpdateService.integrateClicksignRubricas(rubricas);
    }
}