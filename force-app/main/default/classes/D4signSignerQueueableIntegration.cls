public with sharing class D4signSignerQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> SignerIds;

    public D4signSignerQueueableIntegration(List<Id> SignerIds) {
        this.SignerIds = (SignerIds == null) ? new List<Id>() : new List<Id>(SignerIds);
    }

    public void execute(QueueableContext qc) {
        if (SignerIds.isEmpty()) return;
        for (Id SignerId : SignerIds) {
            try {
                D4signSignerUpdateService.integrateD4signSigner(SignerId);
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Falha integrando Signatário ' + SignerId + ': ' + e.getMessage());
            }
        }
    }
}