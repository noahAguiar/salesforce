public without sharing class ClicksignAutenticacaoTriggerHandler extends TriggerHandler {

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

        for (ClicksignAutenticacao__c s : [
            SELECT Id, ClicksignEnvelope__r.ClicksignIDExterno__c
            FROM ClicksignAutenticacao__c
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
            new ClicksignAutenticaQueueableIntegration(
                new List<Id>(Trigger.oldMap.keySet()),
                true,
                envelopeExternalIdMap
            )
        );
    }

    private static void enqueueIntegration(
        List<ClicksignAutenticacao__c> autenticacoes
    ) {

        Set<Id> autenticacaoIds = new Set<Id>();

        for (ClicksignAutenticacao__c autenticacao : autenticacoes) {
            if (autenticacao.Id != null &&
                autenticacao.ClicksignIntegrar__c) {

                autenticacaoIds.add(autenticacao.Id);
            }
        }

        if (!autenticacaoIds.isEmpty()) {

            System.enqueueJob(
                new ClicksignAutenticaQueueableIntegration(
                    new List<Id>(autenticacaoIds),
                    false,
                    null
                )
            );
        }
    }
}