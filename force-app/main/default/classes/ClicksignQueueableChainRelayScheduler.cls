public class ClicksignQueueableChainRelayScheduler
    implements Schedulable {

    private final List<Id> ids;
    private final String operation;
    private final Boolean isDelete;
    private final Boolean iniciarNovaReserva;

    private final Map<Id, String> signatarioExternalIdById;
    private final Map<Id, String> envelopeExternalIdByRecordId;


    // ============================================================
    // CONSTRUTOR
    // ============================================================

    public ClicksignQueueableChainRelayScheduler(
        List<Id> ids,
        String operation,
        Boolean isDelete,
        Boolean iniciarNovaReserva,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId
    ) {

        this.ids =
            ids;

        this.operation =
            operation;

        this.isDelete =
            isDelete;

        this.iniciarNovaReserva =
            iniciarNovaReserva;

        this.signatarioExternalIdById =
            signatarioExternalIdById;

        this.envelopeExternalIdByRecordId =
            envelopeExternalIdByRecordId;
    }


    // ============================================================
    // EXECUTE
    // ============================================================
    //
    // Ao rodar aqui dentro de um Schedulable, este enqueueJob()
    // inicia uma cadeia de Queueables NOVA (profundidade 1),
    // independente de quantos elos já foram usados antes de
    // chegarmos neste ponto.
    //
    // Dois modos:
    //
    // - iniciarNovaReserva = false:
    //   os requests já foram reservados antes (fluxo normal do
    //   ClicksignRateLimitQueueable.execute()). Só continuamos
    //   direto para o Queueable de integração, sem reservar de
    //   novo.
    //
    // - iniciarNovaReserva = true:
    //   ninguém reservou nada ainda para esses ids/operation
    //   (ex.: SignatarioQueueableIntegration decidindo ativar o
    //   envelope). Precisamos começar do zero, então criamos um
    //   ClicksignRateLimitQueueable novo, que vai passar pela
    //   reserva normalmente.
    //
    // ============================================================

    public void execute(
        SchedulableContext context
    ) {

        if (iniciarNovaReserva) {

            System.enqueueJob(
                new ClicksignRateLimitQueueable(
                    ids,
                    operation,
                    isDelete,
                    signatarioExternalIdById,
                    envelopeExternalIdByRecordId
                ),
                ClicksignRateLimitQueueable.buildAsyncOptions()
            );

            return;
        }

        ClicksignRateLimitQueueable.enqueueIntegration(
            ids,
            operation,
            isDelete,
            signatarioExternalIdById,
            envelopeExternalIdByRecordId,
            true
        );
    }


    // ============================================================
    // AGENDA A CONTINUAÇÃO DA CADEIA
    // 1 SEGUNDO À FRENTE
    // ============================================================
    //
    // O atraso é só para sair do contexto síncrono/encadeado
    // atual. Não é um retry de rate limit — é só uma "troca de
    // trilho" para o Apex resetar a contagem de profundidade.
    //
    // ============================================================

    public static void relay(
        List<Id> ids,
        String operation,
        Boolean isDelete,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId
    ) {

        relay(
            ids,
            operation,
            isDelete,
            false,
            signatarioExternalIdById,
            envelopeExternalIdByRecordId
        );
    }

    public static void relay(
        List<Id> ids,
        String operation,
        Boolean isDelete,
        Boolean iniciarNovaReserva,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId
    ) {

        if (
            ids == null ||
            ids.isEmpty()
        ) {
            return;
        }

        Datetime runAt =
            System.now().addSeconds(1);

        String cron =
            String.valueOf(runAt.second()) + ' ' +
            String.valueOf(runAt.minute()) + ' ' +
            String.valueOf(runAt.hour()) + ' ' +
            String.valueOf(runAt.day()) + ' ' +
            String.valueOf(runAt.month()) + ' ? ' +
            String.valueOf(runAt.year());

        String jobName =
            'ClicksignChainRelay_' +
            operation + '_' +
            String.valueOf(
                System.now().getTime()
            );

        System.schedule(
            jobName,
            cron,
            new ClicksignQueueableChainRelayScheduler(
                ids,
                operation,
                isDelete,
                iniciarNovaReserva,
                signatarioExternalIdById,
                envelopeExternalIdByRecordId
            )
        );
    }
}