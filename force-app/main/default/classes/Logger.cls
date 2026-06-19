@SuppressWarnings('PMD.ApexCRUDViolation')
public with sharing class Logger {

    private IntegrationLog__c log;
    private List<IntegrationLog__c> logs;

    public Logger() {
        this.log = new IntegrationLog__c();
        this.logs = new List<IntegrationLog__c>();
    }

    // =============================
    // SETTERS (mantidos iguais)
    // =============================

    public Logger setClicksignEnvelope(Id id) { this.log.ClicksignEnvelope__c = id; return this; }
    public Logger setClicksignDocumento(Id id) { this.log.ClicksignDocumento__c = id; return this; }
    public Logger setClicksignSignatario(Id id){ this.log.ClicksignSignatario__c = id; return this; }
    
    public Logger setD4signSigner(Id id){ this.log.D4signSigner__c = id; return this;}
    public Logger setD4signDocument(Id id){ this.log.D4signDocument__c = id; return this;}
    public Logger setD4signBinaryFile(Id id){ this.log.D4signBinaryFile__c = id; return this;}
    
    public Logger setIntegrationName(String v) { this.log.IntegrationName__c = v; return this; }
    public Logger setOperation(String v) { this.log.Operation__c = v; return this; }
    public Logger setDurationMs(Long v) {this.log.durationMs__c = v; return this;}
    public Logger setExecutedAt(Datetime v) {this.log.executedAt__c = v; return this;}
    public Logger setClass(String v) { this.log.ApexClass__c = v; return this; }
    public Logger setApexMethod(String v) { this.log.ApexMethod__c = v; return this; }
    public Logger setEndpoint(String v) { this.log.Endpoint__c = v; return this; }
    public Logger setRequestMethod(String v) { this.log.method__c = v; return this; }
    public Logger setSuccess(Boolean v) { this.log.success__c = v; return this; }
    public Logger setStatusCode(Integer v) { this.log.statusCode__c = v; return this; }

    public Logger setMessage(String v) {
        this.log.errorMessage__c = truncate(v);
        return this;
    }

    public Logger setRequest(String v) {
        this.log.requestBody__c = truncate(v);
        return this;
    }

    public Logger setResponse(String v) {
        this.log.responseBody__c = truncate(v);
        return this;
    }

    public Logger setexceptionStackTrace(String v) {
        this.log.exceptionStackTrace__c = truncate(v);
        return this;
    }

    private String truncate(String value) {
        if (String.isBlank(value)) return null;
        return value.length() > 32768 ? value.substring(0, 32767) : value;
    }

    // =============================
    // CORE
    // =============================

    public Logger add() {
        if (this.log != null) {
            logs.add(this.log);
        }
        this.log = new IntegrationLog__c();
        return this;
    }

    public void doInsert() {

        // garante que não perde último log
        if (this.log != null &&
            (this.log.integrationName__c != null ||
             this.log.errorMessage__c != null ||
             this.log.Endpoint__c != null)) {

            logs.add(this.log);
        }

        if (!logs.isEmpty()) {
            Database.insert(logs, false); // não quebra transação
        }
    }

}