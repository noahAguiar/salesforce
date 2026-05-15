trigger D4signIntegrationTrigger on D4signIntegration__e (after insert) {
    new D4signIntegrationTriggerHandler().run();
}