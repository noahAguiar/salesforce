public with sharing class D4signDocumentQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> documentIds;

    public D4signDocumentQueueableIntegration(List<Id> documentIds) {
        this.documentIds = (documentIds == null) ? new List<Id>() : new List<Id>(documentIds);
    }

    public void execute(QueueableContext qc) {
        if (documentIds.isEmpty()) return;
        for (Id documentId : documentIds) {
            try {
                D4signDocumentUpdateService.integrateD4signDocument(documentId);
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Falha integrando Documento ' + documentId + ': ' + e.getMessage());
            }
        }
    }
}