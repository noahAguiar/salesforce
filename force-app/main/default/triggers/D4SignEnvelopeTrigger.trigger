trigger D4SignEnvelopeTrigger on D4SignEnvelope__c (before insert, before update, before delete, after insert, after update, after delete) {
    new D4SignEnvelopeTriggerHandler().run();
}