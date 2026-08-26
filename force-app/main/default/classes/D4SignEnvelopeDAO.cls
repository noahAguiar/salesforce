public with sharing class D4SignEnvelopeDAO {

    private  static D4SignEnvelopeDAO instance = new D4SignEnvelopeDAO();
    public static D4SignEnvelopeDAO getInstance() {
        return instance;
    }


    //D4SignEnvelope__c (nosso objeto auxiliar)
    
    public D4SignEnvelope__c getById(Id D4SignEnvelopeId) {
        return [SELECT  Id,
                        Name,
                        D4SignSkip_email__c,
                        D4SignIntegrar__c,
                        D4SignMessage__c,
                        D4SignWorkflow__c,
                        D4SignMotivoCancelamento__c,
                        D4SignComandos__c,
                        D4SignStatus__c,
                        D4SignSign_limit_date__c,
                        D4SignDocumento__r.D4SignUuid_document__c,
                        D4SignSignatario__r.D4SignEmail__c,
                        D4SignSignatario__r.D4SignSms_number__c,
                        D4SignSignatario__r.D4SignEnvio__c,
                        D4SignSignatario__r.D4SignKey_signer__c
                FROM D4SignEnvelope__c 
                WHERE Id = :D4SignEnvelopeId
        ];
    }

    
    public List<D4SignEnvelope__c> getByIds(Set<Id> D4SignEnvelopeIds) {
        return [SELECT  Id,
                        Name,
                        D4SignSkip_email__c,
                        D4SignIntegrar__c,
                        D4SignMessage__c,
                        D4SignWorkflow__c,
                        D4SignMotivoCancelamento__c,
                        D4SignComandos__c,
                        D4SignStatus__c,
                        D4SignSign_limit_date__c,
                        D4SignDocumento__r.D4SignUuid_document__c,
                        D4SignSignatario__r.D4SignEmail__c,
                        D4SignSignatario__r.D4SignSms_number__c,
                        D4SignSignatario__r.D4SignEnvio__c,
                        D4SignSignatario__r.D4SignKey_signer__c
                FROM D4SignEnvelope__c 
                WHERE Id IN :D4SignEnvelopeIds
        ];
    }

}