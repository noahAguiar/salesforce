trigger ClicksignEventoTrigger on ClicksignEvento__c (before insert, before update, before delete, after insert, after update, after delete) {
    new ClicksignEventoTriggerHandler().run();
}