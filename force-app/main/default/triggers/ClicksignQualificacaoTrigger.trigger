trigger ClicksignQualificacaoTrigger on ClicksignQualificacao__c (before insert, before update, before delete, after insert, after update, after delete) {
    new ClicksignQualificacaoTriggerHandler().run();
}