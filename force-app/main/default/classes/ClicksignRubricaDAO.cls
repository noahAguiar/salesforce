public with sharing class ClicksignRubricaDAO {

    private static ClicksignRubricaDAO instance = new ClicksignRubricaDAO();
    public static ClicksignRubricaDAO getInstance() {
        return instance;
    }

    public ClicksignRubrica__c getById(Id ClicksignRubricaId) {
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignDocumento__r.ClicksignIDExterno__c,
                    ClicksignSignatario__r.ClicksignIDExterno__c,
                    ClicksignKind__c,
                    ClicksignPages__c
               FROM ClicksignRubrica__c
               WHERE Id = :ClicksignRubricaId
        ];
    }

    public List<ClicksignRubrica__c> getByIds(Set<Id> ClicksignRubricaIds){
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignDocumento__r.ClicksignIDExterno__c,
                    ClicksignSignatario__r.ClicksignIDExterno__c,
                    ClicksignKind__c,
                    ClicksignPages__c
               FROM ClicksignRubrica__c
               WHERE Id IN :ClicksignRubricaIds
        ];
    }

}