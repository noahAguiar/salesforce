public with sharing class ClicksignRequest {
    

    // metodo privado que vai retornar o metadata da clicksign para ser usado nos outros metodos
    private static DigitalSignature__mdt clicksignSettings(){
        DigitalSignature__mdt clicksignSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, tokenAPI__c, webhook__c FROM DigitalSignature__mdt WHERE DeveloperName = 'Clicksign' LIMIT 1];
        return clicksignSettings;
    }

    
}