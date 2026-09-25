public class ClicksignEnvelopeQueueableIntegration
    implements Queueable, Database.AllowsCallouts {

    private final List<Id> envelopeIds;
    private final Boolean isDelete;

    public ClicksignEnvelopeQueueableIntegration(
        List<Id> envelopeIds,
        Boolean isDelete
    ) {
        this.envelopeIds = envelopeIds;
        this.isDelete = isDelete;
    }

    public void execute(QueueableContext context) {

        if (
            envelopeIds == null ||
            envelopeIds.isEmpty()
        ) {
            return;
        }


        // =========================================
        // DELETE
        // =========================================

        if (isDelete) {

            List<ClicksignEnvelope__c> envelopes = [
                SELECT
                    Id,
                    ClicksignIDExterno__c
                FROM ClicksignEnvelope__c
                WHERE Id IN :envelopeIds
                ALL ROWS
            ];

            if (
                envelopes.isEmpty()
            ) {
                return;
            }

            ClicksignEnvelopeUpdateService.deleteClicksignEnvelopes(envelopes);

            return;
        }


        // =========================================
        // BUSCA ENVELOPES
        // =========================================

        List<ClicksignEnvelope__c> envelopes =
            ClicksignEnvelopeDAO.getInstance()
                .getByIds(
                    new Set<Id>(envelopeIds)
                );

        if (
            envelopes.isEmpty()
        ) {
            return;
        }


        // =========================================
        // INTEGRA ENVELOPES
        //
        // Retorna somente os envelopes cuja
        // ativação teve sucesso na Clicksign.
        // =========================================

        Set<Id> envelopesAtivados =
            ClicksignEnvelopeUpdateService.integrateClicksignEnvelopes(envelopes);


        // =========================================
        // ATIVAÇÃO → NOTIFICAÇÕES
        //
        // Somente agenda notificações para
        // envelopes efetivamente ativados.
        // =========================================

        if (
            !envelopesAtivados.isEmpty()
        ) {

            ClicksignNotificacaoScheduler.schedule(
                new List<Id>(
                    envelopesAtivados
                )
            );
        }


        // =========================================
        // INICIA DOCUMENTOS
        // =========================================

        iniciarDocumentos(
            envelopeIds
        );
    }


    // =========================================
    // INICIA DOCUMENTOS
    // =========================================

    private static void iniciarDocumentos(
        List<Id> envelopeIds
    ) {

        if (
            envelopeIds == null ||
            envelopeIds.isEmpty()
        ) {
            return;
        }


        List<ClicksignEnvelope__c> envelopes = [
            SELECT
                Id,
                ClicksignIDExterno__c
            FROM ClicksignEnvelope__c
            WHERE Id IN :envelopeIds
        ];


        Set<Id> envelopesIntegrados =
            new Set<Id>();


        for (
            ClicksignEnvelope__c envelope :
            envelopes
        ) {

            if (
                !String.isBlank(
                    envelope.ClicksignIDExterno__c
                )
            ) {

                envelopesIntegrados.add(
                    envelope.Id
                );
            }
        }


        if (
            envelopesIntegrados.isEmpty()
        ) {
            return;
        }


        List<ClicksignDocumento__c> documentos = [
            SELECT
                Id,
                ClicksignIntegrar__c,
                ClicksignIDExterno__c
            FROM ClicksignDocumento__c
            WHERE ClicksignEnvelope__c IN :envelopesIntegrados
            AND ClicksignIntegrar__c = false
            AND ClicksignIDExterno__c = null
        ];


        if (
            documentos.isEmpty()
        ) {
            return;
        }


        // =========================================
        // ATIVA INTEGRAÇÃO DOS DOCUMENTOS
        // =========================================

        for (
            ClicksignDocumento__c documento :
            documentos
        ) {

            documento.ClicksignIntegrar__c = true;
        }


        // =========================================
        // EVITA QUE O UPDATE DISPARA A TRIGGER
        // =========================================

        TriggerHandler.bypass(
            'ClicksignDocumentoTriggerHandler'
        );

        try {

            update documentos;

        } finally {

            TriggerHandler.clearBypass(
                'ClicksignDocumentoTriggerHandler'
            );
        }


        // =========================================
        // ENVIA DOCUMENTOS PARA O RATE LIMITER
        // =========================================

        List<Id> documentoIds =
            new List<Id>();


        for (
            ClicksignDocumento__c documento :
            documentos
        ) {

            documentoIds.add(
                documento.Id
            );
        }


        ClicksignRateLimitQueueable.enqueueChained(
            documentoIds,
            'DOCUMENTO',
            false,
            null,
            null
        );
    }
}