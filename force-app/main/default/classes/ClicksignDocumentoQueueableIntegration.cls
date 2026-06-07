public with sharing class ClicksignDocumentoQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> documentoIds;

    public ClicksignDocumentoQueueableIntegration(List<Id> documentoIds) {
        this.documentoIds = documentoIds;     
    }

    public void execute(QueueableContext context) {
        List<ClicksignDocumento__c> documentos =
            ClicksignDocumentoDAO.getInstance().getByIds(new Set<Id>(documentoIds));

        ClicksignDocumentoUpdateService.integrateClicksignDocumentos(documentos);
    }
}