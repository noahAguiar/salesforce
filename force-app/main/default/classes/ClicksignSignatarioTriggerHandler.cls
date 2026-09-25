public without sharing class ClicksignSignatarioTriggerHandler
    extends TriggerHandler {

    public override void afterInsert() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterDelete() {

        List<Id> signatarioIds =
            new List<Id>(Trigger.oldMap.keySet());

        if (signatarioIds.isEmpty()) {
            return;
        }

        // ======================================
        // MAPA: SIGNATÁRIO → ID EXTERNO
        // ======================================
        Map<Id, String> signatarioExternalIdById =
            new Map<Id, String>();

        // ======================================
        // MAPA: SIGNATÁRIO → ENVELOPE EXTERNO
        // ======================================
        Map<Id, String> envelopeExternalIdBySignatarioId =
            new Map<Id, String>();

        for (ClicksignSignatario__c signatario : [
            SELECT
                Id,
                ClicksignIDExterno__c,
                ClicksignEnvelope__r.ClicksignIDExterno__c
            FROM ClicksignSignatario__c
            WHERE Id IN :signatarioIds
            ALL ROWS
        ]) {

            signatarioExternalIdById.put(
                signatario.Id,
                signatario.ClicksignIDExterno__c
            );

            envelopeExternalIdBySignatarioId.put(
                signatario.Id,
                signatario.ClicksignEnvelope__r != null
                    ? signatario.ClicksignEnvelope__r.ClicksignIDExterno__c
                    : null
            );
        }

        // ======================================
        // DELETE PASSA PELO RATE LIMITER
        // ======================================
        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                signatarioIds,
                'SIGNATARIO',
                true,
                signatarioExternalIdById,
                envelopeExternalIdBySignatarioId
            )
        );
    }

    private static void enqueueIntegration(
        List<ClicksignSignatario__c> signatarios
    ) {

        Set<Id> signatarioIds =
            new Set<Id>();

        for (
            ClicksignSignatario__c signatario :
            signatarios
        ) {

            if (
                signatario.Id != null &&
                signatario.ClicksignIntegrar__c
            ) {
                signatarioIds.add(
                    signatario.Id
                );
            }
        }

        if (signatarioIds.isEmpty()) {
            return;
        }

        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                new List<Id>(signatarioIds),
                'SIGNATARIO',
                false
            )
        );
    }
}