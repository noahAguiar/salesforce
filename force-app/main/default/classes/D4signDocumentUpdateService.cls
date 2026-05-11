public class D4signDocumentUpdateService {
    private Logger logger;
	//
    public D4signDocumentUpdateService() {
        this.logger = new Logger();
    }
    
    // @future(callout=true)
    public static void integrateD4signDocument(Id D4signDocumentId) {
        Logger logger = new Logger();
        logger.setClass('D4signDocumentUpdateService')
                .setApexMethod('updateD4signDocument')
                .setD4signDocument(D4signDocumentId);

        D4signDocument D4signDocumentRecord = D4signDocumentDAO.getInstance().getById(D4signDocumentId);
        
        Map<String, Object> mapD4signDocument = D4signVOD4signDocument.getInstance().convertD4signDocument(D4signDocumentRecord);
        logger.setRequest(JSON.serialize(mapD4signDocument));
        logger.setEndpoint(D4signCallout.endpoint('D4signDocument', null));

        try {

            if (D4signDocumentRecord.EnviadoAssinatura__c == false) {
                HttpResponse response = D4signCallout.postD4signDocument(JSON.serialize(mapD4signDocument));
                D4signVoD4signDocument.SalesforceApiResponse result = (D4signVoD4signDocument.SalesforceApiResponse) JSON.deserialize(response.getBody(), D4signVoD4signDocument.SalesforceApiResponse.class); 
                logger.setRequestMethod('POST')
                        .setStatusCode(response.getStatusCode())
                        .setResponse(response.getBody());

                System.debug( 'response.getStatusCode ' + response.getStatusCode());

                if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {
                    D4signDocument D4signDocumentToUpdate = new D4signDocument(Id = D4signDocumentRecord.Id);
                    D4signDocumentToUpdate.IdExternoBmw__c = result.id;
                    D4signDocumentToUpdate.Id_BMW__c = result.id;

                    TriggerHandler.bypass('D4signDocumentTriggerHandler');
                    update D4signDocumentToUpdate;
                    TriggerHandler.clearBypass('D4signDocumentTriggerHandler');
                    logger.setStatus('Sucesso');
                } else {
                    logger.setStatus('Erro');
                }

            } else {
                HttpResponse response;
                if (!String.isEmpty(D4signDocumentRecord.IdExternoBmw__c)) {
                    response = D4signCallout.patchD4signDocument(D4signDocumentRecord.IdExternoBmw__c, JSON.serialize(mapD4signDocument));
                }else if (!String.isEmpty(D4signDocumentRecord.Id_BMW__c)) {
                    response = D4signCallout.patchD4signDocument(D4signDocumentRecord.Id_BMW__c, JSON.serialize(mapD4signDocument));
                }
                logger.setRequestMethod('PATCH')
                        .setStatusCode(response.getStatusCode())
                        .setResponse(response.getBody());
                if (response.getStatusCode() == 204) {
                    logger.setStatus('Sucesso');
                } else {
                    logger.setStatus('Erro');
                }

                System.debug('response else: ' + response.getBody());
                System.debug( 'response.getStatusCode ' + response.getStatusCode());

            }
            
            Logger.doInsert();

        } catch (Exception e) {
            logger.setMessage(e.getMessage() + ' ' + e.getStackTraceString())
                    .setStatus('Erro')
                    .doInsert();
        }
                    
    }
    
    public class CustomException extends Exception {}
}