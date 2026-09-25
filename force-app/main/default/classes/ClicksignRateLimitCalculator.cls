public with sharing class ClicksignRateLimitCalculator {

    public class RequestInfo {

        public Id recordId;
        public Integer requests;

        public RequestInfo(
            Id recordId,
            Integer requests
        ) {
            this.recordId = recordId;
            this.requests = requests;
        }
    }

    public static List<RequestInfo> calculate(
        List<Id> recordIds,
        String operation,
        Boolean isDelete
    ) {

        List<RequestInfo> result =
            new List<RequestInfo>();

        if (
            recordIds == null ||
            recordIds.isEmpty()
        ) {
            return result;
        }

        if (isDelete) {
            return calculateDeletes(
                recordIds,
                operation
            );
        }

        if (operation == 'ENVELOPE') {
            return calculateEnvelopes(
                recordIds
            );
        }

        if (operation == 'DOCUMENTO') {
            return calculateDocumentos(
                recordIds
            );
        }

        if (operation == 'SIGNATARIO') {
            return calculateSignatarios(
                recordIds
            );
        }

        if (operation == 'NOTIFICACAO') {
            return calculateNotificacoes(
                recordIds
            );
        }

        return result;
    }

    // =====================================================
    // ENVELOPE
    // =====================================================

    private static List<RequestInfo> calculateEnvelopes(
        List<Id> envelopeIds
    ) {

        List<RequestInfo> result =
            new List<RequestInfo>();

        List<ClicksignEnvelope__c> envelopes = [
            SELECT
                Id,
                ClicksignIDExterno__c,
                ClicksignIntegrar__c,
                ClicksignStatus__c
            FROM ClicksignEnvelope__c
            WHERE Id IN :envelopeIds
        ];

        for (
            ClicksignEnvelope__c envelope :
            envelopes
        ) {

            Integer requests = 0;

            if (
                envelope.ClicksignIntegrar__c
            ) {

                // =========================================
                // CRIAÇÃO DO ENVELOPE
                // =========================================
                if (
                    String.isBlank(
                        envelope.ClicksignIDExterno__c
                    )
                ) {

                    requests = 1;
                }

                // =========================================
                // ATIVAÇÃO DO ENVELOPE
                // =========================================
                else if (
                    envelope.ClicksignStatus__c != 'running'
                ) {

                    requests = 1;
                }
            }

            result.add(
                new RequestInfo(
                    envelope.Id,
                    requests
                )
            );
        }

        return result;
    }

    // =====================================================
    // DOCUMENTO
    // =====================================================

    private static List<RequestInfo> calculateDocumentos(
        List<Id> documentoIds
    ) {

        List<RequestInfo> result =
            new List<RequestInfo>();

        List<ClicksignDocumento__c> documentos = [
            SELECT
                Id,
                ClicksignIntegrar__c,
                ClicksignIDExterno__c,
                ClicksignStatus__c,
                ClicksignContent_base64__c
            FROM ClicksignDocumento__c
            WHERE Id IN :documentoIds
        ];

        for (
            ClicksignDocumento__c documento :
            documentos
        ) {

            Integer requests = 0;

            if (
                documento.ClicksignIntegrar__c &&
                !String.isBlank(
                    documento.ClicksignContent_base64__c
                )
            ) {

                // =========================================
                // CRIAÇÃO
                // =========================================
                if (
                    String.isBlank(
                        documento.ClicksignIDExterno__c
                    )
                ) {

                    requests = 1;
                }

                // =========================================
                // REINTEGRAÇÃO / CANCELAMENTO
                // =========================================
                else if (
                    documento.ClicksignStatus__c ==
                    'canceled'
                ) {

                    requests = 1;
                }
            }

            result.add(
                new RequestInfo(
                    documento.Id,
                    requests
                )
            );
        }

        return result;
    }

    // =====================================================
    // SIGNATÁRIO
    // =====================================================

    private static List<RequestInfo> calculateSignatarios(
        List<Id> signatarioIds
    ) {

        List<RequestInfo> result =
            new List<RequestInfo>();

        List<ClicksignSignatario__c> signatarios = [
            SELECT
                Id,
                ClicksignIDExterno__c,
                ClicksignIntegrar__c,
                ClicksignInsercaoLote__c
            FROM ClicksignSignatario__c
            WHERE Id IN :signatarioIds
        ];

        if (signatarios.isEmpty()) {
            return result;
        }

        Set<Id> ids =
            new Set<Id>();

        for (
            ClicksignSignatario__c signatario :
            signatarios
        ) {

            ids.add(
                signatario.Id
            );
        }

        // ============================================================
        // MAPEIA REQUISITOS (E SE JÁ FORAM ENVIADOS NO BULK)
        // ============================================================
        //
        // A Clicksign não devolve ID externo por requisito no bulk,
        // então ClicksignQualificacao__c/Autenticacao__c.ClicksignIDExterno__c
        // são carimbados com o ID do SIGNATÁRIO quando o bulk dá certo
        // — presença desse campo aqui só indica "requisito já enviado",
        // não é um ID de requisito individual.
        //
        // ============================================================

        Map<Id, ClicksignQualificacao__c> qualificacaoBySignatario =
            new Map<Id, ClicksignQualificacao__c>();

        for (
            ClicksignQualificacao__c qualificacao :
            [
                SELECT
                    Id,
                    ClicksignSignatario__c,
                    ClicksignIDExterno__c
                FROM ClicksignQualificacao__c
                WHERE ClicksignSignatario__c IN :ids
            ]
        ) {

            qualificacaoBySignatario.put(
                qualificacao.ClicksignSignatario__c,
                qualificacao
            );
        }

        Map<Id, ClicksignAutenticacao__c> autenticacaoBySignatario =
            new Map<Id, ClicksignAutenticacao__c>();

        for (
            ClicksignAutenticacao__c autenticacao :
            [
                SELECT
                    Id,
                    ClicksignSignatario__c,
                    ClicksignIDExterno__c
                FROM ClicksignAutenticacao__c
                WHERE ClicksignSignatario__c IN :ids
            ]
        ) {

            autenticacaoBySignatario.put(
                autenticacao.ClicksignSignatario__c,
                autenticacao
            );
        }

        for (
            ClicksignSignatario__c signatario :
            signatarios
        ) {

            Integer requests = 0;

            ClicksignQualificacao__c qualificacao =
                qualificacaoBySignatario.get(
                    signatario.Id
                );

            ClicksignAutenticacao__c autenticacao =
                autenticacaoBySignatario.get(
                    signatario.Id
                );

            Boolean temRequisitosCompletos =
                signatario.ClicksignInsercaoLote__c &&
                qualificacao != null &&
                autenticacao != null;

            Boolean requisitoPendente =
                temRequisitosCompletos &&
                (
                    String.isBlank(
                        qualificacao.ClicksignIDExterno__c
                    ) ||
                    String.isBlank(
                        autenticacao.ClicksignIDExterno__c
                    )
                );

            if (
                signatario.ClicksignIntegrar__c
            ) {

                // =========================================
                // SIGNATÁRIO AINDA NÃO CRIADO
                // =========================================
                if (
                    String.isBlank(
                        signatario.ClicksignIDExterno__c
                    )
                ) {

                    // POST signatário
                    requests = 1;

                    if (requisitoPendente) {

                        // POST requisito
                        requests++;
                    }
                }

                // =========================================
                // SIGNATÁRIO JÁ CRIADO, SÓ FALTOU O BULK
                // (ex.: bateu 429 numa tentativa anterior)
                // =========================================
                else if (requisitoPendente) {

                    // POST requisito
                    requests = 1;
                }
            }

            result.add(
                new RequestInfo(
                    signatario.Id,
                    requests
                )
            );
        }

        return result;
    }

    // =====================================================
    // NOTIFICAÇÃO
    // =====================================================

    private static List<RequestInfo> calculateNotificacoes(
        List<Id> notificacaoIds
    ) {

        List<RequestInfo> result =
            new List<RequestInfo>();

        List<ClicksignNotificacao__c> notificacoes = [
            SELECT
                Id,
                ClicksignIntegrar__c,
                ClicksignIDExterno__c
            FROM ClicksignNotificacao__c
            WHERE Id IN :notificacaoIds
        ];

        for (
            ClicksignNotificacao__c notificacao :
            notificacoes
        ) {

            Integer requests = 0;

            if (
                notificacao.ClicksignIntegrar__c &&
                String.isBlank(
                    notificacao.ClicksignIDExterno__c
                )
            ) {

                requests = 1;
            }

            result.add(
                new RequestInfo(
                    notificacao.Id,
                    requests
                )
            );
        }

        return result;
    }

    // =====================================================
    // DELETE
    // =====================================================

    private static List<RequestInfo> calculateDeletes(
        List<Id> recordIds,
        String operation
    ) {

        List<RequestInfo> result =
            new List<RequestInfo>();

        if (
            operation == 'ENVELOPE'
        ) {

            List<ClicksignEnvelope__c> envelopes = [
                SELECT
                    Id,
                    ClicksignIDExterno__c
                FROM ClicksignEnvelope__c
                WHERE Id IN :recordIds
                ALL ROWS
            ];

            for (
                ClicksignEnvelope__c envelope :
                envelopes
            ) {

                Integer requests =
                    String.isBlank(
                        envelope.ClicksignIDExterno__c
                    )
                    ? 0
                    : 1;

                result.add(
                    new RequestInfo(
                        envelope.Id,
                        requests
                    )
                );
            }

            return result;
        }

        if (
            operation == 'SIGNATARIO'
        ) {

            List<ClicksignSignatario__c> signatarios = [
                SELECT
                    Id,
                    ClicksignIDExterno__c
                FROM ClicksignSignatario__c
                WHERE Id IN :recordIds
                ALL ROWS
            ];

            for (
                ClicksignSignatario__c signatario :
                signatarios
            ) {

                Integer requests =
                    String.isBlank(
                        signatario.ClicksignIDExterno__c
                    )
                    ? 0
                    : 1;

                result.add(
                    new RequestInfo(
                        signatario.Id,
                        requests
                    )
                );
            }

            return result;
        }

        return result;
    }
}