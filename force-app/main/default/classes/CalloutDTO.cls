public with sharing class CalloutDTO {

    // =========================
    // REQUEST
    // =========================
    public HttpRequest request;
    public String requestBody;
    public Map<String, String> requestHeaders;

    public String endpoint;
    public String method;
    public Integer timeoutMs;

    // =========================
    // RESPONSE
    // =========================
    public HttpResponse response;
    public Integer statusCode;
    public String responseBody;
    public Map<String, String> responseHeaders;

    // =========================
    // CONTROLE / METADADOS
    // =========================
    public Datetime executedAt;
    public Long durationMs;

    public Boolean success;
    public String errorMessage;
    public String exceptionStackTrace;

    // Identificação da integração
    public String integrationName;   // ex: 'D4sign'
    public String operation;         // ex: 'POST Document'

    // =========================
    // HELPERS
    // =========================
    public Boolean isSuccess() {
        return statusCode != null && statusCode >= 200 && statusCode < 300;
    }

    public void markSuccess() {
        this.success = true;
    }

    public void markError(Exception e) {
        this.success = false;
        this.errorMessage = e.getMessage();
        this.exceptionStackTrace = e.getStackTraceString();
    }
}