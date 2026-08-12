public without sharing class ContentDocumentLinkTriggerHandler extends TriggerHandler{

    public override void beforeInsert() {
        criarVinculo(Trigger.new);
    }

    private static void criarVinculo(List<ContentDocumentLink> newRecords) {
        Set<Id> contentDocumentIds = new Set<Id>();
        Set<Id> clicksignDocumento = new Set<Id>();

        for (ContentDocumentLink cdl : newRecords) {
            String APINameDoObjetoDaEntidadeVinculada = cdl.LinkedEntityId.getSObjectType().getDescribe().getName();

            if(APINameDoObjetoDaEntidadeVinculada == 'ClicksignDocumento__c') {
                clicksignDocumento.add(cdl.LinkedEntityId);
                contentDocumentIds.add(cdl.ContentDocumentId);
            }
        }

        if (!contentDocumentIds.isEmpty()) {
            // no objeto ClicksignDocumento__c vamos atualizar o registro com o campo ClicksignContent_base64__c = item atual do ContentDocumentLink.ContentDocumentId
            List<ClicksignDocumento__c> documentos = [
                SELECT Id, ClicksignContent_base64__c
                FROM ClicksignDocumento__c
                WHERE Id IN :clicksignDocumento
            ];

            for (ClicksignDocumento__c doc : documentos) {
                for (ContentDocumentLink cdl : newRecords) {
                    if (cdl.LinkedEntityId == doc.Id) {
                        doc.ClicksignContent_base64__c = cdl.ContentDocumentId;
                    }
                }
            }

            if (!documentos.isEmpty()) {
                update documentos;
            }
            
        }
    }

} 