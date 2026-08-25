public with sharing class D4SignSignatarioDAO {
    private static D4SignSignatarioDAO instance = new D4SignSignatarioDAO();
    public static D4SignSignatarioDAO getInstance() {
        return instance;
    }

    public D4SignSignatario__c getById(Id D4SignSignatarioId) {
        return [SELECT Id,
                        Name,
                        D4signAssinatura_presencial__c,
                        D4SignAct__c,
                        D4SignSms_number__c,
                        D4SignCertificadoicpbr__c, 
                        D4SignEnvelope__c,
                        D4SignEnvelope__r.D4SignDocumento__r.D4SignUuid_document__c,
                        D4SignEmail__c,
                        D4SignEmailBefore__c,
                        D4SignEnvio__c,
                        D4SignForeign__c,
                        D4SignKey_signer__c,
                        D4SignForeign_lang__c,
                        D4SignIntegrar__c
                FROM D4SignSignatario__c
                WHERE Id = :D4SignSignatarioId
        ];
    }

    public List<D4SignSignatario__c> getByIds(Set<Id> D4SignSignatarioIds) {
        return [SELECT Id,
                        Name,
                        D4signAssinatura_presencial__c,
                        D4SignAct__c,
                        D4SignSms_number__c,
                        D4SignCertificadoicpbr__c, 
                        D4SignEnvelope__c,
                        D4SignEnvelope__r.D4SignDocumento__r.D4SignUuid_document__c,
                        D4SignEmail__c,
                        D4SignEmailBefore__c,
                        D4SignEnvio__c,
                        D4SignForeign__c,
                        D4SignKey_signer__c,
                        D4SignForeign_lang__c,
                        D4SignIntegrar__c
                FROM D4SignSignatario__c
                WHERE Id IN :D4SignSignatarioIds
        ];
    }
}