public with sharing class ClicksignSignatarioQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
        private final List<Id> signatarioIds;

    public ClicksignSignatarioQueueableIntegration(List<Id> signatarioIds) {
        this.signatarioIds = (signatarioIds == null) 
            ? new List<Id>() 
            : new List<Id>(signatarioIds);
    }

    public void execute(QueueableContext qc) {

        if (signatarioIds.isEmpty()) return;
        
        // Pega só o primeiro
        Id currentId = signatarioIds.remove(0);

        try{
            ClicksignSignatarioUpdateService.integrateClicksignSignatario(currentId);
        } catch (Exception e){
            System.debug(LoggingLevel.ERROR, 'Falha integrando Signatario ' + currentId + ': ' + e.getMessage());
        }

        // Se ainda tem itens, enfileira novamente (CHAIN)
        if(!signatarioIds.isEmpty()){
            System.enqueueJob(
                new ClicksignSignatarioQueueableIntegration(signatarioIds)
            );
        }
    }
}