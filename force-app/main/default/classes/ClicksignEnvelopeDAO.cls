public with sharing class ClicksignEnvelopeDAO {

    private static ClicksignEnvelopeDAO instance = new ClicksignEnvelopeDAO();
    public static ClicksignEnvelopeDAO getInstance() {
        return instance;
    }

    public ClicksignEnvelope__c getById(Id ClicksignEnvelopeId) {
        return[SELECT Id,
                    Name,
                    Default_subject__c,
                    AtivarEnvelope__c,
                    Created__c,
                    Deadline_at__c,
                    Download__c,
                    Fase__c, 
                    Auto_close__c,
                    Envelope_id__c,
                    Locale__c,
                    Remind_interval__c,
                    Default_message__c,
                    Modified__c,
                    Pasta__r.Folder_Id__c,
                    Block_after_refusal__c,
                    PDF__c,
                    Rubric_enabled__c,
                    Status__c,
                    Visualizado__c,
                    ContentDocumentId__c,
                    Integrar__c
               FROM ClicksignEnvelope__c
               WHERE Id = :ClicksignEnvelopeId
        ];
    }


    public List<ClicksignEnvelope__c> getByIds(Set<Id> ClicksignEnvelopeIds) {
        return [SELECT Id,
                    Name,
                    Default_subject__c,
                    AtivarEnvelope__c,
                    Created__c,
                    Deadline_at__c,
                    Download__c,
                    Fase__c, 
                    Auto_close__c,
                    Envelope_id__c,
                    Locale__c,
                    Remind_interval__c,
                    Default_message__c,
                    Modified__c,
                    Pasta__r.Folder_Id__c,
                    Block_after_refusal__c,
                    PDF__c,
                    Rubric_enabled__c,
                    Status__c,
                    Visualizado__c,
                    ContentDocumentId__c,
                    Integrar__c
               FROM ClicksignEnvelope__c
               WHERE Id IN :ClicksignEnvelopeIds
        ];
    }


    public List<ClicksignSignatario__c> getSignersByEnvelope(Id ClicksignEnvelopeId){
        return [SELECT Id,
                    Signer_id__c,
                    Envelope__c,
                    Group__c
                FROM ClicksignSignatario__c
                WHERE Signer_id__c != null AND Envelope__c = :ClicksignEnvelopeId
                ORDER BY createddate
        ];
    }
}