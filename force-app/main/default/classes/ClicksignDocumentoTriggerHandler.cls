public without sharing class ClicksignDocumentoTriggerHandler
    extends TriggerHandler {

    public override void afterInsert() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        enqueueIntegration(Trigger.new);
    }

    private static void enqueueIntegration(
        List<ClicksignDocumento__c> documentos
    ) {

        Set<Id> documentoIds =
            new Set<Id>();

        for (
            ClicksignDocumento__c documento :
            documentos
        ) {

            if (
                documento.Id != null &&
                documento.ClicksignIntegrar__c
            ) {
                documentoIds.add(documento.Id);
            }
        }

        if (documentoIds.isEmpty()) {
            return;
        }

        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                new List<Id>(documentoIds),
                'DOCUMENTO',
                false
            )
        );
    }
}