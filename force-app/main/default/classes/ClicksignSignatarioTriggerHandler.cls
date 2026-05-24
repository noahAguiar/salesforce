public without sharing class ClicksignSignatarioTriggerHandler extends TriggerHandler {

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
    private static void enqueueIntegration(List<ClicksignSignatario__c> signatarios) {

        Set<Id> signatarioIds = new Set<Id>();

        for (ClicksignSignatario__c signatario : signatarios) {
            if (signatario.Id != null) {
                signatarioIds.add(signatario.Id);
            }
        }

        if (!signatarioIds.isEmpty()) {
            System.enqueueJob(
                new ClicksignSignatarioQueueableIntegration(
                    new List<Id>(signatarioIds)
                )
            );
        }
    }
}