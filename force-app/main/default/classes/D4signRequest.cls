public with sharing class D4signRequest {
    
    // metodo privado que vai retornar o metadata do D4sign para ser usado nos outros metodos
    private static DigitalSignature__mdt getD4signSettings() {
        DigitalSignature__mdt d4signSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, tokenAPI__c FROM DigitalSignature__mdt WHERE DeveloperName = 'D4sign' LIMIT 1];
        return d4signSettings;
    }
    
    
    public static void getAllSafes() {
        DigitalSignature__mdt d4signSettings = getD4signSettings();
       
        String url = d4signSettings.host__c + 'safes?tokenAPI=' + d4signSettings.tokenAPI__c + '&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/json');

        Http http = new Http();
        HTTPResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
            
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
            
        }
    }

    public static void getAllDocumentsFromSafe(){
        DigitalSignature__mdt d4signSettings = getD4signSettings();
        // GET /documents/{UUID-SAFE}/safe
        String url = d4signSettings.host__c + 'documents/' + d4signSettings.uuid_safe__c + '/safe?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/json');

        Http http = new Http();
        HTTPResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
            
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
            
        }
    }
}