public with sharing class D4SignDocumentoDAO {
    private static D4SignDocumentoDAO instance = new D4SignDocumentoDAO();

    public static D4SignDocumentoDAO getInstance() {
        return instance;
    }

    public D4signDocumento__c getById(Id d4signDocumentoId) {
        return [SELECT Id,
                        Name,
                        D4SignBase64_binary_file__c,
                        D4SignEnvelope__c,
                        D4SignMime_type__c,
                        D4SignUuid_document__c,
                        D4SignIntegrar__c,
                        D4SignTipoAnexo__c
                FROM D4signDocumento__c
                WHERE Id = :d4signDocumentoId
        ];
    }

    public List<D4signDocumento__c> getByIds(Set<Id> d4signDocumentoIds) {
        return [SELECT Id,
                        Name,
                        D4SignBase64_binary_file__c,
                        D4SignEnvelope__c,
                        D4SignMime_type__c,
                        D4SignUuid_document__c,
                        D4SignIntegrar__c,
                        D4SignTipoAnexo__c
                FROM D4signDocumento__c
                WHERE Id IN :d4signDocumentoIds
        ];
    }
}