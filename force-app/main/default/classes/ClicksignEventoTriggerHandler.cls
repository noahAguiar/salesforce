public without sharing class ClicksignEventoTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        System.debug('### ENTROU NO AFTER INSERT');
        eventController(Trigger.new);
    }

    public override void afterUpdate(){
        System.debug('### ENTROU NO AFTER UPDATE');
        eventController(Trigger.new);
    }

    /* ======================================
       CONTROLLER
       ====================================== */
    private static void eventController(List<ClicksignEvento__c> events) {
        if (events.isEmpty()) return;

        processEvents(events);
    }

    /* ======================================
       PROCESSAMENTO PRINCIPAL
       ====================================== */
    private static void processEvents(List<ClicksignEvento__c> events){

        Set<String> documentKeys = new Set<String>();
        Set<String> signerKeys   = new Set<String>();

        for (ClicksignEvento__c e : events) {
            if (!String.isBlank(e.DocumentKey__c)) {
                documentKeys.add(e.DocumentKey__c);
            }
            if (!String.isBlank(e.SignerKey__c)) {
                signerKeys.add(e.SignerKey__c);
            }
        }

        /* ======================================
           BUSCA DOCUMENTOS
           ====================================== */
        Map<String, ClicksignDocumento__c> docByKey = new Map<String, ClicksignDocumento__c>();

        if (!documentKeys.isEmpty()) {
            for (ClicksignDocumento__c doc : [
                SELECT Id, Document_id__c, Status__c, Envelope__c, ClicksignIntegrar__c
                FROM ClicksignDocumento__c
                WHERE Document_id__c IN :documentKeys
            ]) {
                docByKey.put(doc.Document_id__c, doc);
            }
        }

        System.debug('### DOCUMENTOS ENCONTRADOS: ' + docByKey);
        System.debug('### RESULTADO DO SELECT DE DOCUMENTOS: ' + docByKey.values());

        /* ======================================
           BUSCA ENVELOPES
           ====================================== */
        Map<Id, ClicksignEnvelope__c> envelopeMap = new Map<Id, ClicksignEnvelope__c>();

        Set<Id> envelopeIds = new Set<Id>();
        for (ClicksignDocumento__c doc : docByKey.values()) {
            if (doc.Envelope__c != null) {
                envelopeIds.add(doc.Envelope__c);
            }
        }

        if (!envelopeIds.isEmpty()) {
            envelopeMap = new Map<Id, ClicksignEnvelope__c>([
                SELECT Id, Fase__c, Download__c, Visualizado__c, ClicksignIntegrar__c
                FROM ClicksignEnvelope__c
                WHERE Id IN :envelopeIds
            ]);
        }

        System.debug('### ENVELOPES ENCONTRADOS: ' + envelopeMap);
        System.debug('### RESULTADO DO SELECT DE ENVELOPES: ' + envelopeMap.values());

        /* ======================================
           BUSCA SIGNATÁRIOS
           ====================================== */
        Map<String, ClicksignSignatario__c> signerMap = new Map<String, ClicksignSignatario__c>();

        if (!signerKeys.isEmpty()) {
            for (ClicksignSignatario__c s : [
                SELECT Id, ClicksignIDExterno__c, Assinou__c, ClicksignIntegrar__c
                FROM ClicksignSignatario__c
                WHERE ClicksignIDExterno__c IN :signerKeys
            ]) {
                signerMap.put(s.ClicksignIDExterno__c, s);
            }
        }

        /* ======================================
           LISTAS DE UPDATE
           ====================================== */
        List<ClicksignDocumento__c> docsToUpdate = new List<ClicksignDocumento__c>();
        List<ClicksignEnvelope__c> envsToUpdate  = new List<ClicksignEnvelope__c>();
        List<ClicksignSignatario__c> signersToUpdate = new List<ClicksignSignatario__c>();

        /* ======================================
           PROCESSA EVENTOS
           ====================================== */
        for (ClicksignEvento__c event : events) {

            if (String.isBlank(event.EventName__c)) continue;

            ClicksignDocumento__c doc = docByKey.get(event.DocumentKey__c);
            ClicksignEnvelope__c env;

            if (doc != null && doc.Envelope__c != null) {
                env = envelopeMap.get(doc.Envelope__c);
            }

            switch on event.EventName__c {

                /* =============================
                   IGNORADOS
                   ============================= */
                when 'upload', 'add_image', 'close', 'auto_close',
                     'add_signer', 'remove_signer',
                     'attempts_by_whatsapp_exceeded',
                     'attempts_by_liveness_or_facematch_exceeded' {
                    continue;
                }

                /* =============================
                   CANCELAMENTOS
                   ============================= */
                when 'deadline', 'cancel', 'refusal',
                     'liveness_refused', 'facematch_refused',
                     'biometric_refused', 'documentscopy_refused',
                     'ocr_refused' {

                    if (doc != null) {
                        doc.Status__c = 'canceled';
                        doc.ClicksignIntegrar__c = false;
                        docsToUpdate.add(doc);
                    }

                    if (env != null) {
                        env.Fase__c = 'Cancelado';
                        env.ClicksignIntegrar__c = false;
                        envsToUpdate.add(env);
                    }
                }

                /* =============================
                   DOCUMENTO FINALIZADO
                   ============================= */
                when 'document_closed' {

                    if (doc != null) {
                        doc.Status__c = 'closed';
                        doc.ClicksignIntegrar__c = false;
                        docsToUpdate.add(doc);
                    }

                    if (env != null) {
                        env.Fase__c = 'Finalizado';
                        env.Download__c = '/apex/ClicksignVisualizarDocumento?docId=' + doc.Id; // preencher depois de criar a classe de visualizar documento com: /apex/ClicksignVisualizarDocumento?docId= doc.Id
                        env.ClicksignIntegrar__c = false;
                        envsToUpdate.add(env);
                    }
                }

                /* =============================
                   ASSINATURA
                   ============================= */
                when 'sign' {

                    ClicksignSignatario__c signer = signerMap.get(event.SignerKey__c);

                    if (signer != null) {
                        signer.Assinou__c = true;
                        signer.ClicksignIntegrar__c = false;
                        signersToUpdate.add(signer);
                    }
                }

                /* =============================
                   VISUALIZAÇÃO
                   ============================= */
                when 'signature_started' {

                    if (env != null) {
                        env.Visualizado__c = true;
                        env.ClicksignIntegrar__c = false;
                        envsToUpdate.add(env);
                    }
                }

                when else {
                    System.debug('Evento não tratado: ' + event.EventName__c);
                }
            }
        }

        /* ======================================
           DML FINAL (BULK)
           ====================================== */
        if (!docsToUpdate.isEmpty()) update docsToUpdate;
        if (!envsToUpdate.isEmpty()) update envsToUpdate;
        if (!signersToUpdate.isEmpty()) update signersToUpdate;
    }
}