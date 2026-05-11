public without sharing class D4signSignerTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        publishD4signSignerIntegrate();
    }

    public override void afterUpdate() {
        publishD4signSignerIntegrate();
    }

    public static void publishD4signSignerIntegrate() {
        List<D4signIntegration__e> events = new List<D4signIntegration__e>();
        for (D4signSigner__c D4signSigner : (List<D4signSigner__c>) Trigger.new) {
            D4signIntegration__e event = new D4signIntegration__e(
                D4signSigner__c = D4signSigner.Id
            );
            events.add(event);
        }
        if (events.size() > 0) {
            EventBus.publish(events);
        }
    }  
}