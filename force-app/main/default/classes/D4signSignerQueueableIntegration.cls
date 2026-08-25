public with sharing class D4signSignerQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
        private final List<Id> signatarioIds;
        private final Boolean isDelete;
        private final Map<Id, String> envelopeExternalIdBySignatarioId;

    public D4signSignerQueueableIntegration(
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

            List<D4SignSignatario__c> signatarios = [
                SELECT Id, D4SignKey_signer__c
                FROM D4SignSignatario__c
                WHERE Id IN :signatarioIds
            ];

            D4SignSignatarioUpdateService.deleteD4SignSignatarios(
                signatarios,
                envelopeExternalIdBySignatarioId
            );

            return;
        }
        
        
        
        List<D4SignSignatario__c> signatarios =
            D4SignSignatarioDAO.getInstance().getByIds(new Set<Id>(signatarioIds));

        D4SignSignatarioUpdateService.integrateD4SignSignatarios(signatarios);
    }
}