public class ClicksignEnvelopeQueueableIntegration implements Queueable, Database.AllowsCallouts {

    private List<Id> envelopeIds;
    private final Boolean isDelete;

    public ClicksignEnvelopeQueueableIntegration(List<Id> envelopeIds, Boolean isDelete) {
        this.envelopeIds = envelopeIds;
        this.isDelete = isDelete;
    }

    public void execute(QueueableContext context) {

        // ======================================
        // DELETE FLOW
        // ======================================
        if (isDelete) {

            List<ClicksignEnvelope__c> envelopes = [
                SELECT Id, ClicksignIDExterno__c
                FROM ClicksignEnvelope__c
                WHERE Id IN :envelopeIds
            ];

            ClicksignEnvelopeUpdateService.deleteClicksignEnvelopes(
                envelopes
            );

            return;
        }

        // ======================================
        // INSERT / UPDATE FLOW
        // ======================================
        List<ClicksignEnvelope__c> envelopes =
            ClicksignEnvelopeDAO.getInstance().getByIds(new Set<Id>(envelopeIds));

        ClicksignEnvelopeUpdateService.integrateClicksignEnvelopes(envelopes);
    }
}