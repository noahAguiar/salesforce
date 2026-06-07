public class ClicksignEnvelopeQueueableIntegration implements Queueable, Database.AllowsCallouts {

    private List<Id> envelopeIds;

    public ClicksignEnvelopeQueueableIntegration(List<Id> envelopeIds) {
        this.envelopeIds = envelopeIds;
    }

    public void execute(QueueableContext context) {

        List<ClicksignEnvelope__c> envelopes =
            ClicksignEnvelopeDAO.getInstance().getByIds(new Set<Id>(envelopeIds));

        ClicksignEnvelopeUpdateService.integrateClicksignEnvelopes(envelopes);
    }
}
