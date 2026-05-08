@RestResource(urlMapping='/api/d4sign/*')
global class D4signWebhook {
    @HttpPost
    global static void handlePost() {
        RestRequest req = RestContext.request;
        RestResponse resp = RestContext.response;
        
        try {
            String secret = DigitalSignature__mdt.getInstance('D4sign').Secret__c;
            String requestBody = req.requestBody.toString();
            String receivedSignature = req.headers.get('content-hmac');
            
            Blob key = Blob.valueOf(secret);
            Blob data = Blob.valueOf(requestBody);
            Blob mac = Crypto.generateMac('HmacSHA256', data, key);
            String calculatedSignature = EncodingUtil.convertToHex(mac).toLowerCase();
            
            if (receivedSignature != null && receivedSignature.toLowerCase().replace('sha256=', '') == calculatedSignature) {
                
                
                D4signHook__c wh = new D4signHook__c();
                wh.Request_Body__c = requestBody;
                wh.Hash__c = receivedSignature;
                insert wh;
                System.debug('Webhook recebido e validado. Evento registrado com Id: ' + wh.Id);
                resp.statusCode = 200;
                resp.responseBody = Blob.valueOf('OK');
                
                
            } else {
                D4signHook__c wh = new D4signHook__c();
                wh.Request_Body__c = requestBody + ' - ASSINATURA INVÁLIDA ' + '(Calculada: ' + calculatedSignature + ', Recebida: ' + receivedSignature + ')';
                wh.Hash__c = receivedSignature;
                insert wh;

                System.debug('Assinatura inválida. Webhook rejeitado.');
                resp.statusCode = 403;
                resp.responseBody = Blob.valueOf('Forbidden: Invalid signature');
            }
            
            
        } catch (Exception e) {
            System.debug('Erro ao processar webhook: ' + e.getMessage());
            resp.statusCode = 500;
            resp.responseBody = Blob.valueOf('Error: ' + e.getMessage());
            
            D4signHook__c wh = new D4signHook__c();
            wh.Request_Body__c = 'ERRO AO PROCESSAR WEBHOOK: ' + e.getMessage();
            insert wh;
        }
    }
}