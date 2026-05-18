public without sharing class ClicksignEnvelopeTriggerHandler extends TriggerHandler {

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
    private static void enqueueIntegration(List<ClicksignEnvelope__c> envelopes) {

        Set<Id> envelopeIds = new Set<Id>();

        for (ClicksignEnvelope__c envelope : envelopes) {
            if (envelope.Id != null) {
                envelopeIds.add(envelope.Id);
            }
        }

        if (!envelopeIds.isEmpty()) {
            System.enqueueJob(
                new ClicksignEnvelopeQueueableIntegration(
                    new List<Id>(envelopeIds)
                )
            );
        }
    }
}