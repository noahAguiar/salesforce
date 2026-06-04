public with sharing class ClicksignEnvelopeQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> envelopeIds;

    public ClicksignEnvelopeQueueableIntegration(List<Id> envelopeIds) {
        this.envelopeIds = (envelopeIds == null) ? new List<Id>() : new List<Id>(envelopeIds);
    }

    public void execute(QueueableContext qc) {
        
        Id currentId = envelopeIds.remove(0);
        try {
            ClicksignEnvelopeUpdateService.integrateClicksignEnvelope(currentId);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Falha integrando Envelope ' + currentId + ': ' + e.getMessage());
        }

        if(!envelopeIds.isEmpty()){
            System.enqueueJob(new ClicksignEnvelopeQueueableIntegration(envelopeIds));
        }
    }
}