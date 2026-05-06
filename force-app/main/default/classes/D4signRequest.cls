public with sharing class D4signRequest {

    // PASSO A PASSO:
        // Realizar o upload do documento
        // Cadastrar o webhook(POSTBack) //OPCIONAL
        // Cadastrar os signatários
        // Enviar o documento para assinatura


    
    // metodo privado que vai retornar o metadata do D4sign para ser usado nos outros metodos
    private static DigitalSignature__mdt getD4signSettings() {
        DigitalSignature__mdt d4signSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, tokenAPI__c, webhook__c FROM DigitalSignature__mdt WHERE DeveloperName = 'D4sign' LIMIT 1];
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

    public static void patchFolderToSafe(String folderId, String newFolderName){
        DigitalSignature__mdt d4signSettings = getD4signSettings();
        // PATCH https://sandbox.d4sign.com.br/api/v1/folders/{uuid-safe}/rename

        // EXEMPLO:
        // curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/folders/uuid_safe__c/rename?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "folder_name": "newFolderName",
        // "uuid_folder": "folderId"
        // }
        // '

        String url = d4signSettings.host__c + 'folders/' + d4signSettings.uuid_safe__c + '/rename?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"folder_name": "' + newFolderName + '", "uuid_folder": "' + folderId + '"}';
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

    public static void postDocument(String file, String folderId){
        // EXEMPLO:
        //       curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/uuid_safe/upload?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "file": "data:application/pdf;name=CONTRATO%20-%20MURILLO%20SARDINHA%20911%20GTS.pdf;base64,JVBERi0xLjcKJafj8fEKMiAwIG9iago8PAovVHlwZSAvQ2F0YWxvZwovUGFnZXMgNCAwIFIKL0FjTJvZ+Mds+mhmZ8zmLlwyW577zRtxk0rrkJfNuEWlb9HLVtyG21Umqr3vwJ0q0y+9pLFc5eYLLxmsULlz10slVqnMPvVSjbtU7pd4qcHduAdrsQ73Yj3uwwbcjwewEZswi83Ygq3YhgfxELZjBx5WefDTDg+T/lZH8Ch2YhceU3lU45tuPK5atRwOiYrwnbWgIT+Y/P0uWPjlb7B4YMX3J7AHe7EP+zUa/L85iQM4qNGbOu+ncEijt6teTuMZjd5/83IWh3EEz+GoRgv1vhnDcTyPFzT6YP+C6HsmGCdmfDmBFzWOP1lPtZvZlNmTM2/M+vISXsYrOIlTGt8bseVcmS+n8Spew+saz3+2zfwr8/Uwy2ecv2L4Xf4BSfBJIw0KZW5kc3RyZWFtCmVuZG9iagpzdGFydHhyZWYKMTIyNDY3NgolJUVPRgo=",
        // "uuid_folder": "folderId"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + d4signSettings.uuid_safe__c + '/upload?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"file": "' + file + '", "uuid_folder": "' + folderId + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void postChildDocument(String documentId, String file){
        //EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/uploadslave?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "file": "data:application/pdf;name=CONTRATO%20-%20MURILLO%20SARDINHA%20911%20GTS.pdf;base64,JVBERi0xLjcKJafj8fEKMiAwIG9iago8PAovVHlwZSAvQ2F0YWxvZwopzdGFydHhyZWYKMTIyNDY3NgolJUVPRgo="
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/uploadslave?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"file": "' + file + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void viewDocument(String documentId){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documentId/generate-document-view?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "with_attachments": true
        // }
        // '


        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + documentId + '/generate-document-view?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"with_attachments": true}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void sendDocumentForSignature(String documentId, String message, String sign_limit_date){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/sendtosigner?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "skip_email": "0",
        // "workflow": "1",
        // "message": "message",
        // "sign_limit_date": "sign_limit_date"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/sendtosigner?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"skip_email": "0", "workflow": "1", "message": "' + message + '", "sign_limit_date": "' + sign_limit_date + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void cancelDocument(String documentId, String motivoCancelamento){
        //EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/cancel?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "comment": "motivoCancelamento"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/cancel?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"comment": "' + motivoCancelamento + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void resendLinkDocument(String documentId, String email_whatsapp, String signerId){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/resend?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "email": "email_whatsapp",
        // "key_signer": "signerId"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/resend?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"email": "' + email_whatsapp + '", "key_signer": "' + signerId + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }




    // ENDPOINTS SIGNATÁRIOS:
    public static void listSigners(String documentId){
        //EXEMPLO:
            // curl --request GET \
            // --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/list?tokenAPI=tokenAPI&cryptKey=cryptKey' \
            // --header 'accept: application/json'

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/list?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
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

    public static void listGroupsFromSafe(){
        // EXEMPLO:
        // curl --request GET \
        // --url 'https://sandbox.d4sign.com.br/api/v1/groups/uuid_safe__c?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json'


        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'groups/' + d4signSettings.uuid_safe__c + '?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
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

    public static void detailGroup(String groupId){
        // EXEMPLO:
        // curl --request GET \
        // --url 'https://sandbox.d4sign.com.br/api/v1/groups/uuid_safe__c/groupdetails/groupId?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json'

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'groups/' + d4signSettings.uuid_safe__c + '/groupdetails/' + groupId + '?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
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

    public static void postSigners(String documentId, String groupId, List<Map<String, String>> signers) {

        DigitalSignature__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c
            + 'documents/' + documentId
            + '/createlist?tokenAPI=' + d4signSettings.tokenAPI__c
            + '&cryptKey=' + d4signSettings.cryptKey__c;

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');

        // Lista final de signers no formato da API
        List<Map<String, Object>> signersBody = new List<Map<String, Object>>();

        for (Map<String, String> signer : signers) {
            Map<String, Object> signerJson = new Map<String, Object>();

            signerJson.put('email', signer.get('email'));
            signerJson.put('act', signer.get('act'));
            signerJson.put('foreign', signer.get('foreign'));
            signerJson.put('certificadoicpbr', signer.get('certificadoicpbr'));
            signerJson.put('assinatura_presencial', signer.get('assinatura_presencial'));
            signerJson.put('docauth', signer.get('docauth'));
            signerJson.put('docauthandselfie', signer.get('docauthandselfie'));
            signerJson.put('embed_methodauth', signer.get('embed_methodauth'));
            signerJson.put('embed_smsnumber', signer.get('embed_smsnumber'));
            signerJson.put('upload_allow', signer.get('upload_allow'));
            signerJson.put('upload_obs', signer.get('upload_obs'));
            signerJson.put('whatsapp_number', signer.get('whatsapp_number'));
            signerJson.put('uuid_grupo', groupId);
            signerJson.put('certificadoicpbr_tipo', signer.get('certificadoicpbr_tipo'));
            signerJson.put('certificadoicpbr_cpf', signer.get('certificadoicpbr_cpf'));
            signerJson.put('certificadoicpbr_cnpj', signer.get('certificadoicpbr_cnpj'));
            signerJson.put('password_code', signer.get('password_code'));
            signerJson.put('auth_pix', signer.get('auth_pix'));
            signerJson.put('auth_pix_nome', signer.get('auth_pix_nome'));
            signerJson.put('auth_pix_cpf', signer.get('auth_pix_cpf'));
            signerJson.put('videoselfie', signer.get('videoselfie'));
            signerJson.put('d4sign_score', signer.get('d4sign_score'));
            signerJson.put('d4sign_score_nome', signer.get('d4sign_score_nome'));
            signerJson.put('d4sign_score_cpf', signer.get('d4sign_score_cpf'));
            signerJson.put('d4sign_score_similarity', signer.get('d4sign_score_similarity'));
            signerJson.put('foreign_lang', signer.get('foreign_lang'));

            signersBody.add(signerJson);
        }

        Map<String, Object> bodyWrapper = new Map<String, Object>{
            'signers' => signersBody
        };

        String body = JSON.serialize(bodyWrapper);
        req.setBody(body);

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void editSigner(String documentId, String signerId, String emailBefore, String emailAfter){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/changeemail?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "email-before": "emailBefore",
        // "email-after": "emailAfter",
        // "key-signer": "signerId"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/changeemail?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"email-before": "' + emailBefore + '", "email-after": "' + emailAfter + '", "key-signer": "' + signerId + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void editSMSNumber(String documentId, String signerId, String email, String sms_number){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/changesmsnumber?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "email": "email",
        // "sms-number": "sms_number",
        // "key-signer": "signerId"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/changesmsnumber?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"email": "' + email + '", "sms-number": "' + sms_number + '", "key-signer": "' + signerId + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void changePasswordSigner( String documentId, String email, String password, String signerId){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/changepasswordcode?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "email": "email",
        // "password-code": "password",
        // "key-signer": "signerId"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/changepasswordcode?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"email": "' + email + '", "password-code": "' + password + '", "key-signer": "' + signerId + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void deleteSigner(String documentId, String email, String signerId){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/removeemaillist?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "email-signer": "email",
        // "key-signer": "signerId"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/removeemaillist?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"email-signer": "' + email + '", "key-signer": "' + signerId + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void signerInformation(String documentId, String signerId, String email, String name, String documentation, String birthday){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/addinfo?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "key_signer": "signerId",
        // "email": "email",
        // "display_name": "name",
        // "documentation": "documentation",
        // "birthday": "birthday"
        // }
        // '

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/addinfo?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"key_signer": "' + signerId + '", "email": "' + email + '", "display_name": "' + name + '", "documentation": "' + documentation + '", "birthday": "' + birthday + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void getSignatureLink(String documentId, String id_linkAssinatura){
        // EXEMPLO:
            // curl --request GET \
            // --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/signaturelink/id_linkAssinatura?tokenAPI=tokenAPI&cryptKey=cryptKey' \
            // --header 'accept: application/json'
        
        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/signaturelink/' + id_linkAssinatura + '?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('Accept', 'application/json');
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }


    
    
    
    // ENDPOINTS WEBHOOKS:
    public static void listWebhooks(String documentId){
        // EXEMPLO:
            // curl --request GET \
            // --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/webhooks?tokenAPI=tokenAPI&cryptKey=cryptKey' \
            // --header 'accept: application/json'

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/webhooks?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('Accept', 'application/json');
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }

    public static void createWebhook(String documentId){
        // EXEMPLO:
        // curl --request POST \
        // --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/webhooks?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json' \
        // --header 'content-type: application/json' \
        // --data '{"url":"webhook"}'

        DigitalSignature__mdt d4signSettings = getD4signSettings();
        String url = d4signSettings.host__c + 'documents/' + documentId + '/webhooks?tokenAPI=' + d4signSettings.tokenAPI__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        String body = '{"url": "' + d4signSettings.webhook__c + '"}';
        req.setBody(body);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            System.debug('Response: ' + res.getBody());
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
        }
    }



}


