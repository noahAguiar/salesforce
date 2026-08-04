@RestResource(urlMapping='/api/clicksign/*')
global with sharing class ClicksignWebhook {
    
    @HttpPost
    global static void handlePost() {
        RestRequest req = RestContext.request;
        RestResponse resp = RestContext.response;
        
        try {
            String secret = AssinaturaDigital__mdt.getInstance('Clicksign').Secret__c;
            String requestBody = req.requestBody.toString();
            String receivedSignature = req.headers.get('Content-Hmac');
            
            Blob key = Blob.valueOf(secret);
            Blob data = Blob.valueOf(requestBody);
            Blob mac = Crypto.generateMac('HmacSHA256', data, key);
            String calculatedSignature = EncodingUtil.convertToHex(mac).toLowerCase();
            
            if (receivedSignature != null && receivedSignature.toLowerCase().replace('sha256=', '') == calculatedSignature) {
                
                
                Map<String, Object> fullResponse = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
                Map<String, Object> event = (Map<String, Object>) fullResponse.get('event');
                Map<String, Object> document = (Map<String, Object>) fullResponse.get('document');
                Map<String, Object> downloads = (Map<String, Object>) document.get('downloads');
                Map<String, Object> metadata = (Map<String, Object>) document.get('metadata');
                
                String eventName = (String) event.get('name');
                String occurredAt = (String) event.get('occurred_at');
                String documentKey = (String) document.get('key');
                String status = (String) document.get('status');
                
                ClicksignEvento__c evento = new ClicksignEvento__c();
                evento.EventName__c = eventName;
                evento.OccurredAt__c = occurredAt;
                evento.DocumentKey__c = documentKey;
                evento.StatusDocument__c = status;
                evento.OriginalFileURL__c = (String) downloads.get('original_file_url');
                evento.LinkDownload__c = (String) downloads.get('signed_file_url');
                evento.ZipedFileURL__c = (String) downloads.get('ziped_file_url');
                evento.Response__c = requestBody;
                
                Map<String, Object> dataEvent = (Map<String, Object>) event.get('data');
                
                // Tratamento para eventos com 'signers' (lista)
                if (dataEvent != null && dataEvent.containsKey('signers')) {
                    List<Object> signersList = (List<Object>) dataEvent.get('signers');
                    if (!signersList.isEmpty()) {
                        Map<String, Object> signer = (Map<String, Object>) signersList[0];
                        evento.SignerKey__c = String.valueOf(signer.get('key'));
                        evento.SignerName__c = String.valueOf(signer.get('name'));
                        evento.SignerEmail__c = String.valueOf(signer.get('email'));
                        evento.SignerBirthday__c = String.valueOf(signer.get('birthday'));
                        evento.SignerDocumentation__c = String.valueOf(signer.get('documentation'));
                        evento.SignerPhone__c = String.valueOf(signer.get('phone_number'));
                        evento.SignerCommunicateBy__c = String.valueOf(signer.get('communicate_by'));
                        evento.SignerAddress__c = String.valueOf(signer.get('address'));
                        evento.SignerLatitude__c = signer.containsKey('latitude') ? String.valueOf(signer.get('latitude')) : null;
                        evento.SignerLongitude__c = signer.containsKey('longitude') ? String.valueOf(signer.get('longitude')) : null;
                    }
                }
                
                // Tratamento para eventos com 'signer' (objeto único)
                else if (dataEvent != null && dataEvent.containsKey('signer')) {
                    Map<String, Object> signer = (Map<String, Object>) dataEvent.get('signer');
                    evento.SignerKey__c = String.valueOf(signer.get('key'));
                    evento.SignerName__c = String.valueOf(signer.get('name'));
                    evento.SignerEmail__c = String.valueOf(signer.get('email'));
                    evento.SignerBirthday__c = String.valueOf(signer.get('birthday'));
                    evento.SignerDocumentation__c = String.valueOf(signer.get('documentation'));
                    evento.SignerPhone__c = String.valueOf(signer.get('phone_number'));
                    evento.SignerCommunicateBy__c = String.valueOf(signer.get('communicate_by'));
                    evento.SignerAddress__c = String.valueOf(signer.get('address'));
                    evento.SignerLatitude__c = signer.containsKey('latitude') ? String.valueOf(signer.get('latitude')) : null;
                    evento.SignerLongitude__c = signer.containsKey('longitude') ? String.valueOf(signer.get('longitude')) : null;
                }
                
                // Tratamento para recusa
                if (eventName == 'refusal') {
                    Map<String, Object> refusal = (Map<String, Object>) dataEvent.get('refusal');
                    evento.RefusalReasons__c = String.join((List<String>) refusal.get('reasons'), ',');
                    evento.RefusalComment__c = String.valueOf(refusal.get('comment'));
                }
                
                insert evento;
                System.debug('Webhook recebido e validado. Evento registrado com Id: ' + evento.Id);
                resp.statusCode = 200;
                resp.responseBody = Blob.valueOf('OK');
                
                
            } else {
                ClicksignEvento__c evento = new ClicksignEvento__c();
                evento.Response__c = 'ASSINATURA INVÁLIDA';
                insert evento;
                
                System.debug('Assinatura inválida. Webhook rejeitado.');
                resp.statusCode = 403;
                resp.responseBody = Blob.valueOf('Forbidden: Invalid signature');
            }
            
            
        } catch (Exception e) {
            System.debug('Erro ao processar webhook: ' + e.getMessage());
            resp.statusCode = 500;
            resp.responseBody = Blob.valueOf('Error: ' + e.getMessage());
            
            ClicksignEvento__c evento = new ClicksignEvento__c();
            evento.Response__c = 'ERRO AO PROCESSAR WEBHOOK: ' + e.getMessage();
            insert evento;
        }
    }
}