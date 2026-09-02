public without sharing class D4SignSignatarioTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        System.debug('### SIGNATÁRIO AFTER INSERT - NÃO INTEGRA');
    }

    public override void afterUpdate() {
        System.debug('### SIGNATÁRIO AFTER UPDATE');

        List<D4SignSignatario__c> signatariosParaIntegrar =
            new List<D4SignSignatario__c>();

        for (D4SignSignatario__c signatario : Trigger.new) {

            D4SignSignatario__c antigo =
                (D4SignSignatario__c) Trigger.oldMap.get(signatario.Id);

            // Só integra quando mudar de false/null para true
            if (
                signatario.D4SignIntegrar__c == true &&
                antigo.D4SignIntegrar__c != true
            ) {
                signatariosParaIntegrar.add(signatario);
            }
        }

        enqueueIntegration(signatariosParaIntegrar);
    }

    public override void afterDelete() {

        Map<Id, String> envelopeExternalIdMap =
            new Map<Id, String>();

        for (D4SignSignatario__c s : [
            SELECT Id,
                   D4SignEnvelope__r.D4SignDocumento__r.D4SignUuid_document__c
            FROM D4SignSignatario__c
            WHERE Id IN :Trigger.oldMap.keySet()
            ALL ROWS
        ]) {
            envelopeExternalIdMap.put(
                s.Id,
                s.D4SignEnvelope__r.D4SignDocumento__r.D4SignUuid_document__c
            );
        }

        System.enqueueJob(
            new D4SignSignerQueueableIntegration(
                new List<Id>(Trigger.oldMap.keySet()),
                true,
                envelopeExternalIdMap
            )
        );
    }

    private static void enqueueIntegration(
        List<D4SignSignatario__c> signatarios
    ) {

        Set<Id> signatarioIds = new Set<Id>();

        for (D4SignSignatario__c signatario : signatarios) {

            if (signatario.Id != null) {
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