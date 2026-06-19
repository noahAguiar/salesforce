public with sharing class D4signSignerQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
        private final List<Id> signatarioIds;

    public D4signSignerQueueableIntegration(List<Id> signatarioIds) {
        this.signatarioIds = signatarioIds; 
    }

    public void execute(QueueableContext context) {

        List<D4signSigner__c> signatarios =
            D4signSignerDAO.getInstance().getByIds(new Set<Id>(signatarioIds));

        D4signSignerUpdateService.integrateD4signSigners(signatarios);
    }
}