public with sharing class FlowCreateFileFromData {

    // ========= INPUT =========
    public class InputWrapper {

        @InvocableVariable
        public String base64String;

        @InvocableVariable
        public String fileUrl;

        @InvocableVariable(required=true)
        public String fileName;

        @InvocableVariable(required=true)
        public Id linkedEntityId;

        @InvocableVariable
        public String shareType;
    }

    // ========= OUTPUT =========
    public class OutputWrapper {
        @InvocableVariable
        public Id ContentDocumentId;
    }

    // ========= INVOCABLE =========
    @InvocableMethod(
        label='Criar Arquivo (Base64 ou URL) e Vincular Registro'
        description='Cria um arquivo a partir de Base64 ou URL e gera o ContentDocumentLink'
    )
    public static List<OutputWrapper> createFiles(List<InputWrapper> inputs) {

        List<OutputWrapper> outputs = new List<OutputWrapper>();

        if (inputs == null || inputs.isEmpty()) {
            return outputs;
        }

        List<ContentVersion> versions = new List<ContentVersion>();
        List<Id> linkedIds = new List<Id>();
        List<String> shareTypes = new List<String>();

        for (InputWrapper input : inputs) {

            Blob fileBlob;

            if (!String.isBlank(input.base64String)) {
                try {
                    String b64 = input.base64String;
                    if (b64.contains(',')) {
                        b64 = b64.substringAfter(',');
                    }
                    fileBlob = EncodingUtil.base64Decode(b64);
                } catch (Exception ex) {
                    continue;
                }
            }
            else if (!String.isBlank(input.fileUrl)) {
                try {
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(input.fileUrl);
                    req.setMethod('GET');
                    req.setTimeout(60000);

                    Http http = new Http();
                    HttpResponse res = http.send(req);

                    if (res.getStatusCode() == 200) {
                        fileBlob = res.getBodyAsBlob();
                    } else {
                        continue;
                    }
                } catch (Exception ex) {
                    continue;
                }
            } else {
                continue;
            }

            ContentVersion cv = new ContentVersion();
            cv.Title = input.fileName;
            cv.PathOnClient = input.fileName + '.pdf';
            cv.VersionData = fileBlob;

            versions.add(cv);
            linkedIds.add(input.linkedEntityId);
            shareTypes.add(
                String.isNotBlank(input.shareType) ? input.shareType : 'V'
            );
        }

        if (versions.isEmpty()) {
            return outputs;
        }

        insert versions;

        Map<Id, Id> versionToDocument = new Map<Id, Id>();
        for (ContentVersion cv : [
            SELECT Id, ContentDocumentId
            FROM ContentVersion
            WHERE Id IN :versions
        ]) {
            versionToDocument.put(cv.Id, cv.ContentDocumentId);
        }

        List<ContentDocumentLink> links = new List<ContentDocumentLink>();

        for (Integer i = 0; i < versions.size(); i++) {

            Id docId = versionToDocument.get(versions[i].Id);

            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.ContentDocumentId = docId;
            cdl.LinkedEntityId = linkedIds[i];
            cdl.ShareType = shareTypes[i];
            cdl.Visibility = 'AllUsers';
            links.add(cdl);

            // Retorno ContentDocumentId
            OutputWrapper out = new OutputWrapper();
            out.ContentDocumentId = docId;
            outputs.add(out);
        }

        insert links;

        return outputs;
    }
}