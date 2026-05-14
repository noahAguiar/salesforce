public with sharing class D4signBinaryFileQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> binaryFileIds;

    public D4signBinaryFileQueueableIntegration(List<Id> binaryFileIds) {
        this.binaryFileIds = (binaryFileIds == null) ? new List<Id>() : new List<Id>(binaryFileIds);
    }

    public void execute(QueueableContext qc) {
        if (binaryFileIds.isEmpty()) return;
        for (Id binaryFileId : binaryFileIds) {
            try {
                D4signBinaryFileUpdateService.integrateD4signBinaryFile(binaryFileId);
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Falha integrando Arquivo Binário ' + binaryFileId + ': ' + e.getMessage());
            }
        }
    }
}