public without sharing class D4signSignerTriggerHandler extends TriggerHandler {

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
    private static void enqueueIntegration(List<D4signSigner__c> signers) {

        Set<Id> signerIds = new Set<Id>();

        for (D4signSigner__c signer : signers) {
            if (signer.Id != null && signer.ClicksignIntegrar__c) {
                signerIds.add(signer.Id);
            }
        }

        if (!signerIds.isEmpty()) {
            System.enqueueJob(
                new D4signSignerQueueableIntegration(
                    new List<Id>(signerIds)
                )
            );
        }
    }
}


// public without sharing class D4signSignerTriggerHandler extends TriggerHandler {

// public override void afterInsert() {
//     System.debug('### ENTROU NO AFTER INSERT');
//     publishD4signSignerIntegrate(Trigger.new);
// }

// public override void afterUpdate() {
//     System.debug('### ENTROU NO AFTER UPDATE');
//     publishD4signSignerIntegrate(Trigger.new);
// }


//     private static void publishD4signSignerIntegrate(List<D4signSigner__c> signers) {

//         List<D4signIntegration__e> events = new List<D4signIntegration__e>();

//         for (D4signSigner__c signer : signers) {
//             events.add(new D4signIntegration__e(
//                 D4signSigner__c = signer.Id
//             ));
//         }

//         if (!events.isEmpty()) {
//             List<Database.SaveResult> results = EventBus.publish(events);

//             for (Database.SaveResult sr : results) {
//                 if (!sr.isSuccess()) {
//                     for (Database.Error err : sr.getErrors()) {
//                         System.debug(
//                             LoggingLevel.ERROR,
//                             'Erro ao publicar Platform Event: ' + err.getMessage()
//                         );
//                     }
//                 }
//             }
//         }
//     }
// }