public class ClicksignDocumentoController {
    public String signedUrl { get; set; }

    // metodo privado que vai retornar o metadata da clicksign para ser usado nos outros metodos
    private static AssinaturaDigital__mdt getClicksignSettings(){
        AssinaturaDigital__mdt clicksignSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, token__c, secret__c FROM AssinaturaDigital__mdt WHERE DeveloperName = 'Clicksign' LIMIT 1];
        return clicksignSettings;
    }

    public ClicksignDocumentoController() {
        String envId = ApexPages.currentPage().getParameters().get('envId');
        ClicksignEnvelope__c env = [SELECT Id, ClickSignIDExterno__c, ClicksignDocumentKey__c FROM ClicksignEnvelope__c WHERE Id = :envId LIMIT 1];

        AssinaturaDigital__mdt clicksignSettings = getClicksignSettings();

        Integer statusCode = 0;
        String response = '';

        String endpoint = clicksignSettings.host__c;
        String token = clicksignSettings.token__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint + 'envelopes/' + env.ClicksignIDExterno__c + '/documents/' + env.ClicksignDocumentKey__c);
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