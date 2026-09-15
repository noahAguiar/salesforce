public class ClicksignRateLimiter {

    private static final Integer WINDOW_MS = 10000; // 10 segundos
    private static final Integer MAX_REQUESTS_PER_WINDOW = 18; // margem de segurança

    public static Integer reserveSlots(Integer requested) {

        if (requested == null || requested <= 0) {
            return 0;
        }

        // FOR UPDATE trava a linha até o fim da transação atual,
        // serializando qualquer transação concorrente que tente
        // ler/escrever o mesmo registro.
        ClicksignRateWindow__c window;

        try {
            window = [
                SELECT Id, ClicksignWindowStart__c, ClicksignRequestCount__c
                FROM ClicksignRateWindow__c
                WHERE Name = 'GLOBAL'
                LIMIT 1
                FOR UPDATE
            ];
        } catch (QueryException qe) {
            // Registro GLOBAL não existe - fail-open: permite o pedido inteiro
            // para não travar a integração por erro de setup.
            System.debug(LoggingLevel.ERROR, 'ClicksignRateWindow__c GLOBAL não encontrado: ' + qe.getMessage());
            return requested;
        }

        Long now = DateTime.now().getTime();

        if (window.ClicksignWindowStart__c == null ||
            (now - window.ClicksignWindowStart__c.longValue()) >= WINDOW_MS) {

            window.ClicksignWindowStart__c = now;
            window.ClicksignRequestCount__c = 0;
        }

        Integer currentCount = window.ClicksignRequestCount__c == null
            ? 0
            : window.ClicksignRequestCount__c.intValue();

        Integer available = MAX_REQUESTS_PER_WINDOW - currentCount;
        Integer granted = Math.max(0, Math.min(requested, available));

        window.ClicksignRequestCount__c = currentCount + granted;

        update window;

        return granted;
    }
}