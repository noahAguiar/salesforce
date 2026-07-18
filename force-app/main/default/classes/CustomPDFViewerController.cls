public class CustomPDFViewerController {
    @AuraEnabled
    public static String getContentAsPDF(String pageURL) {
        try {
            if (String.isBlank(pageURL)) {
                throw new AuraHandledException('pageURL não pode ser vazio');
            }

            String path = getBaseUrl(pageURL);
            PageReference page = new PageReference(path);

            if (page == null) {
                throw new AuraHandledException('PageReference inválido');
            }

            String result;

            if (path.containsIgnoreCase('PreviewContentVersion')) {
                ContentDocument cd = new ContentDocument(id = page.getParameters().get('Id'));
                ApexPages.StandardController sc = new ApexPages.StandardController(cd);
                PreviewContentVersionCTR previewCTR = new PreviewContentVersionCTR(sc);
                result = previewCTR.getVersionData();
            } else {
                Blob content = Test.isRunningTest()
                    ? Blob.valueOf('Unit.Test')
                    : page.getContent();

                result = EncodingUtil.base64Encode(content);
            }

            return result;

        } catch (Exception e) {
            System.debug('ERRO getContentAsPDF: ' + e.getMessage());
            System.debug(e.getStackTraceString());
            throw new AuraHandledException('Ooops. ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static String getBaseUrl(String pUrl) {
        try {
            if (String.isBlank(pUrl)) {
                throw new AuraHandledException('URL inválida');
            }

            // 🔹 Se já for path relativo, retorna direto
            if (pUrl.startsWith('/')) {
                return pUrl;
            }

            // 🔹 Se for URL completa, extrai o path
            Url u = new Url(pUrl);
            return u.getPath() + 
                (String.isNotBlank(u.getQuery()) ? '?' + u.getQuery() : '');

        } catch (Exception e) {
            throw new AuraHandledException('Ooops. ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static string loadData(String pUrl) {
        try {
            String path = CustomPDFViewerController.getBaseUrl(pUrl);
            String base64Content = CustomPDFViewerController.getContentAsPDF(pUrl);
            Boolean hasToggleDocumento = CustomPDFViewerController.showToggleIsDigital();

            JSONGenerator gen = JSON.createGenerator(true);

            gen.writeStartObject();
            gen.writeStringField('base64Content', base64Content);
            gen.writeStringField('url', path);
            gen.writeBooleanField('showIsDigital', hasToggleDocumento);
            gen.writeEndObject();

            return gen.getAsString();
        } catch (Exception e) {
            System.debug('Erro ao carregar dados: ' + e.getMessage());
            System.debug(e.getStackTraceString());
            throw new AuraHandledException('Ooops. ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static String getBaseUrlSystem() {
        return URL.getOrgDomainUrl().toExternalForm();
    }

    @AuraEnabled
    public static Boolean showToggleIsDigital() {
        return FeatureManagement.checkPermission('Toggle_Documento_Digital');
    }

    @AuraEnabled
    public static string loadVSPageAttributes(Id recordId, String pageName, String urlParameters) {
        try {
            String iframeURL = 'apex/' + pageName + '?id=' + recordId;
            String vfHost = CustomPDFViewerController.getBaseUrlSystem();

            iframeURL = CustomPDFViewerController.getBaseUrl(iframeURL);

            if (urlParameters != null && urlParameters != '') {
                system.debug('\n\n\n@@@@urlParameters: ' + urlParameters);
                List<String> lstValues = urlParameters.split(',');
                String param = '';
                for (String v : lstValues) {
                    param += '&' + v;
                }
                iframeURL += param;
                system.debug('\n\n\n@@@@iframeURL: ' + iframeURL);
            }

            JSONGenerator gen = JSON.createGenerator(true);

            gen.writeStartObject();
            gen.writeStringField('iframeURL', iframeURL);
            gen.writeStringField('vfHost', vfHost);
            gen.writeEndObject();

            return gen.getAsString();
        } catch (Exception e) {
            throw new AuraHandledException('loadVSPageAttributes: ' + e.getMessage());
        }
    }
}