public without sharing class D4SignSignatarioTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        System.debug('### ENTROU NO AFTER INSERT');
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        System.debug('### ENTROU NO AFTER UPDATE');
        enqueueIntegration(Trigger.new);
    }

    public override void afterDelete(){
        // ======================================
        // MONTA MAP DE ENVELOPE EXTERNO
        // ======================================
        Map<Id, String> envelopeExternalIdMap = new Map<Id, String>();

        for (D4SignSignatario__c s : [
            SELECT Id, D4SignEnvelope__r.D4SignDocumento__r.D4SignUuid_document__c
            FROM D4SignSignatario__c
            WHERE Id IN :Trigger.oldMap.keySet()
            ALL ROWS
        ]) {
            envelopeExternalIdMap.put(
                s.Id,
                s.D4SignEnvelope__r.D4SignDocumento__r.D4SignUuid_document__c
            );
        }

        // ======================================
        // ENQUEUE DELETE
        // ======================================
        System.enqueueJob(
            new D4SignSignerQueueableIntegration(
                new List<Id>(Trigger.oldMap.keySet()),
                true,
                envelopeExternalIdMap
            )
        );
    }

    /* ======================================
       ENVIA IDS PARA O QUEUEABLE
       ====================================== */
    private static void enqueueIntegration(
        List<D4SignSignatario__c> signatarios
    ) {

        Set<Id> signatarioIds = new Set<Id>();

        for (D4SignSignatario__c signatario : signatarios) {
            if (signatario.Id != null && 
                signatario.D4SignIntegrar__c) {
                
                    signatarioIds.add(signatario.Id);
            }
        }

        if (!signatarioIds.isEmpty()) {
            System.enqueueJob(
                new D4SignSignerQueueableIntegration(
                    new List<Id>(signatarioIds),
                    false,
                    null
                )
            );
        }
    }
}


// public without sharing class D4SignSignatarioTriggerHandler extends TriggerHandler {

// public override void afterInsert() {
//     System.debug('### ENTROU NO AFTER INSERT');
//     publishD4SignSignatarioIntegrate(Trigger.new);
// }

// public override void afterUpdate() {
//     System.debug('### ENTROU NO AFTER UPDATE');
//     publishD4SignSignatarioIntegrate(Trigger.new);
// }


//     private static void publishD4SignSignatarioIntegrate(List<D4SignSignatario__c> signatarios) {

//         List<D4signIntegration__e> events = new List<D4signIntegration__e>();

//         for (D4SignSignatario__c signatario : signatarios) {
//             events.add(new D4signIntegration__e(
//                 D4SignSignatario__c = signatario.Id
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