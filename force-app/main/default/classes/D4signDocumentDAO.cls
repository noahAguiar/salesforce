public with sharing class D4signDocumentDAO {

    private  static D4signDocumentDAO instance = new D4signDocumentDAO();
    public static D4signDocumentDAO getInstance() {
        return instance;
    }


    //D4signDocument__c (nosso objeto auxiliar)
    
    public D4signDocument__c getById(Id D4signDocumentId) {
        return [SELECT  Id,
                        D4sign_BinaryFile__c,
                        Name,
                        D4sign_Signer__c,
                        D4sign_signer__r.D4sign_key_signer__c,
                        D4sign_document_n__c,
                        email__c,
                        encoding__c,
                        D4signFile__c,
                        D4signFolder__c,
                        fase__c,
                        key_signer__c,
                        language__c,
                        D4sign_message__c,
                        D4sign_skip_email__c,
                        D4sign_type__c,
                        D4sign_Uuid_folder__c,
                        whatsapp__c,
                        D4signWorkFlow__c,
                        D4sign_BinaryFile__r.documentId__c,
                        D4sign_BinaryFile__r.mimeType__c,
                        D4sign_BinaryFile__r.ContentDocumentId__c,
                        EnviarPara__c,
                        sign_limit_date__c,
                        motivo_cancelamento__c,
                        enviarparaassinatura__c,
                        enviadoAssinatura__c,
                        cancelarDocumento__c,
                        AdicionarAnexo__c,
                        AdicionarAnexoFilho__c
                FROM D4signDocument__c 
                WHERE Id = :D4signDocumentId
        ];
    }

    
    public List<D4signDocument__c> getByIds(Set<Id> D4signDocumentIds) {
        return [SELECT  Id,
                        D4sign_BinaryFile__c,
                        Name,
                        D4sign_Signer__c,
                        D4sign_signer__r.D4sign_key_signer__c,
                        D4sign_document_n__c,
                        email__c,
                        encoding__c,
                        D4signFile__c,
                        D4signFolder__c,
                        fase__c,
                        key_signer__c,
                        language__c,
                        D4sign_message__c,
                        D4sign_skip_email__c,
                        D4sign_type__c,
                        D4sign_Uuid_folder__c,
                        whatsapp__c,
                        D4signWorkFlow__c,
                        D4sign_BinaryFile__r.documentId__c,
                        D4sign_BinaryFile__r.mimeType__c,
                        D4sign_BinaryFile__r.ContentDocumentId__c,
                        EnviarPara__c,
                        sign_limit_date__c,
                        motivo_cancelamento__c,
                        enviarparaassinatura__c,
                        enviadoAssinatura__c,
                        cancelarDocumento__c,
                        AdicionarAnexo__c,
                        AdicionarAnexoFilho__c
                FROM D4signDocument__c 
                WHERE Id IN :D4signDocumentIds
        ];
    }

}