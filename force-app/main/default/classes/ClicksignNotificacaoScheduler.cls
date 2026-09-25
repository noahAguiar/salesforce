public class ClicksignNotificacaoScheduler
    implements Schedulable {

    private final List<Id> envelopeIds;

    public ClicksignNotificacaoScheduler(
        List<Id> envelopeIds
    ) {
        this.envelopeIds = envelopeIds;
    }

    public void execute(
        SchedulableContext context
    ) {

        if (
            envelopeIds == null ||
            envelopeIds.isEmpty()
        ) {
            return;
        }

        List<ClicksignNotificacao__c> notificacoes = [
            SELECT
                Id,
                ClicksignIntegrar__c,
                ClicksignIDExterno__c
            FROM ClicksignNotificacao__c
            WHERE ClicksignEnvelope__c IN :envelopeIds
            AND ClicksignIntegrar__c = false
            AND ClicksignIDExterno__c = null
        ];

        if (notificacoes.isEmpty()) {
            return;
        }

        // ============================================================
        // ATIVA INTEGRAÇÃO DAS NOTIFICAÇÕES
        // ============================================================

        for (
            ClicksignNotificacao__c notificacao :
            notificacoes
        ) {
            notificacao.ClicksignIntegrar__c = true;
        }

        // ============================================================
        // EVITA QUE O UPDATE DISPARA A PRÓPRIA TRIGGER
        // ============================================================

        TriggerHandler.bypass(
            'ClicksignNotificacaoTriggerHandler'
        );

        try {

            update notificacoes;

        } finally {

            TriggerHandler.clearBypass(
                'ClicksignNotificacaoTriggerHandler'
            );
        }

        // ============================================================
        // ENVIA PARA O RATE LIMITER
        // ============================================================

        List<Id> notificacaoIds =
            new List<Id>();

        for (
            ClicksignNotificacao__c notificacao :
            notificacoes
        ) {
            notificacaoIds.add(
                notificacao.Id
            );
        }

        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                notificacaoIds,
                'NOTIFICACAO',
                false
            )
        );
    }


    // ============================================================
    // AGENDA INTEGRAÇÃO DAS NOTIFICAÇÕES
    // 7 SEGUNDOS APÓS A ATIVAÇÃO
    // ============================================================

    public static void schedule(
        List<Id> envelopeIds
    ) {

        if (
            envelopeIds == null ||
            envelopeIds.isEmpty()
        ) {
            return;
        }

        Datetime runAt =
            System.now().addSeconds(7);

        String cron =
            String.valueOf(runAt.second()) + ' ' +
            String.valueOf(runAt.minute()) + ' ' +
            String.valueOf(runAt.hour()) + ' ' +
            String.valueOf(runAt.day()) + ' ' +
            String.valueOf(runAt.month()) + ' ? ' +
            String.valueOf(runAt.year());

        String jobName =
            'ClicksignNotification_' +
            String.valueOf(
                System.now().getTime()
            );

        System.schedule(
            jobName,
            cron,
            new ClicksignNotificacaoScheduler(
                envelopeIds
            )
        );
    }
}