public with sharing class D4signBinaryFileDAO {
    private static D4signBinaryFileDAO instance = new D4signBinaryFileDAO();

    public static D4signBinaryFileDAO getInstance() {
        return instance;
    }

    public D4signBinaryFile__c getById(Id d4signBinaryFileId) {
        return [SELECT Id,
                        Name,
                        ContentDocumentId__c,
                        D4signFolder__c,
                        documentId__c,
                        mimeType__c,
                        D4sign_uuid_folder__c,
                        AdicionarAnexo__c,
                        AdicionarAnexoFilho__c
                FROM D4signBinaryFile__c
                WHERE Id = :d4signBinaryFileId
        ];
    }

    public List<D4signBinaryFile__c> getByIds(Set<Id> d4signBinaryFileIds) {
        return [SELECT Id,
                        Name,
                        ContentDocumentId__c,
                        D4signFolder__c,
                        documentId__c,
                        mimeType__c,
                        D4sign_uuid_folder__c,
                        AdicionarAnexo__c,
                        AdicionarAnexoFilho__c
                FROM D4signBinaryFile__c
                WHERE Id IN :d4signBinaryFileIds
        ];
    }
}