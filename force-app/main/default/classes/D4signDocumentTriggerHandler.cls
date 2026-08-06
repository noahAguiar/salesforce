public without sharing class D4signDocumentTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        System.debug('### ENTROU NO AFTER INSERT');
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        System.debug('### ENTROU NO AFTER UPDATE');
        enqueueIntegration(Trigger.new);
    }

    /* ======================================
       ENVIA IDS PARA O QUEUEABLE
       ====================================== */
    private static void enqueueIntegration(List<D4signDocument__c> documents) {

        Set<Id> documentIds = new Set<Id>();

        for (D4signDocument__c document : documents) {
            if (document.Id != null && document.ClicksignIntegrar__c) {
                documentIds.add(document.Id);
            }
        }

        if (!documentIds.isEmpty()) {
            System.enqueueJob(
                new D4signDocumentQueueableIntegration(
                    new List<Id>(documentIds)
                )
            );
        }
    }
}