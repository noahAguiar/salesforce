public with sharing class CustomLightningPDFController {

    @AuraEnabled(cacheable=true)
    public static String buildUrl(
        String pageName,
        String recordId
    ) {

        if (String.isBlank(pageName)) {
            throw new AuraHandledException(
                'O nome da página Visualforce é obrigatório.'
            );
        }

        String url = '/apex/' + pageName;

        if (!String.isBlank(recordId)) {
            url += '?id=' + EncodingUtil.urlEncode(
                recordId,
                'UTF-8'
            );
        }

        return url;
    }
}