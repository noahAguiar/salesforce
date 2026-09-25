public class ClicksignRateLimitQueueable implements Queueable {

    // ============================================================
    // TETO EXPLÍCITO DE PROFUNDIDADE DA CADEIA
    // ============================================================
    //
    // O padrão da plataforma (5, em orgs Developer/Trial) é
    // aplicado de verdade mesmo sem AsyncOptions — só que, sem
    // AsyncOptions, AsyncInfo.hasMaxStackDepth() retorna false e
    // getMaximumQueueableStackDepth() não reflete esse teto. Ou
    // seja: o limite existe, mas fica invisível pra introspecção.
    //
    // Por isso definimos esse valor explicitamente em TODO
    // enqueueJob do fluxo — isso levanta o teto real da org e
    // faz o AsyncInfo passar a enxergá-lo em qualquer ponto da
    // cadeia, tornando a checagem de profundidade confiável.
    //
    // ============================================================

    public static final Integer MAXIMUM_QUEUEABLE_STACK_DEPTH = 20;

    private final List<Id> recordIds;
    private final String operation;
    private final Boolean isDelete;

    private final Map<Id, String> signatarioExternalIdById;
    private final Map<Id, String> envelopeExternalIdByRecordId;


    // ============================================================
    // CONSTRUTOR SIMPLES
    // ============================================================

    public ClicksignRateLimitQueueable(
        List<Id> recordIds,
        String operation,
        Boolean isDelete
    ) {
        this(
            recordIds,
            operation,
            isDelete,
            null,
            null
        );
    }


    // ============================================================
    // CONSTRUTOR COMPLETO
    // ============================================================

    public ClicksignRateLimitQueueable(
        List<Id> recordIds,
        String operation,
        Boolean isDelete,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId
    ) {

        this.recordIds =
            recordIds;

        this.operation =
            operation;

        this.isDelete =
            isDelete;

        this.signatarioExternalIdById =
            signatarioExternalIdById;

        this.envelopeExternalIdByRecordId =
            envelopeExternalIdByRecordId;
    }


    // ============================================================
    // EXECUTE
    // ============================================================

    public void execute(
        QueueableContext context
    ) {

        if (
            recordIds == null ||
            recordIds.isEmpty()
        ) {
            return;
        }


        // ========================================================
        // CALCULA QUANTOS REQUESTS CADA REGISTRO PRECISA
        // ========================================================

        List<ClicksignRateLimitCalculator.RequestInfo>
            requestInfos =
                ClicksignRateLimitCalculator.calculate(
                    recordIds,
                    operation,
                    isDelete
                );


        if (
            requestInfos == null ||
            requestInfos.isEmpty()
        ) {
            return;
        }


        // ========================================================
        // SEPARA OS REGISTROS QUE CABEM NA JANELA
        // ========================================================

        List<Id> idsToProcess =
            new List<Id>();

        List<Id> pendingIds =
            new List<Id>();

        Integer requestsToReserve = 0;


        for (
            ClicksignRateLimitCalculator.RequestInfo info :
            requestInfos
        ) {

            if (
                info == null ||
                info.recordId == null ||
                info.requests == null ||
                info.requests <= 0
            ) {
                continue;
            }


            // ----------------------------------------------------
            // NÃO ULTRAPASSA O LIMITE DE 18 REQUESTS
            // ----------------------------------------------------

            if (
                requestsToReserve +
                info.requests >
                ClicksignRateLimiter.MAX_REQUESTS_PER_WINDOW
            ) {

                pendingIds.add(
                    info.recordId
                );

                continue;
            }


            requestsToReserve +=
                info.requests;

            idsToProcess.add(
                info.recordId
            );
        }


        // ========================================================
        // NENHUM REGISTRO CABE NA JANELA
        // ========================================================

        if (
            idsToProcess.isEmpty()
        ) {

            if (
                !pendingIds.isEmpty()
            ) {

                ClicksignRateLimitRetryScheduler.scheduleRetry(
                    pendingIds,
                    operation,
                    isDelete,
                    System.now().addSeconds(11),
                    signatarioExternalIdById,
                    envelopeExternalIdByRecordId
                );
            }

            return;
        }


        // ========================================================
        // RESERVA OS REQUESTS
        // ========================================================
        //
        // IMPORTANTE:
        //
        // reserveSlots() faz DML no registro
        // ClicksignRateWindow__c.
        //
        // Portanto, NÃO fazemos callout nesta transação.
        //
        // Primeiro reservamos.
        // Depois criamos outro Queueable.
        //
        // ========================================================

        ClicksignRateLimiter.ReservationResult
            reservation =
                ClicksignRateLimiter.reserveSlots(
                    requestsToReserve
                );


        // ========================================================
        // NÃO CONSEGUIU RESERVAR
        // ========================================================

        if (
            !reservation.isFullyGranted()
        ) {

            List<Id> retryIds =
                new List<Id>();

            retryIds.addAll(
                idsToProcess
            );

            retryIds.addAll(
                pendingIds
            );


            ClicksignRateLimitRetryScheduler.scheduleRetry(
                retryIds,
                operation,
                isDelete,
                reservation.retryAt,
                signatarioExternalIdById,
                envelopeExternalIdByRecordId
            );

            return;
        }


        // ========================================================
        // RESERVA CONCEDIDA
        // ========================================================
        //
        // A partir daqui NÃO fazemos callout.
        //
        // Apenas enfileiramos o Queueable que fará
        // efetivamente os callouts em outra transação.
        //
        // ========================================================

        dispatchIntegration(
            idsToProcess,
            operation,
            isDelete,
            signatarioExternalIdById,
            envelopeExternalIdByRecordId
        );


        // ========================================================
        // REGISTROS QUE SOBRARAM
        // ========================================================

        if (
            !pendingIds.isEmpty()
        ) {

            ClicksignRateLimitRetryScheduler.scheduleRetry(
                pendingIds,
                operation,
                isDelete,
                reservation.retryAt,
                signatarioExternalIdById,
                envelopeExternalIdByRecordId
            );
        }
    }


    // ============================================================
    // DECIDE COMO CONTINUAR A CADEIA
    // ============================================================
    //
    // O Apex limita a profundidade de Queueables encadeados via
    // System.enqueueJob (o padrão em orgs Developer/Trial é 5).
    //
    // Como ENVELOPE → DOCUMENTO → SIGNATARIO já usa vários elos
    // dessa cadeia (RateLimitQueueable + XxxQueueableIntegration
    // para cada etapa), continuar sempre com enqueueJob direto
    // eventualmente estoura esse limite — não importa o volume
    // de registros, só o comprimento da cadeia.
    //
    // Quando estamos perto do teto, em vez de encadear direto,
    // reabrimos a cadeia através de um job agendado (Schedulable).
    // Isso conta como uma nova transação assíncrona "raiz", então
    // a profundidade volta a 1. Não repetimos reserveSlots() aqui,
    // então nenhum request extra é consumido do rate limiter.
    //
    // ============================================================

    private static void dispatchIntegration(
        List<Id> ids,
        String operation,
        Boolean isDelete,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId
    ) {

        if (
            estaPertoDoLimiteDeProfundidade()
        ) {

            ClicksignQueueableChainRelayScheduler.relay(
                ids,
                operation,
                isDelete,
                signatarioExternalIdById,
                envelopeExternalIdByRecordId
            );

            return;
        }

        enqueueIntegration(
            ids,
            operation,
            isDelete,
            signatarioExternalIdById,
            envelopeExternalIdByRecordId
        );
    }


    // ============================================================
    // PONTO DE ENTRADA SEGURO PARA NOVOS JOBS DA CADEIA
    // ============================================================
    //
    // Use este método — em vez de
    // "System.enqueueJob(new ClicksignRateLimitQueueable(...))"
    // direto — sempre que uma classe de integração precisar
    // reiniciar o rate limiter para OUTRA operação a partir de
    // dentro do seu próprio execute(). Exemplo: o
    // ClicksignSignatarioQueueableIntegration, ao decidir ativar
    // o envelope depois que todos os signatários foram
    // integrados.
    //
    // Isso garante que esse novo elo também respeita o teto de
    // profundidade da cadeia de Queueables.
    //
    // ============================================================

    public static void enqueueChained(
        List<Id> ids,
        String operation,
        Boolean isDelete,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId
    ) {

        if (
            ids == null ||
            ids.isEmpty()
        ) {
            return;
        }

        if (
            estaPertoDoLimiteDeProfundidade()
        ) {

            ClicksignQueueableChainRelayScheduler.relay(
                ids,
                operation,
                isDelete,
                true,
                signatarioExternalIdById,
                envelopeExternalIdByRecordId
            );

            return;
        }

        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                ids,
                operation,
                isDelete,
                signatarioExternalIdById,
                envelopeExternalIdByRecordId
            )
        );
    }


    // ============================================================
    // CONSTRÓI O AsyncOptions COM O TETO EXPLÍCITO
    // ============================================================
    //
    // Público para que ClicksignEnvelopeTriggerHandler e
    // ClicksignQueueableChainRelayScheduler (pontos que também
    // iniciam uma cadeia nova) usem o MESMO valor.
    //
    // ============================================================

    public static AsyncOptions buildAsyncOptions() {

        AsyncOptions options =
            new AsyncOptions();

        options.MaximumQueueableStackDepth =
            MAXIMUM_QUEUEABLE_STACK_DEPTH;

        return options;
    }


    // ============================================================
    // CHECAGEM COMPARTILHADA DE PROFUNDIDADE
    // ============================================================

    private static Boolean estaPertoDoLimiteDeProfundidade() {

        Integer currentDepth =
            AsyncInfo.getCurrentQueueableStackDepth();

        return
            AsyncInfo.hasMaxStackDepth() &&
            (currentDepth + 1) >=
                AsyncInfo.getMaximumQueueableStackDepth();
    }


    // ============================================================
    // ENFILEIRA A INTEGRAÇÃO REAL
    // ============================================================
    //
    // IMPORTANTE: AsyncOptions.MaximumQueueableStackDepth só pode
    // ser definido no job RAIZ de uma cadeia. Chamar
    // System.enqueueJob(job, asyncOptions) de dentro de um
    // Queueable já em execução lança
    // "System.AsyncException: Cannot reset Maximum Queueable
    // Stack Depth in a queueable".
    //
    // Por isso este método tem duas formas: a de sempre (usada
    // quando estamos continuando uma cadeia já em andamento, de
    // dentro do próprio Queueable) e a com isNewChainRoot = true
    // (usada só pelo ClicksignQueueableChainRelayScheduler, que
    // roda de dentro de um Schedulable — não de um Queueable — e
    // portanto É permitido redeclarar o teto ali).
    //
    // ============================================================

    public static void enqueueIntegration(
        List<Id> ids,
        String operation,
        Boolean isDelete,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId
    ) {

        enqueueIntegration(
            ids,
            operation,
            isDelete,
            signatarioExternalIdById,
            envelopeExternalIdByRecordId,
            false
        );
    }

    public static void enqueueIntegration(
        List<Id> ids,
        String operation,
        Boolean isDelete,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId,
        Boolean isNewChainRoot
    ) {

        if (
            ids == null ||
            ids.isEmpty()
        ) {
            return;
        }


        // ========================================================
        // ENVELOPE
        // ========================================================

        if (
            operation == 'ENVELOPE'
        ) {

            doEnqueue(
                new ClicksignEnvelopeQueueableIntegration(
                    ids,
                    isDelete
                ),
                isNewChainRoot
            );

            return;
        }


        // ========================================================
        // DOCUMENTO
        // ========================================================

        if (
            operation == 'DOCUMENTO'
        ) {

            doEnqueue(
                new ClicksignDocumentoQueueableIntegration(
                    ids
                ),
                isNewChainRoot
            );

            return;
        }


        // ========================================================
        // SIGNATÁRIO
        // ========================================================

        if (
            operation == 'SIGNATARIO'
        ) {

            doEnqueue(
                new ClicksignSignatarioQueueableIntegration(
                    ids,
                    isDelete,
                    envelopeExternalIdByRecordId,
                    signatarioExternalIdById
                ),
                isNewChainRoot
            );

            return;
        }


        // ========================================================
        // NOTIFICAÇÃO
        // ========================================================

        if (
            operation == 'NOTIFICACAO'
        ) {

            doEnqueue(
                new ClicksignNotificacaoQueueableIntegration(
                    ids
                ),
                isNewChainRoot
            );

            return;
        }
    }


    // ============================================================
    // ENFILEIRA, SÓ DECLARANDO AsyncOptions QUANDO PERMITIDO
    // ============================================================

    private static void doEnqueue(
        Queueable job,
        Boolean isNewChainRoot
    ) {

        if (isNewChainRoot) {

            System.enqueueJob(
                job,
                buildAsyncOptions()
            );

            return;
        }

        System.enqueueJob(job);
    }
}