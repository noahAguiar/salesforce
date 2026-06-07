public with sharing class ClicksignSignatarioQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
        private final List<Id> signatarioIds;

    public ClicksignSignatarioQueueableIntegration(List<Id> signatarioIds) {
        this.signatarioIds = signatarioIds; 
    }

    public void execute(QueueableContext context) {

        List<ClicksignSignatario__c> signatarios =
            ClicksignSignatarioDAO.getInstance().getByIds(new Set<Id>(signatarioIds));

        ClicksignSignatarioUpdateService.integrateClicksignSignatarios(signatarios);
    }
}