public without sharing class ClicksignSignatarioQueueableIntegration
    implements Queueable, Database.AllowsCallouts {

    private final List<Id> signatarioIds;
    private final Boolean isDelete;
    private final Map<Id, String> envelopeExternalIdBySignatarioId;
    private final Map<Id, String> signatarioExternalIdById;

    public ClicksignSignatarioQueueableIntegration(
        List<Id> signatarioIds,
        Boolean isDelete,
        Map<Id, String> envelopeExternalIdBySignatarioId,
        Map<Id, String> signatarioExternalIdById
    ) {
        this.signatarioIds = signatarioIds;
        this.isDelete = isDelete;
        this.envelopeExternalIdBySignatarioId =
            envelopeExternalIdBySignatarioId;
        this.signatarioExternalIdById =
            signatarioExternalIdById;
    }

    public void execute(
        QueueableContext context
    ) {

        if (
            signatarioIds == null ||
            signatarioIds.isEmpty()
        ) {
            return;
        }

        // =========================================
        // DELETE
        // =========================================
        if (isDelete) {

            ClicksignSignatarioUpdateService.deleteClicksignSignatarios(
                signatarioIds,
                signatarioExternalIdById,
                envelopeExternalIdBySignatarioId
            );

            return;
        }

        // =========================================
        // BUSCA SIGNATÁRIOS
        // =========================================
        List<ClicksignSignatario__c> signatarios =
            ClicksignSignatarioDAO.getInstance()
                .getByIds(
                    new Set<Id>(signatarioIds)
                );

        if (signatarios.isEmpty()) {
            return;
        }

        // =========================================
        // INTEGRA SIGNATÁRIOS
        // =========================================
        ClicksignSignatarioUpdateService.integrateClicksignSignatarios(
                signatarios
            );

        // =========================================
        // VERIFICA SE O ENVELOPE PODE SER ATIVADO
        // =========================================
        iniciarAtivacao(signatarios);
    }

    private static void iniciarAtivacao(
        List<ClicksignSignatario__c> signatarios
    ) {

        Set<Id> envelopeIds =
            new Set<Id>();

        for (
            ClicksignSignatario__c signatario :
            signatarios
        ) {

            if (
                signatario.ClicksignEnvelope__c != null
            ) {

                envelopeIds.add(
                    signatario.ClicksignEnvelope__c
                );
            }
        }

        if (envelopeIds.isEmpty()) {
            return;
        }

        // =========================================
        // BUSCA ENVELOPES
        // =========================================
        List<ClicksignEnvelope__c> envelopes = [
            SELECT
                Id,
                ClicksignIDExterno__c,
                ClicksignStatus__c,
                ClicksignIntegrar__c
            FROM ClicksignEnvelope__c
            WHERE Id IN :envelopeIds
        ];

        if (envelopes.isEmpty()) {
            return;
        }

        Set<Id> envelopesProntos =
            new Set<Id>();

        // =========================================
        // BUSCA TODOS OS SIGNATÁRIOS
        // =========================================
        List<ClicksignSignatario__c> todosSignatarios = [
            SELECT
                Id,
                ClicksignEnvelope__c,
                ClicksignIDExterno__c
            FROM ClicksignSignatario__c
            WHERE ClicksignEnvelope__c IN :envelopeIds
        ];

        Map<Id, Integer> totalPorEnvelope =
            new Map<Id, Integer>();

        Map<Id, Integer> integradosPorEnvelope =
            new Map<Id, Integer>();

        for (
            ClicksignSignatario__c signatario :
            todosSignatarios
        ) {

            Id envelopeId =
                signatario.ClicksignEnvelope__c;

            if (
                !totalPorEnvelope.containsKey(
                    envelopeId
                )
            ) {

                totalPorEnvelope.put(
                    envelopeId,
                    0
                );

                integradosPorEnvelope.put(
                    envelopeId,
                    0
                );
            }

            totalPorEnvelope.put(
                envelopeId,
                totalPorEnvelope.get(envelopeId) + 1
            );

            if (
                !String.isBlank(
                    signatario.ClicksignIDExterno__c
                )
            ) {

                integradosPorEnvelope.put(
                    envelopeId,
                    integradosPorEnvelope.get(envelopeId) + 1
                );
            }
        }

        // =========================================
        // IDENTIFICA ENVELOPES PRONTOS
        // =========================================
        for (
            ClicksignEnvelope__c envelope :
            envelopes
        ) {

            Integer total =
                totalPorEnvelope.get(
                    envelope.Id
                );

            Integer integrados =
                integradosPorEnvelope.get(
                    envelope.Id
                );

            if (
                total != null &&
                total > 0 &&
                integrados == total &&
                !String.isBlank(
                    envelope.ClicksignIDExterno__c
                ) &&
                envelope.ClicksignStatus__c != 'running'
            ) {

                envelopesProntos.add(
                    envelope.Id
                );
            }
        }

        if (envelopesProntos.isEmpty()) {
            return;
        }

        // =========================================
        // MARCA ENVELOPE PARA ATIVAÇÃO
        // =========================================
        List<ClicksignEnvelope__c> envelopesParaAtivar =
            new List<ClicksignEnvelope__c>();

        for (
            ClicksignEnvelope__c envelope :
            envelopes
        ) {

            if (
                envelopesProntos.contains(
                    envelope.Id
                )
            ) {

                envelopesParaAtivar.add(
                    new ClicksignEnvelope__c(
                        Id = envelope.Id,
                        ClicksignIntegrar__c = true
                    )
                );
            }
        }

        if (
            envelopesParaAtivar.isEmpty()
        ) {
            return;
        }

        // =========================================
        // DML COM BYPASS
        // =========================================
        TriggerHandler.bypass(
            'ClicksignEnvelopeTriggerHandler'
        );

        try {

            update envelopesParaAtivar;

        } finally {

            TriggerHandler.clearBypass(
                'ClicksignEnvelopeTriggerHandler'
            );
        }

        // =========================================
        // ENVELOPE → RATE LIMITER
        // =========================================
        //
        // Usamos a mesma operação 'ENVELOPE' usada na criação.
        // calculateEnvelopes() já decide sozinho, olhando o
        // estado do registro, se é criação (sem IDExterno) ou
        // ativação (com IDExterno e status != 'running') — que
        // é exatamente o caso aqui.
        //
        // =========================================
        List<Id> envelopeIdsParaAtivar =
            new List<Id>();

        for (
            ClicksignEnvelope__c envelope :
            envelopesParaAtivar
        ) {

            envelopeIdsParaAtivar.add(
                envelope.Id
            );
        }

        ClicksignRateLimitQueueable.enqueueChained(
            envelopeIdsParaAtivar,
            'ENVELOPE',
            false,
            null,
            null
        );
    }
}