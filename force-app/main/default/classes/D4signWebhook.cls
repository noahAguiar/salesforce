@RestResource(urlMapping='/api/d4sign/*')
global class D4SignWebhook {

    @HttpPost
    global static void handlePost() {
        RestRequest req = RestContext.request;
        RestResponse resp = RestContext.response;

        try {
            String secret = AssinaturaDigital__mdt.getInstance('D4Sign').Secret__c;

            // HEADER da D4Sign
            String receivedSignature = req.headers.get('content-hmac');

            // BODY RAW
            Blob rawBody = req.requestBody;
            String requestBodyString = rawBody != null ? rawBody.toString() : '';

            // Parse JSON
            // Map<String, Object> bodyMap = (Map<String, Object>) JSON.deserializeUntyped(requestBodyString);
            // String uuid = (String) bodyMap.get('uuid');

            // HMAC usando UUID (REGRA D4SIGN)
            // Blob key = Blob.valueOf(secret);
            // Blob mac = Crypto.generateMac('HmacSHA256', Blob.valueOf(uuid), key);

            // String calculatedSignature = EncodingUtil.convertToHex(mac).toLowerCase();

            // // limpa prefixo
            // String cleanSignature = receivedSignature != null
            //     ? receivedSignature.toLowerCase().replace('sha256=', '')
            //     : null;

            // // LOG headers
            // String headersLog = 'HEADERS:\n';
            // for (String keyHeader : req.headers.keySet()) {
            //     headersLog += keyHeader + ' = ' + req.headers.get(keyHeader) + '\n';
            // }

            //if (cleanSignature != null && cleanSignature == calculatedSignature) {

                insert new D4SignEvento__c(
                    D4SignRequestBody__c = requestBodyString,
                    D4SignValido__c = true,
                    D4SignHash__c = receivedSignature
                );

                resp.statusCode = 200;
                resp.responseBody = Blob.valueOf('OK');

        //     } else {

        //         insert new D4SignEvento__c(
        //             D4SignRequestBody__c = 'STATUS: ASSINATURA INVALIDA PARA ASSINATURA: ' + calculatedSignature,
        //             D4SignValido__c = false,
        //             D4SignHash__c = req.headers.get('content-hmac')
        //         );

        //         resp.statusCode = 403;
        //         resp.responseBody = Blob.valueOf('Assinatura inválida');
        //     }

        } catch (Exception e) {

            insert new D4SignEvento__c(
                D4SignRequestBody__c = 'ERRO: ' + e.getMessage()
            );

            RestContext.response.statusCode = 500;
            RestContext.response.responseBody = Blob.valueOf(e.getMessage());
        }
    }
}