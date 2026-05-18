trigger ClicksignEnvelopeTrigger on ClicksignEnvelope__c (before insert, before update, before delete, after insert, after update, after delete) {
    new ClicksignEnvelopeTriggerHandler().run();
}