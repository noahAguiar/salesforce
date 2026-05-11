public without sharing class D4signDocumentTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        publishD4signDocumentIntegrate();
    }

    public override void afterUpdate() {
        publishD4signDocumentIntegrate();
    }

    public static void publishD4signDocumentIntegrate() {
        List<D4signIntegration__e> events = new List<D4signIntegration__e>();
        for (D4signDocument__c D4signDocument : (List<D4signDocument__c>) Trigger.new) {
            D4signIntegration__e event = new D4signIntegration__e(
                D4signDocument__c = D4signDocument.Id
            );
            events.add(event);
        }
        if (events.size() > 0) {
            EventBus.publish(events);
        }
    }  
}