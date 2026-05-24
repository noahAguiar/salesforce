public with sharing class ClicksignSignatarioDAO {

    private static ClicksignSignatarioDAO instance = new ClicksignSignatarioDAO();
    public static ClicksignSignatarioDAO getInstance() {
        return instance;
    }

    public ClicksignSignatario__c getById(Id ClicksignSignatarioId) {
        return[SELECT Id,
                    Name,
                    Signer_id__c,
                    integrar__c,
                    communicateEvents__c,
                    envelope__r.envelope_id__c,
                    email__c,
                    Phone_number__c,
                    birthday__c,
                    documentation__c,
                    Has_documentation__c,
                    Location_required_enabled__c,
                    refusable__c,
                    Group__c,
                    DeletarSignatario__c,
                    Auth__c,
                    Role__c
               FROM ClicksignSignatario__c
               WHERE Id = :ClicksignSignatarioId
        ];
    }

    public List<ClicksignSignatario__c> getByIds(Set<Id> ClicksignSignatarioIds){
        return[SELECT Id,
                    Name,
                    Signer_id__c,
                    integrar__c,
                    communicateEvents__c,
                    envelope__r.envelope_id__c,
                    email__c,
                    Phone_number__c,
                    birthday__c,
                    documentation__c,
                    Has_documentation__c,
                    Location_required_enabled__c,
                    refusable__c,
                    Group__c,
                    DeletarSignatario__c,
                    Auth__c,
                    Role__c
               FROM ClicksignSignatario__c
               WHERE Id IN :ClicksignSignatarioIds
        ];
    }

}