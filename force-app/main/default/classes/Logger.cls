@SuppressWarnings('PMD.ApexCRUDViolation')
public with sharing class Logger {

    private D4signIntegrationLog__c log;
    private List<D4signIntegrationLog__c> logs;

    public Logger() {
        this.log = new D4signIntegrationLog__c();
    }

    public Logger setD4signDocument(Id d4signDocumentId) {
        this.log.D4signDocument__c = d4signDocumentId;
        return this;
    }

    public Logger setD4signSigner(Id d4signSignerId) {
        this.log.D4signSigner__c = d4signSignerId;
        return this;
    }

    public Logger setD4signBinaryFile(Id d4signBinaryFileId) {
        this.log.D4signBinaryFile__c = d4signBinaryFileId;
        return this;
    }

    public Logger setClass(String className) {
        this.log.ApexClass__c = className;
        return this;
    }
    
    public Logger setApexMethod(String apexMethod) {
        this.log.ApexMethod__c = apexMethod;
        return this;
    }

    public Logger setEndpoint(String endpoint) {
        this.log.Endpoint__c = endpoint;
        return this;
    }

    public Logger setRequestMethod(String method) {
        this.log.RequestMethod__c = method;
        return this;
    }

    public Logger setStatus(String status) {
        this.log.Status__c = status;
        return this;
    }

    public Logger setStatusCode(Integer statusCode) {
        this.log.StatusCode__c = statusCode;
        return this;
    }

    public Logger setMessage(String message) {
        this.log.Message__c = message.length() > 32768 ? message.substring(0, 32767) : message;
        return this;
    }

    public Logger setRequest(String request) {
        this.log.Request__c = request.length() > 32768 ? request.substring(0, 32767) : request;
        return this;
    }

    public Logger setResponse(String response) {
        this.log.Response__c = response.length() > 32768 ? response.substring(0, 32767) : response;
        return this;
    }

    public Logger add() {
        if (this.logs == null) {
            this.logs = new List<D4signIntegrationLog__c>();
        }
        this.logs.add(this.log);
        this.log = new D4signIntegrationLog__c();
        return this;
    }

    public void doInsert() {
        if (this.logs != null && !this.logs.isEmpty()) {
            insert this.logs;
            return;
        }
        insert this.log;
    }
}