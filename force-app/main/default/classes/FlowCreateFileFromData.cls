public with sharing class FlowCreateFileFromData {

    // ==========================================
    // INPUT
    // ==========================================

    public class InputWrapper {

        @InvocableVariable
        public String base64String;

        @InvocableVariable
        public String fileUrl;

        @InvocableVariable
        public String pageUrl;

        @InvocableVariable
        public Id contentDocumentId;

        @InvocableVariable(required=true)
        public String fileName;

        @InvocableVariable(required=true)
        public Id linkedEntityId;

        @InvocableVariable
        public String shareType;

        @InvocableVariable
        public String fileExtension;
    }

    // ==========================================
    // OUTPUT
    // ==========================================

    public class OutputWrapper {

        @InvocableVariable
        public Id contentDocumentId;

        @InvocableVariable
        public String status;

        @InvocableVariable
        public String message;
    }

    // ==========================================
    // INVOCABLE
    // ==========================================

    @InvocableMethod(
        label='Criar Arquivo e Vincular Registro'
        description='Cria arquivo a partir de Base64, URL, Visualforce Page ou ContentDocumentId'
    )
    public static List<OutputWrapper> createFiles(List<InputWrapper> inputs) {

        List<OutputWrapper> outputs = new List<OutputWrapper>();

        if(inputs == null || inputs.isEmpty()) {
            return outputs;
        }

        List<ContentVersion> versionsToInsert = new List<ContentVersion>();
        List<InputWrapper> validInputs = new List<InputWrapper>();

        for(InputWrapper input : inputs) {

            try {

                Blob fileBlob = getFileBlob(input);

                if(fileBlob == null) {

                    OutputWrapper out = new OutputWrapper();
                    out.status = 'ERROR';
                    out.message = 'Não foi possível obter o conteúdo do arquivo.';
                    outputs.add(out);

                    continue;
                }

                String extension = String.isBlank(input.fileExtension)
                    ? ''
                    : '.' + input.fileExtension;

                ContentVersion cv = new ContentVersion();
                cv.Title = input.fileName;
                cv.PathOnClient = input.fileName + extension;
                cv.VersionData = fileBlob;

                versionsToInsert.add(cv);
                validInputs.add(input);

            } catch (Exception ex) {

                OutputWrapper out = new OutputWrapper();
                out.status = 'ERROR';
                out.message = ex.getMessage();
                outputs.add(out);
            }
        }

        if(versionsToInsert.isEmpty()) {
            return outputs;
        }

        Database.SaveResult[] saveResults =
            Database.insert(versionsToInsert, false);

        Set<Id> versionIds = new Set<Id>();

        for(Database.SaveResult sr : saveResults) {
            if(sr.isSuccess()) {
                versionIds.add(sr.getId());
            }
        }

        Map<Id, Id> versionToDocumentMap = new Map<Id, Id>();

        for(ContentVersion cv : [
            SELECT Id, ContentDocumentId
            FROM ContentVersion
            WHERE Id IN :versionIds
        ]) {
            versionToDocumentMap.put(
                cv.Id,
                cv.ContentDocumentId
            );
        }

        List<ContentDocumentLink> links = new List<ContentDocumentLink>();

        for(Integer i = 0; i < saveResults.size(); i++) {

            Database.SaveResult sr = saveResults[i];
            InputWrapper input = validInputs[i];

            OutputWrapper out = new OutputWrapper();

            if(sr.isSuccess()) {

                Id contentDocumentId =
                    versionToDocumentMap.get(sr.getId());

                ContentDocumentLink cdl =
                    new ContentDocumentLink();

                cdl.ContentDocumentId = contentDocumentId;
                cdl.LinkedEntityId = input.linkedEntityId;
                cdl.ShareType =
                    String.isBlank(input.shareType)
                        ? 'V'
                        : input.shareType;
                cdl.Visibility = 'AllUsers';

                links.add(cdl);

                out.contentDocumentId = contentDocumentId;
                out.status = 'SUCCESS';

            } else {

                out.status = 'ERROR';
                out.message =
                    sr.getErrors()[0].getMessage();
            }

            outputs.add(out);
        }

        if(!links.isEmpty()) {
            insert links;
        }

        return outputs;
    }

    // ==========================================
    // MÉTODOS AUXILIARES
    // ==========================================

    private static Blob getFileBlob(InputWrapper input) {

        // Base64
        if(!String.isBlank(input.base64String)) {

            String b64 = input.base64String;

            if(b64.contains(',')) {
                b64 = b64.substringAfter(',');
            }

            return EncodingUtil.base64Decode(b64);
        }

        // URL externa
        if(!String.isBlank(input.fileUrl)) {

            HttpRequest req = new HttpRequest();
            req.setEndpoint(input.fileUrl);
            req.setMethod('GET');
            req.setTimeout(60000);

            HttpResponse res =
                (new Http()).send(req);

            if(res.getStatusCode() == 200) {
                return res.getBodyAsBlob();
            }

            return null;
        }

        // Visualforce Page
        if(!String.isBlank(input.pageUrl)) {

            PageReference pageRef =
                new PageReference(input.pageUrl);
            
            Blob fileBlob = pageRef.getContent();

            return fileBlob;
        }

        // ContentDocumentId
        if(input.contentDocumentId != null) {

            ContentVersion cv = [
                SELECT VersionData
                FROM ContentVersion
                WHERE ContentDocumentId = :input.contentDocumentId
                AND IsLatest = true
                LIMIT 1
            ];

            return cv.VersionData;
        }

        return null;
    }
}