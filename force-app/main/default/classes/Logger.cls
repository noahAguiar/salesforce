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
    public Logger setClicksignQualificacao(Id id){ this.log.ClicksignQualificacao__c = id; return this; }
    public Logger setClicksignAutenticacao(Id id){ this.log.ClicksignAutenticacao__c = id; return this; }
    public Logger setClicksignRubrica(Id id){ this.log.ClicksignRubrica__c = id; return this; }
    public Logger setClicksignNotificacao(Id id){ this.log.ClicksignNotificacao__c = id; return this; }

    public Logger setD4SignSignatario(Id id){ this.log.D4SignSignatario__c = id; return this;}
    public Logger setD4SignDocumento(Id id){ this.log.D4SignDocumento__c = id; return this;}
    public Logger setD4SignEnvelope(Id id){ this.log.D4SignEnvelope__c = id; return this;}
    
    public Logger setIntegrationName(String v) { this.log.IntegrationName__c = v; return this; }
    public Logger setOperation(String v) { this.log.IntegrationOperation__c = v; return this; }
    public Logger setDurationMs(Long v) {this.log.IntegrationDurationMs__c = v; return this;}
    public Logger setExecutedAt(Datetime v) {this.log.IntegrationExecutedAt__c = v; return this;}
    public Logger setApexClass(String v) { this.log.IntegrationApexClass__c = v; return this; }
    public Logger setApexMethod(String v) { this.log.IntegrationApexMethod__c = v; return this; }
    public Logger setEndpoint(String v) { this.log.IntegrationEndpoint__c = v; return this; }
    public Logger setMethod(String v) { this.log.IntegrationMethod__c = v; return this; }
    public Logger setSuccess(Boolean v) { this.log.IntegrationSuccess__c = v; return this; }
    public Logger setStatusCode(Integer v) { this.log.IntegrationStatusCode__c = v; return this; }

    public Logger setErrorMessage(String v) {
        this.log.IntegrationErrorMessage__c = truncate(v);
        return this;
    }

    public Logger setRequestBody(String v) {
        this.log.IntegrationRequestBody__c = truncate(v);
        return this;
    }

    public Logger setResponseBody(String v) {
        this.log.IntegrationResponseBody__c = truncate(v);
        return this;
    }

    public Logger setExceptionStackTrace(String v) {
        this.log.IntegrationExceptionStackTrace__c = truncate(v);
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
            (this.log.IntegrationName__c != null ||
             this.log.IntegrationErrorMessage__c != null ||
             this.log.IntegrationEndpoint__c != null)) {

            logs.add(this.log);
        }

        if (!logs.isEmpty()) {
            Database.insert(logs, false); // não quebra transação
        }
    }

}