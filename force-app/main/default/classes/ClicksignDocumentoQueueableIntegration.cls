public with sharing class ClicksignDocumentoQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> documentoIds;

    public ClicksignDocumentoQueueableIntegration(List<Id> documentoIds) {
        this.documentoIds = (documentoIds == null) ? new List<Id>() : new List<Id>(documentoIds);
    }

    public void execute(QueueableContext qc) {
        Id currentId = documentoIds.remove(0);
        try {
            ClicksignDocumentoUpdateService.integrateClicksignDocumento(currentId);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Falha integrando Documento ' + currentId + ': ' + e.getMessage());
        }
        if(!documentoIds.isEmpty()){
            System.enqueueJob(new ClicksignDocumentoQueueableIntegration(DocumentoIds));
        }
    }
}