public with sharing class D4signSignerQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> SignerIds;

    public D4signSignerQueueableIntegration(List<Id> SignerIds) {
        this.SignerIds = (SignerIds == null) ? new List<Id>() : new List<Id>(SignerIds);
    }

    public void execute(QueueableContext qc) {

        Id currentId = SignerIds.remove(0);
        try {
            D4signSignerUpdateService.integrateD4signSigner(currentId);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Falha integrando Signatário ' + currentId + ': ' + e.getMessage());
        }
        if(!SignerIds.isEmpty()){
            System.enqueueJob(new D4signSignerQueueableIntegration(SignerIds));
        }

    }
}