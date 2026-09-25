public class ClicksignRateLimiter {

    public static final Integer WINDOW_MS = 10000;
    public static final Integer MAX_REQUESTS_PER_WINDOW = 18;

    public class ReservationResult {

        public Integer requested;
        public Integer granted;
        public Datetime retryAt;

        public ReservationResult(
            Integer requested,
            Integer granted,
            Datetime retryAt
        ) {
            this.requested = requested;
            this.granted = granted;
            this.retryAt = retryAt;
        }

        public Boolean hasSlots() {
            return granted != null && granted > 0;
        }

        public Boolean isFullyGranted() {
            return granted != null &&
                   requested != null &&
                   granted == requested;
        }
    }

    public static ReservationResult reserveSlots(
        Integer requested
    ) {

        if (
            requested == null ||
            requested <= 0
        ) {
            return new ReservationResult(
                0,
                0,
                null
            );
        }

        if (
            requested >
            MAX_REQUESTS_PER_WINDOW
        ) {
            throw new IllegalArgumentException(
                'Não é possível reservar mais de ' +
                MAX_REQUESTS_PER_WINDOW +
                ' requests por janela.'
            );
        }

        ClicksignRateWindow__c window;

        try {

            window = [
                SELECT
                    Id,
                    ClicksignWindowStart__c,
                    ClicksignRequestCount__c
                FROM ClicksignRateWindow__c
                WHERE Name = 'GLOBAL'
                LIMIT 1
                FOR UPDATE
            ];

        } catch (QueryException e) {

            System.debug(
                LoggingLevel.ERROR,
                'ClicksignRateWindow__c GLOBAL não encontrado: ' +
                e.getMessage()
            );

            return new ReservationResult(
                requested,
                0,
                System.now().addSeconds(11)
            );
        }

        Long nowMs =
            System.now().getTime();

        Long windowStartMs =
            window.ClicksignWindowStart__c == null
                ? null
                : window.ClicksignWindowStart__c.longValue();

        if (
            windowStartMs == null ||
            nowMs - windowStartMs >= WINDOW_MS
        ) {

            window.ClicksignWindowStart__c =
                nowMs;

            window.ClicksignRequestCount__c =
                0;

            windowStartMs =
                nowMs;
        }

        Integer currentCount =
            window.ClicksignRequestCount__c == null
                ? 0
                : window.ClicksignRequestCount__c.intValue();

        Integer available =
            MAX_REQUESTS_PER_WINDOW -
            currentCount;

        if (
            available < requested
        ) {

            return new ReservationResult(
                requested,
                0,
                System.now().addSeconds(11)
            );
        }

        window.ClicksignRequestCount__c =
            currentCount + requested;

        update window;

        return new ReservationResult(
            requested,
            requested,
            null
        );
    }
}