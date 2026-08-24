public without sharing class D4SignDocumentoTriggerHandler extends TriggerHandler {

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
    private static void enqueueIntegration(List<D4SignDocumento__c> documentos) {

        Set<Id> documentoIds = new Set<Id>();

        for (D4SignDocumento__c documento : documentos) {
            if (documento.Id != null) {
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
// public without sharing class D4SignDocumentoFileTriggerHandler extends TriggerHandler {

//     public override void afterInsert() {
//         publishD4SignDocumentoFileIntegrate();
//     }

//     public override void afterUpdate() {
//         publishD4SignDocumentoFileIntegrate();
//     }

//     public static void publishD4SignDocumentoFileIntegrate() {
//         List<D4signIntegration__e> events = new List<D4signIntegration__e>();
//         for (D4SignDocumentoFile__c D4SignDocumentoFile : (List<D4SignDocumentoFile__c>) Trigger.new) {
//             D4signIntegration__e event = new D4signIntegration__e(
//                 D4SignDocumentoFile__c = D4SignDocumentoFile.Id
//             );
//             events.add(event);
//         }
//         if (events.size() > 0) {
//             EventBus.publish(events);
//         }
//     }  
// }