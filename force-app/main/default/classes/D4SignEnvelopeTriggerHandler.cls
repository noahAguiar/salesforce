public without sharing class D4SignEnvelopeTriggerHandler extends TriggerHandler {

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
    private static void enqueueIntegration(List<D4SignEnvelope__c> envelopes) {

        Set<Id> envelopeIds = new Set<Id>();

        for (D4SignEnvelope__c envelope : envelopes) {
            if (envelope.Id != null && envelope.D4SignIntegrar__c) {
                envelopeIds.add(envelope.Id);
            }
        }

        if (!envelopeIds.isEmpty()) {
            System.enqueueJob(
                new D4SignEnvelopeQueueableIntegration(
                    new List<Id>(envelopeIds)
                )
            );
        }
    }
}