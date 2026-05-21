public with sharing class ClicksignDocumentoQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> documentoIds;

    public ClicksignDocumentoQueueableIntegration(List<Id> documentoIds) {
        this.documentoIds = (documentoIds == null) ? new List<Id>() : new List<Id>(documentoIds);
    }

    public void execute(QueueableContext qc) {
        if (documentoIds.isEmpty()) return;
        for (Id documentoId : documentoIds) {
            try {
                ClicksigndocumentoUpdateService.integrateClicksignDocumento(documentoId);
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Falha integrando Documento ' + documentoId + ': ' + e.getMessage());
            }
        }
    }
}