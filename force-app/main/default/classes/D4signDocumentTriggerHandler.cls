public without sharing class D4signDocumentTriggerHandler extends TriggerHandler {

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
    private static void enqueueIntegration(List<D4signDocument__c> documents) {

        Set<Id> documentIds = new Set<Id>();

        for (D4signDocument__c document : documents) {
            if (document.Id != null) {
                documentIds.add(document.Id);
            }
        }

        if (!documentIds.isEmpty()) {
            System.enqueueJob(
                new D4signDocumentQueueableIntegration(
                    new List<Id>(documentIds)
                )
            );
        }
    }
}

// public without sharing class D4signDocumentTriggerHandler extends TriggerHandler {

//     public override void afterInsert() {
//         publishD4signDocumentIntegrate();
//     }

//     public override void afterUpdate() {
//         publishD4signDocumentIntegrate();
//     }

//     public static void publishD4signDocumentIntegrate() {
//         List<D4signIntegration__e> events = new List<D4signIntegration__e>();
//         for (D4signDocument__c D4signDocument : (List<D4signDocument__c>) Trigger.new) {
//             D4signIntegration__e event = new D4signIntegration__e(
//                 D4signDocument__c = D4signDocument.Id
//             );
//             events.add(event);
//         }
//         if (events.size() > 0) {
//             EventBus.publish(events);
//         }
//     }  
// }