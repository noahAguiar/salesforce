trigger D4signHookTrigger on D4signHook__c (before insert, before update, before delete, after insert, after update, after delete) {
    new D4signHookTriggerHandler().run();
}