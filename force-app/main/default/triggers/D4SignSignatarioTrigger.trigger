trigger D4SignSignatarioTrigger on D4SignSignatario__c (before insert, before update, before delete, after insert, after update, after delete) {
    new D4SignSignatarioTriggerHandler().run();
}