public with sharing class D4signSignerDAO {
    private static D4signSignerDAO instance = new D4signSignerDAO();
    public static D4signSignerDAO getInstance() {
        return instance;
    }

    public D4signSigner__c getById(Id D4signSignerId) {
        return [SELECT Id,
                        Name,
                        D4signEmail__c,
                        D4signAct__c,
                        Foreign__c,
                        D4sign_certificadoicpbr__c,
                        D4sign_assinatura_presencial__c,
                        D4sign_docauth__c,
                        DocAuthAndSelfie__c,
                        D4sign_embed_methodauth__c,
                        D4sign_embed_smsnumber__c,
                        D4sign_upload_allow__c,
                        D4sign_upload_obs__c,
                        D4sign_whatsapp_number__c,
                        D4sign_key_signer__c,
                        documentId__c,
                        ClicksignIntegrar__c,
                        D4signEmailBefore__c,
                        DeletarSignatario__c
                FROM D4signSigner__c
                WHERE Id = :D4signSignerId
        ];
    }

    public List<D4signSigner__c> getByIds(Set<Id> D4signSignerIds) {
        return [SELECT Id,
                        Name,
                        D4signEmail__c,
                        D4signAct__c,
                        Foreign__c,
                        D4sign_certificadoicpbr__c,
                        D4sign_assinatura_presencial__c,
                        D4sign_docauth__c,
                        DocAuthAndSelfie__c,
                        D4sign_embed_methodauth__c,
                        D4sign_embed_smsnumber__c,
                        D4sign_upload_allow__c,
                        D4sign_upload_obs__c,
                        D4sign_whatsapp_number__c,
                        D4sign_key_signer__c,
                        documentId__c,
                        ClicksignIntegrar__c,
                        D4signEmailBefore__c,
                        DeletarSignatario__c
                FROM D4signSigner__c
                WHERE Id IN :D4signSignerIds
        ];
    }
}