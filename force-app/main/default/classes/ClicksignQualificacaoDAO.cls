public with sharing class ClicksignQualificacaoDAO {

    private static ClicksignQualificacaoDAO instance = new ClicksignQualificacaoDAO();
    public static ClicksignQualificacaoDAO getInstance() {
        return instance;
    }

    public ClicksignQualificacao__c getById(Id ClicksignQualificacaoId) {
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignDocumento__r.ClicksignIDExterno__c,
                    ClicksignSignatario__r.ClicksignIDExterno__c,
                    ClicksignRole__c
               FROM ClicksignQualificacao__c
               WHERE Id = :ClicksignQualificacaoId
        ];
    }

    public List<ClicksignQualificacao__c> getByIds(Set<Id> ClicksignQualificacaoIds){
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignDocumento__r.ClicksignIDExterno__c,
                    ClicksignSignatario__r.ClicksignIDExterno__c,
                    ClicksignRole__c
               FROM ClicksignQualificacao__c
               WHERE Id IN :ClicksignQualificacaoIds
        ];
    }

}