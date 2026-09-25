public without sharing class ClicksignEnvelopeTriggerHandler
    extends TriggerHandler {

    public override void afterInsert() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterUpdate() {
        enqueueIntegration(Trigger.new);
    }

    public override void afterDelete() {

        Set<Id> envelopeIds =
            new Set<Id>(Trigger.oldMap.keySet());

        if (envelopeIds.isEmpty()) {
            return;
        }

        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                new List<Id>(envelopeIds),
                'ENVELOPE',
                true
            ),
            ClicksignRateLimitQueueable.buildAsyncOptions()
        );
    }

    private static void enqueueIntegration(
        List<ClicksignEnvelope__c> envelopes
    ) {

        Set<Id> envelopeIds =
            new Set<Id>();

        for (
            ClicksignEnvelope__c envelope :
            envelopes
        ) {

            if (
                envelope.Id != null &&
                envelope.ClicksignIntegrar__c
            ) {

                envelopeIds.add(envelope.Id);
            }
        }

        if (envelopeIds.isEmpty()) {
            return;
        }

        // ============================================================
        // AsyncOptions.MaximumQueueableStackDepth É DEFINIDO AQUI
        // ============================================================
        //
        // Este é o job RAIZ da cadeia inteira (ENVELOPE → DOCUMENTO
        // → SIGNATARIO → possível reativação do ENVELOPE). Sem
        // declarar isso explicitamente, a org aplica o teto padrão
        // de profundidade (5, em Developer/Trial) sem AsyncInfo
        // conseguir enxergá-lo — o que faz a checagem de
        // profundidade em ClicksignRateLimitQueueable ficar cega e
        // a cadeia estourar de qualquer jeito, mesmo com 1 registro.
        //
        // ============================================================

        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                new List<Id>(envelopeIds),
                'ENVELOPE',
                false
            ),
            ClicksignRateLimitQueueable.buildAsyncOptions()
        );
    }
}