public without sharing class ClicksignEnvelopeTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterDelete() {
        // ======================================
        // ENQUEUE DELETE
        // ======================================
        System.enqueueJob(
            new ClicksignEnvelopeQueueableIntegration(
                new List<Id>(Trigger.oldMap.keySet()),
                true
            )
        );
    }


    private static void enqueueIntegration(List<ClicksignEnvelope__c> envelopes) {

        Set<Id> envelopeIds = new Set<Id>();

        for (ClicksignEnvelope__c envelope : envelopes) {
            if (
                envelope.Id != null &&
                envelope.ClicksignIntegrar__c
            ) {
                envelopeIds.add(envelope.Id);
            }
        }

        if (!envelopeIds.isEmpty()) {
            System.enqueueJob(
                new ClicksignEnvelopeQueueableIntegration(
                    new List<Id>(envelopeIds),
                    false
                )
            );
        }
    }
}