public without sharing class ClicksignDocumentoTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        System.debug('### ENTROU NO AFTER INSERT');
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        System.debug('### ENTROU NO AFTER UPDATE');
        enqueueIntegration(Trigger.new);
    }

    /* ======================================
       ENVIA IDS PARA O QUEUEABLE
       ====================================== */
    private static void enqueueIntegration(List<ClicksignDocumento__c> documentos) {

        Set<Id> documentoIds = new Set<Id>();

        for (ClicksignDocumento__c documento : documentos) {
            if (documento.Id != null && documento.ClicksignClicksignIntegrar__c) {
                documentoIds.add(documento.Id);
            }
        }

        if (!documentoIds.isEmpty()) {
            System.enqueueJob(
                new ClicksignDocumentoQueueableIntegration(
                    new List<Id>(documentoIds)
                )
            );
        }
    }
}