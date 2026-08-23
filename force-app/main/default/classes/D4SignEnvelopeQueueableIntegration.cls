public with sharing class D4SignEnvelopeQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
        private final List<Id> documentoIds;

    public D4SignEnvelopeQueueableIntegration(List<Id> documentoIds) {
        this.documentoIds = documentoIds; 
    }

    public void execute(QueueableContext context) {

        List<D4SignEnvelope__c> documentos =
            D4SignEnvelopeDAO.getInstance().getByIds(new Set<Id>(documentoIds));

        D4SignEnvelopeUpdateService.integrateD4SignEnvelopes(documentos);
    }
}