public with sharing class D4signDocumentQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
        private final List<Id> documentoIds;

    public D4signDocumentQueueableIntegration(List<Id> documentoIds) {
        this.documentoIds = documentoIds; 
    }

    public void execute(QueueableContext context) {

        List<D4signDocument__c> documentos =
            D4signDocumentDAO.getInstance().getByIds(new Set<Id>(documentoIds));

        D4signDocumentUpdateService.integrateD4signDocuments(documentos);
    }
}