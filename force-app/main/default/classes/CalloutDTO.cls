public with sharing class CalloutDTO {

    // Request enviado
    public HttpRequest request;

    // Response recebido
    public HttpResponse response;

    // Atalhos úteis
    public Integer statusCode;
    public String responseBody;

    // Metadados para log
    public String endpoint;
    public String method;

    public CalloutDTO() {}
}