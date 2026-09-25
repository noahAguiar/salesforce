public class ClicksignRateLimitRetryScheduler
    implements Schedulable {

    private final List<Id> recordIds;
    private final String operation;
    private final Boolean isDelete;

    private final Map<Id, String> signatarioExternalIdById;
    private final Map<Id, String> envelopeExternalIdByRecordId;


    // ============================================================
    // CONSTRUTOR COMPATIBILIDADE
    // ============================================================

    public ClicksignRateLimitRetryScheduler(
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

    public ClicksignRateLimitRetryScheduler(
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
        SchedulableContext context
    ) {

        if (
            recordIds == null ||
            recordIds.isEmpty()
        ) {
            return;
        }

        System.enqueueJob(
            new ClicksignRateLimitQueueable(
                recordIds,
                operation,
                isDelete,
                signatarioExternalIdById,
                envelopeExternalIdByRecordId
            )
        );
    }


    // ============================================================
    // SCHEDULE RETRY
    // ============================================================

    public static void scheduleRetry(
        List<Id> recordIds,
        String operation,
        Boolean isDelete,
        Datetime retryAt,
        Map<Id, String> signatarioExternalIdById,
        Map<Id, String> envelopeExternalIdByRecordId
    ) {

        if (
            recordIds == null ||
            recordIds.isEmpty()
        ) {
            return;
        }


        // ========================================================
        // GARANTE UMA DATA DE RETRY
        // ========================================================

        if (
            retryAt == null
        ) {
            retryAt =
                System.now().addSeconds(11);
        }


        // ========================================================
        // MONTA CRON
        // ========================================================

        String cron =
            String.valueOf(
                retryAt.second()
            ) + ' ' +

            String.valueOf(
                retryAt.minute()
            ) + ' ' +

            String.valueOf(
                retryAt.hour()
            ) + ' ' +

            String.valueOf(
                retryAt.day()
            ) + ' ' +

            String.valueOf(
                retryAt.month()
            ) + ' ? ' +

            String.valueOf(
                retryAt.year()
            );


        // ========================================================
        // NOME ÚNICO DO JOB
        // ========================================================

        String jobName =
            'ClicksignRetry_' +
            operation + '_' +
            String.valueOf(
                System.now().getTime()
            );


        // ========================================================
        // AGENDA O RETRY
        // ========================================================

        System.schedule(
            jobName,
            cron,
            new ClicksignRateLimitRetryScheduler(
                recordIds,
                operation,
                isDelete,
                signatarioExternalIdById,
                envelopeExternalIdByRecordId
            )
        );
    }
}