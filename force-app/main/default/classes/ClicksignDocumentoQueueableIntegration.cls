public class ClicksignDocumentoQueueableIntegration
    implements Queueable, Database.AllowsCallouts {

    private final List<Id> documentoIds;

    public ClicksignDocumentoQueueableIntegration(
        List<Id> documentoIds
    ) {
        this.documentoIds = documentoIds;
    }

    public void execute(QueueableContext context) {

        if (
            documentoIds == null ||
            documentoIds.isEmpty()
        ) {
            return;
        }

        // =========================================
        // BUSCA DOCUMENTOS
        // =========================================
        List<ClicksignDocumento__c> documentos =
            ClicksignDocumentoDAO.getInstance()
                .getByIds(
                    new Set<Id>(documentoIds)
                );

        if (documentos.isEmpty()) {
            return;
        }

        // =========================================
        // INTEGRA DOCUMENTOS
        // =========================================
        ClicksignDocumentoUpdateService.integrateClicksignDocumentos(documentos);

        // =========================================
        // PRÓXIMA ETAPA:
        // SIGNATÁRIOS
        // =========================================
        iniciarSignatarios(documentos);
    }

    private static void iniciarSignatarios(
        List<ClicksignDocumento__c> documentos
    ) {

        Set<Id> envelopeIds =
            new Set<Id>();

        for (
            ClicksignDocumento__c documento :
            documentos
        ) {

            if (
                documento.ClicksignEnvelope__c != null
            ) {
                envelopeIds.add(
                    documento.ClicksignEnvelope__c
                );
            }
        }

        if (envelopeIds.isEmpty()) {
            return;
        }

        // =========================================
        // CONFIRMA ENVELOPES INTEGRADOS
        // =========================================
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

        if (envelopesIntegrados.isEmpty()) {
            return;
        }

        // =========================================
        // BUSCA SIGNATÁRIOS PENDENTES
        // =========================================
        List<ClicksignSignatario__c> signatarios = [
            SELECT
                Id,
                ClicksignIntegrar__c,
                ClicksignIDExterno__c
            FROM ClicksignSignatario__c
            WHERE ClicksignEnvelope__c IN :envelopesIntegrados
            AND ClicksignIntegrar__c = false
            AND ClicksignIDExterno__c = null
        ];

        if (signatarios.isEmpty()) {
            return;
        }

        // =========================================
        // AUTORIZA INTEGRAÇÃO DOS SIGNATÁRIOS
        // =========================================
        for (
            ClicksignSignatario__c signatario :
            signatarios
        ) {

            signatario.ClicksignIntegrar__c = true;
        }

        // =========================================
        // DML COM BYPASS
        // =========================================
        TriggerHandler.bypass(
            'ClicksignSignatarioTriggerHandler'
        );

        try {

            update signatarios;

        } finally {

            TriggerHandler.clearBypass(
                'ClicksignSignatarioTriggerHandler'
            );
        }

        // =========================================
        // SIGNATÁRIOS → RATE LIMITER
        // =========================================
        List<Id> signatarioIds =
            new List<Id>();

        for (
            ClicksignSignatario__c signatario :
            signatarios
        ) {

            signatarioIds.add(
                signatario.Id
            );
        }

        ClicksignRateLimitQueueable.enqueueChained(
            signatarioIds,
            'SIGNATARIO',
            false,
            null,
            null
        );
    }
}