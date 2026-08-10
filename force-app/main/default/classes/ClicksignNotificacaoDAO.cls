public with sharing class ClicksignNotificacaoDAO {

    private static ClicksignNotificacaoDAO instance = new ClicksignNotificacaoDAO();
    public static ClicksignNotificacaoDAO getInstance() {
        return instance;
    }

    public ClicksignNotificacao__c getById(Id ClicksignNotificacaoId) {
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignSignatario__r.ClicksignIDExterno__c,
                    ClicksignMessage__c
               FROM ClicksignNotificacao__c
               WHERE Id = :ClicksignNotificacaoId
        ];
    }

    public List<ClicksignNotificacao__c> getByIds(Set<Id> ClicksignNotificacaoIds){
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignSignatario__r.ClicksignIDExterno__c,
                    ClicksignMessage__c
               FROM ClicksignNotificacao__c
               WHERE Id IN :ClicksignNotificacaoIds
        ];
    }

}