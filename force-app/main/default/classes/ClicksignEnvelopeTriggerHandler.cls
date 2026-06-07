public without sharing class ClicksignEnvelopeTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        enqueueIntegration(Trigger.new);
    }

    private static void enqueueIntegration(List<ClicksignEnvelope__c> envelopes) {

        Set<Id> envelopeIds = new Set<Id>();

        for (ClicksignEnvelope__c envelope : envelopes) {
            if (
                envelope.Id != null &&
                (envelope.Integrar__c || envelope.AtivarEnvelope__c)
            ) {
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