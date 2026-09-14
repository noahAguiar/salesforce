public with sharing class ClicksignSignatarioDAO {

    private static ClicksignSignatarioDAO instance = new ClicksignSignatarioDAO();
    public static ClicksignSignatarioDAO getInstance() {
        return instance;
    }

    public ClicksignSignatario__c getById(Id ClicksignSignatarioId) {
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignEmail__c,
                    ClicksignPhone_number__c,
                    ClicksignBirthday__c,
                    ClicksignDocumentation__c,
                    ClicksignHas_documentation__c,
                    ClicksignLocation_required_enabled__c,
                    ClicksignRefusable__c,
                    ClicksignGroup__c,
                    ClicksignInsercaoLote__c,
                    ClicksignRubrica__c
               FROM ClicksignSignatario__c
               WHERE Id = :ClicksignSignatarioId
        ];
    }

    public List<ClicksignSignatario__c> getByIds(Set<Id> ClicksignSignatarioIds){
        return[SELECT Id,
                    Name,
                    ClicksignIDExterno__c,
                    ClicksignIntegrar__c,
                    ClicksignEnvelope__r.ClicksignIDExterno__c,
                    ClicksignEmail__c,
                    ClicksignPhone_number__c,
                    ClicksignBirthday__c,
                    ClicksignDocumentation__c,
                    ClicksignHas_documentation__c,
                    ClicksignLocation_required_enabled__c,
                    ClicksignRefusable__c,
                    ClicksignGroup__c,
                    ClicksignInsercaoLote__c,
                    ClicksignRubrica__c
               FROM ClicksignSignatario__c
               WHERE Id IN :ClicksignSignatarioIds
        ];
    }

}