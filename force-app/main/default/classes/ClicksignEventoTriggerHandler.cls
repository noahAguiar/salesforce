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
            if (!String.isBlank(e.ClicksignDocumentKey__c)) {
                documentKeys.add(e.ClicksignDocumentKey__c);
            }
            if (!String.isBlank(e.ClicksignSignerKey__c)) {
                signerKeys.add(e.ClicksignSignerKey__c);
            }
        }

        /* ======================================
           BUSCA DOCUMENTOS
           ====================================== */
        Map<String, ClicksignDocumento__c> docByKey = new Map<String, ClicksignDocumento__c>();

        if (!documentKeys.isEmpty()) {
            for (ClicksignDocumento__c doc : [
                SELECT Id, ClicksignIDExterno__c, ClicksignStatus__c, ClicksignEnvelope__c, ClicksignIntegrar__c
                FROM ClicksignDocumento__c
                WHERE ClicksignIDExterno__c IN :documentKeys
            ]) {
                docByKey.put(doc.ClicksignIDExterno__c, doc);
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
            if (doc.ClicksignEnvelope__c != null) {
                envelopeIds.add(doc.ClicksignEnvelope__c);
            }
        }

        if (!envelopeIds.isEmpty()) {
            envelopeMap = new Map<Id, ClicksignEnvelope__c>([
                SELECT Id, ClicksignStatus__c, ClicksignDisponivelDownload__c, ClicksignVisualizado__c, ClicksignIntegrar__c, ClicksignDocumentKey__c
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
                SELECT Id, ClicksignIDExterno__c, ClicksignAssinou__c, ClicksignIntegrar__c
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

            if (String.isBlank(event.Name)) continue;

            ClicksignDocumento__c doc = docByKey.get(event.ClicksignDocumentKey__c);
            ClicksignEnvelope__c env;

            if (doc != null && doc.ClicksignEnvelope__c != null) {
                env = envelopeMap.get(doc.ClicksignEnvelope__c);
            }

            switch on event.Name {

                /* =============================
                   IGNORADOS
                   ============================= */
                when 'add_image', 'close', 'auto_close',
                     'add_signer', 'remove_signer',
                     'attempts_by_whatsapp_exceeded',
                     'attempts_by_liveness_or_facematch_exceeded' {
                    continue;
                }

                /* =============================
                   DOCUMENTO RUNNING
                   ============================= */
                when 'running' {

                    if (doc != null) {
                        doc.ClicksignStatus__c = 'running';
                        doc.ClicksignIntegrar__c = false;
                        docsToUpdate.add(doc);
                    }
                }


                /* =============================
                   CANCELAMENTOS
                   ============================= */
                when 'deadline', 'cancel', 'refusal',
                     'liveness_refused', 'facematch_refused',
                     'biometric_refused', 'documentscopy_refused',
                     'ocr_refused' {

                    if (doc != null) {
                        doc.ClicksignStatus__c = 'canceled';
                        doc.ClicksignIntegrar__c = false;
                        docsToUpdate.add(doc);
                    }

                    if (env != null) {
                        env.ClicksignStatus__c = 'canceled';
                        env.ClicksignIntegrar__c = false;
                        envsToUpdate.add(env);
                    }
                }

                /* =============================
                   DOCUMENTO FINALIZADO
                   ============================= */
                when 'document_closed' {

                    if (doc != null) {
                        doc.ClicksignStatus__c = 'closed';
                        doc.ClicksignIntegrar__c = false;
                        docsToUpdate.add(doc);
                    }

                    if (env != null) {
                        env.ClicksignStatus__c = 'closed';
                        env.ClicksignDisponivelDownload__c = true;
                        env.ClicksignDocumentKey__c = event.ClicksignDocumentKey__c;
                        env.ClicksignIntegrar__c = false;
                        envsToUpdate.add(env);
                    }
                }

                /* =============================
                   ASSINATURA
                   ============================= */
                when 'sign' {

                    ClicksignSignatario__c signer = signerMap.get(event.ClicksignSignerKey__c);

                    if (signer != null) {
                        signer.ClicksignAssinou__c = true;
                        signer.ClicksignIntegrar__c = false;
                        signersToUpdate.add(signer);
                    }
                }

                /* =============================
                   VISUALIZAÇÃO
                   ============================= */
                when 'signature_started' {

                    if (env != null) {
                        env.ClicksignVisualizado__c = true;
                        env.ClicksignIntegrar__c = false;
                        envsToUpdate.add(env);
                    }
                }

                when else {
                    System.debug('Evento não tratado: ' + event.Name);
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