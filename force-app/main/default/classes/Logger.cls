@SuppressWarnings('PMD.ApexCRUDViolation')
public with sharing class Logger {

    private IntegrationLog__c log;
    private List<IntegrationLog__c> logs;

    public Logger() {
        this.log = new IntegrationLog__c();
    }


    // D4SIGN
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



    // CLICKSIGN
    public Logger setClicksignEnvelope(Id clicksignEnvelopeId) {
        this.log.ClicksignEnvelope__c = clicksignEnvelopeId;
        return this;
    }

    public Logger setClicksignDocumento(Id clicksignDocumentoId) {
        this.log.ClicksignDocumento__c = clicksignDocumentoId;
        return this;
    }

    public Logger setClicksignSignatario(Id clicksignSignatarioId){
        this.log.ClicksignSignatario__c = clicksignSignatarioId;
        return this;
    }



    // GENERIC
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
        this.log.method__c = method;
        return this;
    }

    public Logger setSuccess(Boolean success) {
        this.log.success__c = success;
        return this;
    }

    public Logger setStatusCode(Integer statusCode) {
        this.log.statusCode__c = statusCode;
        return this;
    }

    public Logger setMessage(String message) {
        this.log.errorMessage__c = message.length() > 32768 ? message.substring(0, 32767) : message;
        return this;
    }

    public Logger setRequest(String request) {
        this.log.requestBody__c = request.length() > 32768 ? request.substring(0, 32767) : request;
        return this;
    }

    public Logger setResponse(String response) {

        if (String.isBlank(response)) {
            this.log.responseBody__c = null;
            return this;
        }

        this.log.responseBody__c =
            response.length() > 32768
                ? response.substring(0, 32767)
                : response;

        return this;
    }

    public Logger setTimeoutMs(Integer timeoutMs) {
        this.log.timeoutMs__c = timeoutMs;
        return this;
    }

    public Logger setExecutedAt(Datetime executedAt) {
        this.log.executedAt__c = executedAt;
        return this;
    }

    public Logger setDurationMs(Long durationMs) {
        this.log.durationMs__c = durationMs;
        return this;
    }

    public Logger setIntegrationName(String integrationName) {
        this.log.integrationName__c = integrationName;
        return this;
    }

    public Logger setOperation(String operation) {
        this.log.operation__c = operation;
        return this;
    }

    public Logger setexceptionStackTrace(String exceptionStackTrace) {
        this.log.exceptionStackTrace__c = exceptionStackTrace.length() > 32768 ? exceptionStackTrace.substring(0, 32767) : exceptionStackTrace;
        return this;
    }

    public Logger add() {
        if (this.logs == null) {
            this.logs = new List<IntegrationLog__c>();
        }
        this.logs.add(this.log);
        this.log = new IntegrationLog__c();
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