public without sharing class ClicksignSignatarioTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterDelete() {

        // ======================================
        // MONTA MAP DE ENVELOPE EXTERNO
        // ======================================
        Map<Id, String> envelopeExternalIdMap = new Map<Id, String>();

        for (ClicksignSignatario__c s : [
            SELECT Id, ClicksignEnvelope__r.ClicksignIDExterno__c
            FROM ClicksignSignatario__c
            WHERE Id IN :Trigger.oldMap.keySet()
            ALL ROWS
        ]) {
            envelopeExternalIdMap.put(
                s.Id,
                s.ClicksignEnvelope__r.ClicksignIDExterno__c
            );
        }

        // ======================================
        // ENQUEUE DELETE
        // ======================================
        System.enqueueJob(
            new ClicksignSignatarioQueueableIntegration(
                new List<Id>(Trigger.oldMap.keySet()),
                true,
                envelopeExternalIdMap
            )
        );
    }

    private static void enqueueIntegration(
        List<ClicksignSignatario__c> signatarios
    ) {

        Set<Id> signatarioIds = new Set<Id>();

        for (ClicksignSignatario__c signatario : signatarios) {
            if (signatario.Id != null &&
                signatario.ClicksignIntegrar__c) {

                signatarioIds.add(signatario.Id);
            }
        }

        if (!signatarioIds.isEmpty()) {

            System.enqueueJob(
                new ClicksignSignatarioQueueableIntegration(
                    new List<Id>(signatarioIds),
                    false,
                    null
                )
            );
        }
    }
}