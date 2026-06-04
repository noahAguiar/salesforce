public with sharing class D4signDocumentQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> documentIds;

    public D4signDocumentQueueableIntegration(List<Id> documentIds) {
        this.documentIds = (documentIds == null) ? new List<Id>() : new List<Id>(documentIds);
    }

    public void execute(QueueableContext qc) {
        
        Id currentId = documentIds.remove(0);
        try {
            D4signDocumentUpdateService.integrateD4signDocument(currentId);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Falha integrando Documento ' + currentId + ': ' + e.getMessage());
        }
        if(!documentIds.isEmpty()){
            System.enqueueJob(new D4signDocumentQueueableIntegration(documentIds));
        }
    }
}