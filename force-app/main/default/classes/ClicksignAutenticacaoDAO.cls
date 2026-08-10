public with sharing class ClicksignAutenticacaoDAO {

    private static ClicksignAutenticacaoDAO instance = new ClicksignAutenticacaoDAO();
    public static ClicksignAutenticacaoDAO getInstance() {
        return instance;
    }

    public ClicksignAutenticacao__c getById(Id ClicksignAutenticacaoId) {
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignDocumento__r.ClicksignIDExterno__c,
                    ClicksignSignatario__r.ClicksignIDExterno__c,
                    ClicksignAuth__c
               FROM ClicksignAutenticacao__c
               WHERE Id = :ClicksignAutenticacaoId
        ];
    }

    public List<ClicksignAutenticacao__c> getByIds(Set<Id> ClicksignAutenticacaoIds){
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignDocumento__r.ClicksignIDExterno__c,
                    ClicksignSignatario__r.ClicksignIDExterno__c,
                    ClicksignAuth__c
               FROM ClicksignAutenticacao__c
               WHERE Id IN :ClicksignAutenticacaoIds
        ];
    }

}