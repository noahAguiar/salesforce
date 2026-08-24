public with sharing class D4SignDocumentoController {

    public String signedUrl { get; private set; }
    public String errorMessage { get; private set; }

    public D4signDocumentoController() {
        loadSignedUrl();
    }

    // ================================
    // MÉTODO PRINCIPAL
    // ================================
    private void loadSignedUrl() {
        try {
            String docId = ApexPages.currentPage().getParameters().get('docId');

            if (String.isBlank(docId)) {
                errorMessage = 'Parâmetro docId não informado.';
                return;
            }

            D4SignEnvelope__c env = [
                SELECT Id, D4SignDocumento__r.D4SignUuid_document__c
                FROM D4SignEnvelope__c
                WHERE Id = :docId
                LIMIT 1
            ];

            if (env.D4SignDocumento__r == null || 
                String.isBlank(env.D4SignDocumento__r.D4SignUuid_document__c)) {
                
                errorMessage = 'Documento não possui documentId na D4Sign.';
                return;
            }

            AssinaturaDigital__mdt settings = getD4SignSettings();

            HttpRequest req = new HttpRequest();
            req.setEndpoint(
                settings.host__c +
                'documents/' +
                env.D4SignDocumento__r.D4SignUuid_document__c +
                '/download' +
                '?tokenAPI=' + settings.token__c +
                '&cryptKey=' + settings.cryptKey__c
            );

            req.setMethod('POST');
            req.setHeader('Accept', 'application/json');
            req.setHeader('Content-Type', 'application/json');

            // BODY
            req.setBody(JSON.serialize(new Map<String, Object>{
                'type' => 'pdf',
                'language' => 'pt',
                'encoding' => false,
                'document' => false,
                'videoselfie_frame' => false
            }));

            Http http = new Http();
            System.debug('### ENDPOINT FINAL: ' + req.getEndpoint());
            HttpResponse res = http.send(req);

            System.debug('### D4SIGN RESPONSE: ' + res.getBody());

            if (res.getStatusCode() == 200) {
                Map<String, Object> json = 
                    (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                
                System.debug('### D4SIGN JSON: ' + json);

                signedUrl = (String) json.get('url');

                System.debug('### D4SIGN SignedURL: ' + signedUrl);

            } else {
                errorMessage = 'Erro na D4Sign: ' + res.getBody();
            }

        } catch (Exception e) {
            errorMessage = 'Erro inesperado: ' + e.getMessage();
            System.debug('### ERRO: ' + e);
        }
    }

    // ================================
    // METADATA
    // ================================
    private static AssinaturaDigital__mdt getD4SignSettings() {
        return [
            SELECT cryptKey__c, host__c, uuid_safe__c, token__c, secret__c 
            FROM AssinaturaDigital__mdt 
            WHERE DeveloperName = 'D4Sign' 
            LIMIT 1
        ];
    }
}