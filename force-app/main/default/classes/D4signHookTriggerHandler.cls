public without sharing class D4signHookTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        System.debug('### ENTROU NO AFTER INSERT');
        eventController(Trigger.new);
    }

    public override void afterUpdate() {
        System.debug('### ENTROU NO AFTER UPDATE');
        eventController(Trigger.new);
    }

    /* ======================================
       ENVIA IDS PARA PROCESSAMENTO
       ====================================== */
    private static void eventController(List<D4signHook__c> hooks) {

        if (hooks.isEmpty()) return;

        processHookPayload(hooks);
    }

    /* ======================================
       PROCESSA O JSON DO HOOK
       ====================================== */
    private static void processHookPayload(List<D4signHook__c> hooks) {

        Map<String, HookPayload> payloads = new Map<String, HookPayload>();

        Set<String> emails = new Set<String>();
        Set<String> uuids = new Set<String>();

        // Desserializa os JSONs
        for (D4signHook__c hook : hooks) {
            if (String.isBlank(hook.Request_Body__c)) continue;

            try {
                HookPayload payload = (HookPayload) JSON.deserialize(hook.Request_Body__c, HookPayload.class);

                if (payload != null && payload.email != null && payload.uuid != null) {
                    String key = payload.email + '|' + payload.uuid;
                    payloads.put(key, payload);

                    emails.add(payload.email);
                    uuids.add(payload.uuid);
                }

            } catch (Exception e) {
                System.debug('Erro ao desserializar JSON: ' + e.getMessage());
            }
        }

        if (payloads.isEmpty()) return;

        // Busca os signatários
        List<D4signSigner__c> signers = [
            SELECT Id, D4signEmail__c, documentId__c, Assinou__c, Cancelou__c, ClicksignIntegrar__c
            FROM D4signSigner__c
            WHERE D4signEmail__c IN :emails
            AND documentId__c IN :uuids
        ];

        List<D4signSigner__c> signersToUpdate = new List<D4signSigner__c>();

        for (D4signSigner__c signer : signers) {
            String key = signer.D4signEmail__c + '|' + signer.documentId__c;

            if (payloads.containsKey(key)) {
                HookPayload payload = payloads.get(key);

                if (payload.type_post == 4) {
                    signer.Assinou__c = true;
                } else {
                    signer.Cancelou__c = true;
                }

                signer.ClicksignIntegrar__c = false;

                signersToUpdate.add(signer);
            }
        }

        if (!signersToUpdate.isEmpty()) {
            update signersToUpdate;
        }
    }

    /* ======================================
       CLASSE PARA MAPEAR O JSON
       ====================================== */
    public class HookPayload {
        public String uuid;
        public Integer type_post;
        public String message;
        public String email;
    }
}