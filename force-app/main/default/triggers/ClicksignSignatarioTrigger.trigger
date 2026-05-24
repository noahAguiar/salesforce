trigger ClicksignSignatarioTrigger on ClicksignSignatario__c (before insert, before update, before delete, after insert, after update, after delete) {
    new ClicksignSignatarioTriggerHandler().run();
}