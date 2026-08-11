public with sharing class ClicksignDocumentoDAO {
    private static ClicksignDocumentoDAO instance = new ClicksignDocumentoDAO();
    public static ClicksignDocumentoDAO getInstance() {
        return instance;
    }
    
    public ClicksignDocumento__c getById(Id ClicksignDocumentoId){
        return[ SELECT Id,
                        Name,
                        ClicksignContent_base64__c,
                        ClicksignIntegrar__c,
                        ClicksignIDExterno__c,
                        ClicksignEnvelope__r.ClicksignIDExterno__c,
                        ClicksignEnvelope__c,
                        ClicksignStatus__c,
                        ClicksignExtensao__c,
                        ClicksignFilename__c
                FROM ClicksignDocumento__c
                WHERE Id = :ClicksignDocumentoId
        ];
    }

    public List<ClicksignDocumento__c> getByIds(Set<Id> ClicksignDocumentoIds){
        return[ SELECT Id,
                        Name,
                        ClicksignContent_base64__c,
                        ClicksignIntegrar__c,
                        ClicksignIDExterno__c,
                        ClicksignEnvelope__r.ClicksignIDExterno__c,
                        ClicksignEnvelope__c,
                        ClicksignStatus__c,
                        ClicksignExtensao__c,
                        ClicksignFilename__c
                FROM ClicksignDocumento__c
                WHERE Id IN :ClicksignDocumentoIds
        ];
    }
}