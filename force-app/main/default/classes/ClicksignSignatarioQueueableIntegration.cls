public without sharing class ClicksignSignatarioQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
    private final List<Id> signatarioIds;
    private final Boolean isDelete;
    private final Map<Id, String> envelopeExternalIdBySignatarioId;

    public ClicksignSignatarioQueueableIntegration(
        List<Id> signatarioIds,
        Boolean isDelete,
        Map<Id, String> envelopeExternalIdBySignatarioId
    ) {
        this.signatarioIds = signatarioIds;
        this.isDelete = isDelete;
        this.envelopeExternalIdBySignatarioId = envelopeExternalIdBySignatarioId;
    }

    public void execute(QueueableContext context) {

        // ======================================
        // DELETE FLOW
        // ======================================
        if (isDelete) {

            List<ClicksignSignatario__c> signatarios = [
                SELECT Id, ClicksignIDExterno__c
                FROM ClicksignSignatario__c
                WHERE Id IN :signatarioIds
            ];

            ClicksignSignatarioUpdateService.deleteClicksignSignatarios(
                signatarios,
                envelopeExternalIdBySignatarioId
            );

            return;
        }

        // ======================================
        // INSERT / UPDATE FLOW
        // ======================================
        List<ClicksignSignatario__c> signatarios =
            ClicksignSignatarioDAO.getInstance().getByIds(new Set<Id>(signatarioIds));

        ClicksignSignatarioUpdateService.integrateClicksignSignatarios(signatarios);
    }
}