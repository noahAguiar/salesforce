public without sharing class D4signBinaryFileTriggerHandler extends TriggerHandler {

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
    private static void enqueueIntegration(List<D4signBinaryFile__c> binaryFiles) {

        Set<Id> binaryFileIds = new Set<Id>();

        for (D4signBinaryFile__c binaryFile : binaryFiles) {
            if (binaryFile.Id != null) {
                binaryFileIds.add(binaryFile.Id);
            }
        }

        if (!binaryFileIds.isEmpty()) {
            System.enqueueJob(
                new D4signBinaryFileQueueableIntegration(
                    new List<Id>(binaryFileIds)
                )
            );
        }
    }
}
// public without sharing class D4signBinaryFileTriggerHandler extends TriggerHandler {

//     public override void afterInsert() {
//         publishD4signBinaryFileIntegrate();
//     }

//     public override void afterUpdate() {
//         publishD4signBinaryFileIntegrate();
//     }

//     public static void publishD4signBinaryFileIntegrate() {
//         List<D4signIntegration__e> events = new List<D4signIntegration__e>();
//         for (D4signBinaryFile__c D4signBinaryFile : (List<D4signBinaryFile__c>) Trigger.new) {
//             D4signIntegration__e event = new D4signIntegration__e(
//                 D4signBinaryFile__c = D4signBinaryFile.Id
//             );
//             events.add(event);
//         }
//         if (events.size() > 0) {
//             EventBus.publish(events);
//         }
//     }  
// }