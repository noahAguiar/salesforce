public with sharing class ClicksignEnvelopeDAO {

    private static ClicksignEnvelopeDAO instance = new ClicksignEnvelopeDAO();
    public static ClicksignEnvelopeDAO getInstance() {
        return instance;
    }

    public ClicksignEnvelope__c getById(Id ClicksignEnvelopeId) {
        return[SELECT Id,
                    Name,
                    ClicksignDefault_subject__c,
                    ClicksignDeadline_at__c,
                    ClicksignDisponivelDownload__c,
                    ClicksignAuto_close__c,
                    ClicksignIDExterno__c,
                    ClicksignLocale__c,
                    ClicksignRemind_Interval__c,
                    ClicksignDefault_message__c,
                    ClicksignBlock_after_refusal__c,
                    ClicksignPDF__c,
                    ClicksignRubric_enabled__c,
                    ClicksignStatus__c,
                    ClicksignVisualizado__c,
                    ClicksignContentDocumentId__c,
                    ClicksignClicksignIntegrar__c
               FROM ClicksignEnvelope__c
               WHERE Id = :ClicksignEnvelopeId
        ];
    }


    public List<ClicksignEnvelope__c> getByIds(Set<Id> ClicksignEnvelopeIds) {
        return [SELECT Id,
                    Name,
                    ClicksignDefault_subject__c,
                    ClicksignDeadline_at__c,
                    ClicksignDisponivelDownload__c,
                    ClicksignAuto_close__c,
                    ClicksignIDExterno__c,
                    ClicksignLocale__c,
                    ClicksignRemind_Interval__c,
                    ClicksignDefault_message__c,
                    ClicksignBlock_after_refusal__c,
                    ClicksignPDF__c,
                    ClicksignRubric_enabled__c,
                    ClicksignStatus__c,
                    ClicksignVisualizado__c,
                    ClicksignContentDocumentId__c,
                    ClicksignClicksignIntegrar__c
               FROM ClicksignEnvelope__c
               WHERE Id IN :ClicksignEnvelopeIds
        ];
    }


    public List<ClicksignSignatario__c> getSignersByEnvelope(Id ClicksignEnvelopeId){
        return [SELECT Id,
                    ClicksignIDExterno__c,
                    ClicksignEnvelope__c,
                    ClicksignGroup__c
                FROM ClicksignSignatario__c
                WHERE ClicksignIDExterno__c != null AND ClicksignEnvelope__c = :ClicksignEnvelopeId
                ORDER BY createddate
        ];
    }
}