public with sharing class GetBase64 {
    
    public class Request {
        @InvocableVariable(required=false)
        public String contentDocumentId; // ID do ContentDocument
        
        @InvocableVariable(required=false)
        public String pageUrl; // Ex: "/apex/ClicksignTermoEntrega?id=001XXXXXXXXXXXX"
        
        @InvocableVariable(required=false)
        public Boolean asPDF; // Se true, retorna PDF da página VF
    }
    
    public class Response {
        @InvocableVariable
        public String base64String;
    }
    
    @InvocableMethod(label='Get Base64 from Document or VF Page' description='Retorna Base64 de um ContentDocument ou de uma página Visualforce')
    public static List<Response> getBase64(List<Request> requests) {
        List<Response> responses = new List<Response>();
        
        for (Request req : requests) {
            Response res = new Response();
            
            try {
                if (String.isNotBlank(req.contentDocumentId)) {
                    // Busca arquivo pelo ContentDocumentId
                    ContentVersion cv = [SELECT VersionData FROM ContentVersion WHERE ContentDocumentId = :req.contentDocumentId ORDER BY CreatedDate DESC LIMIT 1];
                    Blob fileBlob = cv.VersionData;
                    res.base64String = EncodingUtil.base64Encode(fileBlob);
                    
                } else if (String.isNotBlank(req.pageUrl)) {
                    // Cria referência para a página VF usando a URL
                    PageReference pageRef = new PageReference(req.pageUrl);
                    
                    Blob pageContent;
                    if (req.asPDF == true) {
                        pageContent = pageRef.getContentAsPDF();
                    } else {
                        pageContent = pageRef.getContent();
                    }
                    
                    res.base64String = EncodingUtil.base64Encode(pageContent);
                    
                } else {
                    res.base64String = 'Nenhum parâmetro informado.';
                }
            } catch (Exception e) {
                res.base64String = 'Erro: ' + e.getMessage();
            }
            
            responses.add(res);
        }
        
        return responses;
    }
}