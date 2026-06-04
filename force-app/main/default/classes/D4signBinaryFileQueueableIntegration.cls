public with sharing class D4signBinaryFileQueueableIntegration
    implements Queueable, Database.AllowsCallouts {

    private final List<Id> binaryFileIds;

    public D4signBinaryFileQueueableIntegration(List<Id> binaryFileIds) {
        this.binaryFileIds = (binaryFileIds == null) 
            ? new List<Id>() 
            : new List<Id>(binaryFileIds);
    }

    public void execute(QueueableContext qc) {

        if (binaryFileIds.isEmpty()) return;

        // Pega só o primeiro
        Id currentId = binaryFileIds.remove(0);

        try {
            D4signBinaryFileUpdateService.integrateD4signBinaryFile(currentId);

        } catch (Exception e) {
            System.debug(
                LoggingLevel.ERROR, 
                'Erro no arquivo ' + currentId + ': ' + e.getMessage()
            );
        }

        // Se ainda tem itens, enfileira novamente (CHAIN)
        if (!binaryFileIds.isEmpty()) {
            System.enqueueJob(
                new D4signBinaryFileQueueableIntegration(binaryFileIds)
            );
        }
    }
}