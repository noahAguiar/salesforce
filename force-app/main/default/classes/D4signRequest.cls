public with sharing class D4SignRequest {

    // PASSO A PASSO:
        // Realizar o upload do documento
        // Cadastrar o webhook(POSTBack) //OPCIONAL
        // Cadastrar os signatários
        // Enviar o documento para assinatura


    
    // metodo privado que vai retornar o metadata do D4sign para ser usado nos outros metodos
    private static AssinaturaDigital__mdt getD4signSettings() {
        AssinaturaDigital__mdt d4signSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, token__c, secret__c, webhook__c FROM AssinaturaDigital__mdt WHERE DeveloperName = 'D4sign' LIMIT 1];
        return d4signSettings;
    }
    
    

    // ENPOINTS COFRES:
    public static CalloutDTO getAllSafes() {

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
       
        String url = d4signSettings.host__c + 'safes?tokenAPI=' + d4signSettings.token__c + '&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // Response: [{"uuid_safe":"f8f48a97-f161-4188-b795-d2f082815218","name-safe":"Salesforce"}]
        return send(req, 'Buscando todos os cofres da D4sign');
    }

    public static CalloutDTO getAllDocumentsFromSafe(){
        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        // GET /documents/{UUID-SAFE}/safe
        String url = d4signSettings.host__c + 'documents/' + d4signSettings.uuid_safe__c + '/safe?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // [{"total_documents":0,"total_in_this_page":0,"current_page":1,"total_pages":0}]
        return send(req, 'Buscando todos os documentos do cofre da D4sign');
    }

    public static CalloutDTO getAllFoldersFromSafe(){
        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        // GET /folders/{UUID-SAFE}/find
        String url = d4signSettings.host__c + 'folders/' + d4signSettings.uuid_safe__c + '/find?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // [{"uuid_safe":"f8f48a97-f161-4188-b795-d2f082815218","uuid_folder":"b593b67f-1f4e-4e20-8f70-e48b83917500","name":"Teste","dt_cadastro":"2026-04-26 17:03:33"}]
        return send(req, 'Buscando todas as pastas do cofre da D4sign');
    }

    public static CalloutDTO postFolderToSafe(String folderName,  String folderRootId){
        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        // POST /folders/{UUID-SAFE}/create
        String url = d4signSettings.host__c + 'folders/' + d4signSettings.uuid_safe__c + '/create?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '';

        // Corpo da requisição
        if (folderRootId == null) {
            body = '{"folder_name": "' + folderName + '"}';
        } else {
            body = '{"folder_name": "' + folderName + '", "folder_root": "' + folderRootId + '"}';
        }

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setTimeout(120000);
        return send(req, 'Criando pasta no cofre da D4sign');
    }

    public static CalloutDTO patchFolderToSafe(String folderId, String newFolderName){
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

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'folders/' + d4signSettings.uuid_safe__c + '/rename?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"folder_name": "' + newFolderName + '", "uuid_folder": "' + folderId + '"}';
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // {"message":"Folder changed"}
        return send(req, 'Renomeando pasta no cofre da D4sign');
    }

    public static CalloutDTO postBatches(List<String> documentIds) {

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
        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        // POST /batches/
        String url = d4signSettings.host__c + 'batches?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"keys": [';
        for (Integer i = 0; i < documentIds.size(); i++) {
            body += '"' + documentIds[i] + '"';
            if (i < documentIds.size() - 1) {
                body += ',';
            }
        }
        body += ']}';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setTimeout(120000);
        return send(req, 'Criando lote de documentos na D4sign');
    }

    public static CalloutDTO getAccountBalance() {
        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        // GET /account/balance
        // EXEMPLO:
        // curl --request GET \
        // --url 'https://sandbox.d4sign.com.br/api/v1/account/balance?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json'
        
        String url = d4signSettings.host__c + 'account/balance?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // {"credit":"105","sent":0,"used_balance":"0\/105","sms":{"credit_sms":null,"sent_sms":null,"used_balance_sms":"\/"},"whatsapp":{"credit_whatsapp":null,"sent_whatsapp":null,"used_balance_whatsapp":"\/"}}
        return send(req, 'Buscando saldo da conta na D4sign');
    }


    // ENDPOINTS DOCUMENTOS:


    // BINARYFILE
    public static CalloutDTO postDocument(String base64, String mimeType, String name, String folderId){
        // EXEMPLO:
        //curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/uuid_safe/uploadbinary?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "base64_binary_file": "base64",
        // "mime_type": "mime_type", --> EXEMPLO: application/pdf
        // "name": "name",
        // "uuid_folder": "folderId"
        // }
        // '

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + d4signSettings.uuid_safe__c + '/uploadbinary?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"base64_binary_file": "' + base64 + '", "mime_type": "' + mimeType + '", "name": "' + name + '"}';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // {"message":"success","uuid":"409509d4-94da-4de3-b969-68a345c4ac7d"}
        return send(req, 'Criando documento binário na D4sign');
    }

    // BINARYFILE
    public static CalloutDTO postChildDocument(String documentId, String base64, String mimeType, String name){
        //EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/uploadslavebinary?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "base64_binary_file": "base64",
        // "mime_type": "mimeType",
        // "name": "name"
        // }
        // '

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + documentId + '/uploadslavebinary?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"base64_binary_file": "' + base64 + '", "mime_type": "' + mimeType + '", "name": "' + name + '"}';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // {"message":"File created"}
        return send(req, 'Criando documento anexado ao documento principal na D4sign');
    }


    // DOCUMENT
    public static CalloutDTO getAllDocuments(){
        // GET https://sandbox.d4sign.com.br/api/v1/documents
        //EXEMPLO:
        //     curl --request GET \
        //  --url 'https://sandbox.d4sign.com.br/api/v1/documents?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //  --header 'accept: application/json'

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'documents?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // [{"total_documents":1,"total_in_this_page":1,"current_page":1,"total_pages":1},{"uuidDoc":"42facacb-3f9a-45f5-95a8-bf86afc2f45b","nameDoc":"documentoTeste","type":"application\/pdf","size":"573","pages":null,"uuidSafe":"f8f48a97-f161-4188-b795-d2f082815218","safeName":"Salesforce","statusId":"2","statusName":"Aguardando Signat\u00e1rios","statusComment":null,"whoCanceled":null}]
        return send(req, 'Buscando todos os documentos da D4sign');
    }


    // DOCUMENT
    public static CalloutDTO getDocument(String documentId){
        // GET https://sandbox.d4sign.com.br/api/v1/documents/{uuid-document}
        //EXEMPLO:
        // curl --request GET 
        // --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json'

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'documents/' + documentId + '?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // [{"uuidDoc":"42facacb-3f9a-45f5-95a8-bf86afc2f45b","nameDoc":"documentoTeste","type":"application\/pdf","size":"573","pages":null,"uuidSafe":"f8f48a97-f161-4188-b795-d2f082815218","safeName":"Salesforce","statusId":"2","statusName":"Aguardando Signat\u00e1rios","statusComment":null,"whoCanceled":null}]
        return send(req, 'Buscando documento na D4sign');
    }


    // DOCUMENT
    public static CalloutDTO getAllDocumentsByStage(String id_fase) {
        // GET https://sandbox.d4sign.com.br/api/v1/documents/{id-fase}/status
        //EXEMPLO:
        //     curl --request GET \
        //  --url 'https://sandbox.d4sign.com.br/api/v1/documents/id_fase/status?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //  --header 'accept: application/json'

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'documents/' + id_fase + '/status?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // {"total_documents":1,"total_in_this_page":1,"current_page":1,"total_pages":1},{"uuidDoc":"42facacb-3f9a-45f5-95a8-bf86afc2f45b","nameDoc":"documentoTeste","type":"application\/pdf","size":"573","pages":null,"uuidSafe":"f8f48a97-f161-4188-b795-d2f082815218","safeName":"Salesforce","statusId":"2","statusName":"Aguardando Signat\u00e1rios","statusComment":null,"whoCanceled":null,"list":null}]
        return send(req, 'Buscando documentos por fase na D4sign');
    }



    // DOCUMENT
    public static CalloutDTO viewDocument(String documentId){
        // EXEMPLO:
        //     curl --request POST \
        //     --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/generate-document-view?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        //     --header 'accept: application/json' \
        //     --header 'content-type: application/json' \
        //     --data '
        // {
        // "with_attachments": true
        // }
        // '

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + documentId + '/generate-document-view?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"with_attachments": true}';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
                // {"doc_principal":"https:\/\/sandbox.d4sign.com.br\/email\/docoriginalshowV2\/Visualizar%20documento?url=aHR0cHM6Ly9jb250cmF0b2F6dWxtZWRpYWRldi5zMy5zYS1lYXN0LTEuYW1hem9uYXdzLmNvbS8xN2U3NGQ3YS00NWQ1LTQ0YjEtYWUwOS02ZjM0YTA1Y2FmYjMvNDJmYWNhY2ItM2Y5YS00NWY1LTk1YTgtYmY4NmFmYzJmNDViL29yaWdpbmFsLnBkZj94LWFtei1zZXJ2ZXItc2lkZS1lbmNyeXB0aW9uLWN1c3RvbWVyLWtlWT1abUZoWldObFptSmpNR1UwTkROaU16bGhZakkzWm1Ga1lUSmlNalUyTnprJTNEJngtYW16LXNlcnZlci1zaWRlLWVuY3J5cHRpb24tY3VzdG9tZXIta2V5LU1ENT1
        return send(req, 'Gerando visualização do documento na D4sign');
    }

    //DOCUMENT
    public static CalloutDTO sendDocumentForSignature(String documentId, String skip_email, String workflow, String message, String sign_limit_date){ // ------------------------------- PARA MANDAR PRECISA CRIAR SIGNATÁRIO PRIMEIRO, CASO CONTRÁRIO VAI DAR ERRO DE  "mensagem_pt": "Documento sem signatários."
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
        // "sign_limit_date": "sign_limit_date" ----> DD-MM-YYYY
        // }
        // '

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'documents/' + documentId + '/sendtosigner?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"skip_email":' + skip_email + ', "workflow": ' + workflow + ', "message": "' + message + '", "sign_limit_date": "' + sign_limit_date + '"}';

        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('accept', 'application/json');
        req.setBody(body);
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // {"message":"File sent to successfully signing","mensagem_pt":"Documento enviado para assinatura."}
        return send(req, 'Enviando documento para assinatura na D4sign');
    }


    //DOCUMENT
    public static CalloutDTO cancelDocument(String documentId, String motivoCancelamento){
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

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'documents/' + documentId + '/cancel?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"comment": "' + motivoCancelamento + '"}';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // [{"uuidDoc":"42facacb-3f9a-45f5-95a8-bf86afc2f45b","nameDoc":"documentoTeste","type":"application\/pdf","size":"573","pages":null,"uuidSafe":"f8f48a97-f161-4188-b795-d2f082815218","safeName":"Salesforce","statusId":6,"statusName":"Cancelado","statusComment":"Teste de cancelamento","whoCanceled":null
        
        return send(req, 'Cancelando documento na D4sign');
    }

    
    // DOCUMENT
    public static CalloutDTO resendLinkDocument(String documentId, String email_whatsapp, String signerId){ // ------------------------------- PARA MANDAR PRECISA EXISTIR O SIGNATÁRIO, CASO CONTRÁRIO VAI DAR ERRO DE  "mensagem_pt": "Documento sem signatários."
        // O email ou whatsapp precisa ser o mesmo do signatário cadastrado, caso contrário vai dar erro de "message": "Invalid key signer"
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

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + documentId + '/resend?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"email": "' + email_whatsapp + '", "key_signer": "' + signerId + '"}';
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // {"message":"Message sent"}
        return send(req, 'Reenviando link do documento na D4sign');
    }




    // ENDPOINTS SIGNATÁRIOS:
    public static CalloutDTO listSigners(String documentId){
        //EXEMPLO:
            // curl --request GET \
            // --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/list?tokenAPI=tokenAPI&cryptKey=cryptKey' \
            // --header 'accept: application/json'

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'documents/' + documentId + '/list?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // [{"uuidDoc":"409509d4-94da-4de3-b969-68a345c4ac7d","nameDoc":"teste documento","type":"application\/pdf","size":"578","pages":null,"uuidSafe":"f8f48a97-f161-4188-b795-d2f082815218","safeName":"Salesforce","statusId":"3","statusName":"Aguardando Assinaturas","statusComment":null,"whoCanceled":null,"list":[{"key_signer":"MjQzNTg1","user_name":null,"user_document":null,"email":"1@grupo.d4sign.com.br","signed":"0","type":"1","nomenclatura":"Assinar","foreign":"0","certificadoicpbr":"0","assinatura_presencial":"0","embed_methodauth":"email","embed_smsnumber":null,"email_sent":"1","email_sent_status":null,"email_sent_message":null,"date":"2026-05-07 11:28:02","upload_allowed":"0","docauth":"0","docauthandselfie":"0","password_code":null,"auth_pix":"0","date_trigger":"2026-05-07 11:31:47"}]}]
        return send(req, 'Listando signatários do documento na D4sign');
    }

    public static CalloutDTO listGroupsFromSafe(){ // Grupo precisa ser criado dentro da plataforma D4Sign, não é possível criar via API, e o uuid_safe do grupo precisa ser o mesmo do safe onde o documento está para conseguir vincular os signatários ao grupo
        // EXEMPLO:
        // curl --request GET \
        // --url 'https://sandbox.d4sign.com.br/api/v1/groups/uuid_safe__c?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json'

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'groups/' + d4signSettings.uuid_safe__c + '?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // [{"uuid_grupo":"8a0e2857-d43d-4249-af39-747a6b6b7750","nome":"Representantes legais"}]
        return send(req, 'Listando grupos do cofre na D4sign');
    }

    public static CalloutDTO detailGroup(String groupId){
        // EXEMPLO:
        // curl --request GET \
        // --url 'https://sandbox.d4sign.com.br/api/v1/groups/uuid_safe__c/groupdetails/groupId?tokenAPI=tokenAPI&cryptKey=cryptKey' \
        // --header 'accept: application/json'

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'groups/' + d4signSettings.uuid_safe__c + '/groupdetails/' + groupId + '?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            // {"name_group":"Representantes legais","group_details":[{"uuid_conta":"17e74d7a-45d5-44b1-ae09-6f34a05cafb3","uuid_grupo":"8a0e2857-d43d-4249-af39-747a6b6b7750","email":"omegazworld@icloud.com","tipo_assinatura":"5","certificado_digital":"0","doc_auth":"0","assinatura_presencial":"0","estrangeiro":"0","removido":"0","dt_cadastro":"2026-05-07 12:40:00","desativar_remocao":"0","signatario_editavel":"0","doc_authselfie":"0","sequencia":"1","upload_permitido":"0","upload_obs":null,"clausula_destaque":"0","videoselfie":"0","tokensms":"0","tokenwhats":"0","senha":null,"nome_tipo_assinatura":"Assinar como testemunha"},{"uuid_conta":"17e74d7a-45d5-44b1-ae09-6f34a05cafb3","uuid_grupo":"8a0e2857-d43d-4249-af39-747a6b6b7750","email":"noah.aguiar@icloud.com","tipo_assinatura":"5","certificado_digital":"0","doc_auth":"0","assinatura_presencial":"0","estrangeiro":"0","removido":"0","dt_cadastro":"2026-05-07 12:40:16","desativar_remocao":"0","signatario_editavel":"0","doc_authselfie":"0","sequencia":"2","upload_permitido":"0","upload_obs":null,"clausula_destaque":"0","videoselfie":"0","tokensms":"0","tokenwhats":"0","senha":null,"nome_tipo_assinatura":"Assinar como testemunha"},{"uuid_conta":"17e74d7a-45d5-44b1-ae09-6f34a05cafb3","uuid_grupo":"8a0e2857-d43d-4249-af39-747a6b6b7750","email":"noah.aguiar@usp.br","tipo_assinatura":"4","certificado_digital":"0","doc_auth":"0","assinatura_presencial":"0","estrangeiro":"0","removido":"0","dt_cadastro":"2026-05-07 12:40:26","desativar_remocao":"0","signatario_editavel":"0","doc_authselfie":"0","sequencia":"3","upload_permitido":"0","upload_obs":null,"clausula_destaque":"0","videoselfie":"0","tokensms":"0","tokenwhats":"0","senha":null,"nome_tipo_assinatura":"Assinar como parte"}]}
        return send(req, 'Buscando detalhes do grupo na D4sign');
    }

    public static CalloutDTO postSigners(String documentId, String groupId, List<Map<String, String>> signers) { // Group só pode ser preenchido em uma fase específica do processo

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c
            + 'documents/' + documentId
            + '/createlist?tokenAPI=' + d4signSettings.token__c
            + '&cryptKey=' + d4signSettings.cryptKey__c;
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
            //signerJson.put('uuid_grupo', groupId); // Não é um atributo de signatário, é um Id de grupo de quais os signatários fazem parte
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

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        // EXEMPLO DE RESPONSE:
            // {"message":[{"key_signer":"MjQzNjI5","email":"omegazworld@icloud.com","act":"1","foreign":"0","certificadoicpbr":0,"assinatura_presencial":0,"doc_auth":"0","embed_methodauth":"email","embed_smsnumber":"+","upload_allow":"0","upload_obs":"","docauthandselfie":0,"skipemail":0,"whatsapp":0,"password_code":"","auth_pix":0,"videoselfie":"0","status":"created","success":"1"}]}
        req.setTimeout(120000);
        return send(req, 'Criando signatários do documento na D4sign');
    }


    public static CalloutDTO postSingleSigner(String documentId, Map<String, String> signer) {

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c
            + 'documents/' + documentId
            + '/createlist?tokenAPI=' + d4signSettings.token__c
            + '&cryptKey=' + d4signSettings.cryptKey__c;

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

        Map<String, Object> bodyWrapper = new Map<String, Object>{
            'signers' => new List<Object>{ signerJson }
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(bodyWrapper));
        req.setTimeout(120000);
        return send(req, 'Criando signatário na D4sign');
    }


    public static CalloutDTO editSigner(String documentId, String signerId, String emailBefore, String emailAfter){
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

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + documentId + '/changeemail?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"email-before": "' + emailBefore + '", "email-after": "' + emailAfter + '", "key-signer": "' + signerId + '"}';
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        // EXEMPLO DE RESPONSE:
            // {"message":"E-mail changed","mensagem_pt":"E-mail alterado."}
        req.setTimeout(120000);
        return send(req, 'Editando e-mail do signatário na D4sign');
    }

    public static CalloutDTO editSMSNumber(String documentId, String signerId, String email, String sms_number){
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

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + documentId + '/changesmsnumber?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"email": "' + email + '", "sms-number": "' + sms_number + '", "key-signer": "' + signerId + '"}'; // sms number sem caracteres especiais e sem DDI
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        // EXEMPLO DE RESPONSE:
            // {"message":"SMS number changed","mensagem_pt":"N\u00famero alterado."}
        req.setTimeout(120000);
        return send(req, 'Editando número de SMS do signatário na D4sign');
    }

    public static CalloutDTO changePasswordSigner( String documentId, String email, String password, String signerId){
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

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + documentId + '/changepasswordcode?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"email": "' + email + '", "password-code": "' + password + '", "key-signer": "' + signerId + '"}'; //password deve ser apenas numerica
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        // EXEMPLO DE RESPONSE:
            // {"message":"Password code changed","mensagem_pt":"C\u00f3digo alterado."}
        req.setTimeout(120000);
        return send(req, 'Alterando código de senha do signatário na D4sign');
    }

    public static CalloutDTO deleteSigner(String documentId, String email, String signerId){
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

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + documentId + '/removeemaillist?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"email-signer": "' + email + '", "key-signer": "' + signerId + '"}';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        // EXEMPLO DE RESPONSE:
            // {"message":"E-mail has removed","mensagem_pt":"Signat\u00e1rio removido."}
        req.setTimeout(120000);
        return send(req, 'Removendo signatário do documento na D4sign');
    }

    public static CalloutDTO changeSignerInformation(String documentId, String signerId, String email, String name, String documentation, String birthday){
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
        // "documentation": "documentation", --> sem caracteres especiais, apenas números
        // "birthday": "birthday" --> DD-MM-YYYY
        // }
        // '

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String url = d4signSettings.host__c + 'documents/' + documentId + '/addinfo?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        String body = '{"key_signer": "' + signerId + '", "email": "' + email + '", "display_name": "' + name + '", "documentation": "' + documentation + '", "birthday": "' + birthday + '"}';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('POST');
        req.setHeader('accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(body);
        // EXEMPLO DE RESPONSE:
            // {"uuid-doc":"409509d4-94da-4de3-b969-68a345c4ac7d","email":"1@grupo.d4sign.com.br","name":"Noah Teste","documentation":91338247387,"birthday":"30-08-2006","status":"added"}
        req.setTimeout(120000);
        return send(req, 'Alterando informações do signatário na D4sign');
    }

    public static CalloutDTO getSignatureLink(String documentId, String id_linkAssinatura){ // não achei esse ID de link de assinatura
        // EXEMPLO:
            // curl --request GET \
            // --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/signaturelink/id_linkAssinatura?tokenAPI=tokenAPI&cryptKey=cryptKey' \
            // --header 'accept: application/json'
        
        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'documents/' + documentId + '/signaturelink/' + id_linkAssinatura + '?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        req.setTimeout(120000);
        return send(req, 'Buscando link de assinatura na D4sign');
    }


    
    
    
    // ENDPOINTS WEBHOOKS:
    public static CalloutDTO listWebhooks(String documentId){
        // EXEMPLO:
            // curl --request GET \
            // --url 'https://sandbox.d4sign.com.br/api/v1/documents/documentId/webhooks?tokenAPI=tokenAPI&cryptKey=cryptKey' \
            // --header 'accept: application/json'

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();
        
        String url = d4signSettings.host__c + 'documents/' + documentId + '/webhooks?tokenAPI=' + d4signSettings.token__c +'&cryptKey=' + d4signSettings.cryptKey__c;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('accept', 'application/json');
        // EXEMPLO DE RESPONSE:
            // [{"uuid":"409509d4-94da-4de3-b969-68a345c4ac7d","webhook_url":"https:\/\/my.salesforce-sites.com\/hook\/services\/apexrest\/d4sign\/hook\/catch\/v1"}]
        req.setTimeout(120000);    
        return send(req, 'Listando webhooks do documento na D4sign');
    }

    public static CalloutDTO createWebhook(String documentId) {

        AssinaturaDigital__mdt d4signSettings = getD4signSettings();

        String endpoint =
            d4signSettings.host__c +
            'documents/' +
            documentId +
            '/webhooks' +
            '?tokenAPI=' + d4signSettings.token__c +
            '&cryptKey=' + d4signSettings.cryptKey__c;

        Map<String, String> body = new Map<String, String>{
            'url' => d4signSettings.webhook__c
        };

        HttpRequest req = new HttpRequest();

        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(body));
        req.setTimeout(120000);

        System.debug('D4SIGN ENDPOINT: ' + endpoint);
        System.debug('D4SIGN BODY: ' + req.getBody());

        return send(req, 'Criando webhook para o documento na D4sign');
    }



    private static CalloutDTO send(HttpRequest req, String operation) {
        CalloutDTO dto = new CalloutDTO();

        dto.request = req;
        dto.endpoint = req.getEndpoint();
        dto.method = req.getMethod();
        dto.executedAt = Datetime.now();
        dto.integrationName = 'D4Sign';
        dto.operation = operation;

        Long start = DateTime.now().getTime();

        try {
            Http http = new Http();
            HttpResponse res = http.send(req);

            dto.response = res;
            dto.statusCode = res.getStatusCode();
            dto.responseBody = res.getBody();
            dto.durationMs = DateTime.now().getTime() - start;
            dto.success = dto.isSuccess();

        } catch (Exception e) {
            dto.durationMs = DateTime.now().getTime() - start;
            dto.markError(e);
        }

        return dto;
    }



}