public class CalloutDTO {

    // Request enviado
    public HttpRequest request;

    // Response recebido
    public HttpResponse response;

    // Atalhos úteis (evitam ficar chamando response.get...)
    public Integer statusCode;
    public String responseBody;

    // Metadados para log
    public String endpoint;
    public String method;

    // Construtor opcional (não obrigatório)
    public CalloutDTO() {}
}