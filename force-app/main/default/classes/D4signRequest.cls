public with sharing class D4signRequest {
    
    // metodo privado que vai retornar o metadata do D4sign para ser usado nos outros metodos
    private static DigitalSignature__mdt getD4signSettings() {
        DigitalSignature__mdt d4signSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, tokenAPI__c FROM DigitalSignature__mdt WHERE DeveloperName = 'D4sign' LIMIT 1];
        return d4signSettings;
    }
    
    

    // ENPOINTS COFRES:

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

    public static void getAllFoldersFromSafe(){
        DigitalSignature__mdt d4signSettings = getD4signSettings();
        // GET /folders/{UUID-SAFE}/find
        String url = d4signSettings.host__c + 'folders/' + d4signSettings.uuid_safe__c + '/find?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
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

    public static void postFolderToSafe(String folderName,  String folderRootId){
        DigitalSignature__mdt d4signSettings = getD4signSettings();
        // POST /folders/{UUID-SAFE}/create
        String url = d4signSettings.host__c + 'folders/' + d4signSettings.uuid_safe__c + '/create?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        
        String body = '';

        // Corpo da requisição
        if (folderRootId == null) {
            body = '{"folder_name": "' + folderName + '"}';
        } else {
            body = '{"folder_name": "' + folderName + '", "folder_root": "' + folderRootId + '"}';
        }
        req.setBody(body);

        Http http = new Http();
        HTTPResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
            
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
            
        }
    }

    public static void postBatches(List<String> documentIds) {

        // EXEMPLO:
            // curl --request POST \
            //     --url 'https://sandbox.d4sign.com.br/api/v1/batches?tokenAPI=tokenAPI&cryptKey=cryptKey' \
            //     --header 'accept: application/json' \
            //     --header 'content-type: application/json' \
            //     --data '
            // {
            // "keys": [
            //     "uuid_document.Id",
            //     "uuid_document2.Id",
            //     "uuid_document3.Id"
            // ]
            // }'
        DigitalSignature__mdt d4signSettings = getD4signSettings();
        // POST /batches/
        String url = d4signSettings.host__c + 'batches?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"keys": [';
        for (Integer i = 0; i < documentIds.size(); i++) {
            body += '"' + documentIds[i] + '"';
            if (i < documentIds.size() - 1) {
                body += ',';
            }
        }
        body += ']}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }


    public static void getAccountBalance() {
        DigitalSignature__mdt d4signSettings = getD4signSettings();
        // GET /account/balance
        // EXEMPLO:
        // curl --request GET \
        // --url 'https://sandbox.d4sign.com.br/api/v1/account/balance?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json'
        
        String url = d4signSettings.host__c + 'account/balance?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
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


    // ENDPOINTS DOCUMENTOS:
    public static void getAllDocuments(){
        // GET https://sandbox.d4sign.com.br/api/v1/documents
        //EXEMPLO:
        //     curl --request GET \
        //  --url 'https://sandbox.d4sign.com.br/api/v1/documents?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //  --header 'accept: application/json'

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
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

    public static void getDocument(){
        // GET https://sandbox.d4sign.com.br/api/v1/documents/{uuid-document}
        //EXEMPLO:
        // curl --request GET 
        // --url 'https://sandbox.d4sign.com.br/api/v1/documents/uuid_document?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json'

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + d4signSettings.uuid_safe__c + '?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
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

    public static void getAllDocumentsByStage(String id_fase) {
        // GET https://sandbox.d4sign.com.br/api/v1/documents/{id-fase}/status
        //EXEMPLO:
        //     curl --request GET \
        //  --url 'https://sandbox.d4sign.com.br/api/v1/documents/id_fase/status?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //  --header 'accept: application/json'

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + id_fase + '/status?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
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
