public without sharing class D4SignDocumentoTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        System.debug('### ENTROU NO AFTER INSERT');
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        System.debug('### ENTROU NO AFTER UPDATE');
        enqueueIntegration(Trigger.new);
    }

    private static void enqueueIntegration(List<D4SignDocumento__c> documentos) {

        Set<Id> documentoIds = new Set<Id>();

        for (D4SignDocumento__c documento : documentos) {

            if (
                documento.Id != null &&
                documento.D4SignIntegrar__c == true
            ) {
                documentoIds.add(documento.Id);
            }
        }

        if (!documentoIds.isEmpty()) {
            System.enqueueJob(
                new D4SignDocumentoQueueableIntegration(
                    new List<Id>(documentoIds)
                )
            );
        }
    }
}