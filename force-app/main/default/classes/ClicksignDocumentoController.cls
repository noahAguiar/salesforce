public class ClicksignDocumentoController {
    public String signedUrl { get; set; }

    // metodo privado que vai retornar o metadata da clicksign para ser usado nos outros metodos
    private static DigitalSignature__mdt getClicksignSettings(){
        DigitalSignature__mdt clicksignSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, tokenAPI__c, webhook__c FROM DigitalSignature__mdt WHERE DeveloperName = 'Clicksign' LIMIT 1];
        return clicksignSettings;
    }

    public ClicksignDocumentoController() {
        String docId = ApexPages.currentPage().getParameters().get('docId');
        ClicksignDocumento__c doc = [SELECT Id, Envelope_ID__c, Document_Id__c FROM ClicksignDocumento__c WHERE Id = :docId LIMIT 1];

        DigitalSignature__mdt clicksignSettings = getClicksignSettings();

        Integer statusCode = 0;
        String response = '';

        String endpoint = clicksignSettings.host__c;
        String token = clicksignSettings.tokenAPI__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint + 'envelopes/' + doc.Envelope_ID__c + '/documents/' + doc.Document_Id__c);
        req.setMethod('GET');
        req.setHeader('Authorization', token);
        req.setHeader('Accept', 'application/vnd.api+json');
        req.setHeader('Content-Type', 'application/vnd.api+json');

        Http http = new Http();
        HttpResponse res = http.send(req);

        // Dados pro LOG
        response = res.getBody();
        statusCode = res.getStatusCode();

        if (res.getStatusCode() == 200) {
            System.debug('Statuscode: ' + statusCode + ' Response: ' + response  + ' Payload: ' + req);
            Map<String, Object> json = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            Map<String, Object> data = (Map<String, Object>) json.get('data');
            Map<String, Object> links = (Map<String, Object>) ((Map<String, Object>) data.get('links')).get('files');
            signedUrl = (String) links.get('signed');
        } else {
            System.debug('Statuscode: ' + statusCode + ' Response: ' + response + ' Payload: ' + req);
            signedUrl = null;
        }
    }
}