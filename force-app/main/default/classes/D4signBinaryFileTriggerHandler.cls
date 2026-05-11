public without sharing class D4signBinaryFileTriggerHandler extends TriggerHandler {

    public override void afterInsert() {
        publishD4signBinaryFileIntegrate();
    }

    public override void afterUpdate() {
        publishD4signBinaryFileIntegrate();
    }

    public static void publishD4signBinaryFileIntegrate() {
        List<D4signIntegration__e> events = new List<D4signIntegration__e>();
        for (D4signBinaryFile__c D4signBinaryFile : (List<D4signBinaryFile__c>) Trigger.new) {
            D4signIntegration__e event = new D4signIntegration__e(
                D4signBinaryFile__c = D4signBinaryFile.Id
            );
            events.add(event);
        }
        if (events.size() > 0) {
            EventBus.publish(events);
        }
    }  
}