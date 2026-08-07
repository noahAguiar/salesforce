public without sharing class ClicksignQualificacaoTriggerHandler extends TriggerHandler {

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

        for (ClicksignQualificacao__c s : [
            SELECT Id, ClicksignEnvelope__r.ClicksignIDExterno__c
            FROM ClicksignQualificacao__c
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
            new ClicksignQualificaQueueableIntegration(
                new List<Id>(Trigger.oldMap.keySet()),
                true,
                envelopeExternalIdMap
            )
        );
    }

    private static void enqueueIntegration(
        List<ClicksignQualificacao__c> qualificacoes
    ) {

        Set<Id> qualificacaoIds = new Set<Id>();

        for (ClicksignQualificacao__c qualificacao : qualificacoes) {
            if (qualificacao.Id != null &&
                qualificacao.ClicksignIntegrar__c) {

                qualificacaoIds.add(qualificacao.Id);
            }
        }

        if (!qualificacaoIds.isEmpty()) {

            System.enqueueJob(
                new ClicksignQualificaQueueableIntegration(
                    new List<Id>(qualificacaoIds),
                    false,
                    null
                )
            );
        }
    }
}