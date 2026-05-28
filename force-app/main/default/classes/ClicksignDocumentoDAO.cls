public with sharing class ClicksignDocumentoDAO {
    private static ClicksignDocumentoDAO instance = new ClicksignDocumentoDAO();
    public static ClicksignDocumentoDAO getInstance() {
        return instance;
    }
    
    public ClicksignDocumento__c getById(Id ClicksignDocumentoId){
        return[ SELECT Id,
                        Name,
                        ContentDocumentId__c,
                        Integrar__c,
                        Document_id__c,
                        Envelope__r.Envelope_id__c,
                        Envelope__c,
                        Metadata__c,
                        Status__c,
                        CancelarDocumento__c
                FROM ClicksignDocumento__c
                WHERE Id = :ClicksignDocumentoId
        ];
    }

    public List<ClicksignDocumento__c> getByIds(Set<Id> ClicksignDocumentoIds){
        return[ SELECT Id,
                        Name,
                        ContentDocumentId__c,
                        Integrar__c,
                        Document_id__c,
                        Envelope__r.Envelope_id__c,
                        Envelope__c,
                        Metadata__c,
                        Status__c,
                        CancelarDocumento__c
                FROM ClicksignDocumento__c
                WHERE Id IN :ClicksignDocumentoIds
        ];
    }
}