public with sharing class ClicksignEnvelopeQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> envelopeIds;

    public ClicksignEnvelopeQueueableIntegration(List<Id> envelopeIds) {
        this.envelopeIds = (envelopeIds == null) ? new List<Id>() : new List<Id>(envelopeIds);
    }

    public void execute(QueueableContext qc) {
        if (envelopeIds.isEmpty()) return;
        for (Id envelopeId : envelopeIds) {
            try {
                ClicksignEnvelopeUpdateService.integrateClicksignEnvelope(envelopeId);
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Falha integrando Envelope ' + envelopeId + ': ' + e.getMessage());
            }
        }
    }
}