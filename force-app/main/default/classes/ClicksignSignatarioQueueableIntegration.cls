public with sharing class ClicksignSignatarioQueueableIntegration implements Queueable, Database.AllowsCallouts {
    private final List<Id> signatarioIds;

    public ClicksignSignatarioQueueableIntegration(List<Id> signatarioIds) {
        this.signatarioIds = (signatarioIds == null) ? new List<Id>() : new List<Id>(signatarioIds);
    }

    public void execute(QueueableContext qc) {
        if (signatarioIds.isEmpty()) return;
        for (Id signatarioId : signatarioIds) {
            try {
                ClicksignSignatarioUpdateService.integrateClicksignSignatario(signatarioId);
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Falha integrando Signatario ' + signatarioId + ': ' + e.getMessage());
            }
        }
    }
}