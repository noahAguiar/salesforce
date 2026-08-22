({
    doInit : function(component, event, helper) {

        const customUrl = component.get("v.customUrl");

        // Se o Flow já forneceu uma URL
        if (customUrl) {

            component.set("v.vfUrl", customUrl);
            component.set("v.isLoading", false);

            return;
        }

        const pageName = component.get("v.pageName");
        const recordId = component.get("v.recordId");

        if (!pageName) {

            component.set(
                "v.errorMessage",
                "O nome da página Visualforce não foi informado."
            );

            component.set("v.isLoading", false);

            return;
        }

        const action = component.get("c.buildUrl");

        action.setParams({
            pageName: pageName,
            recordId: recordId
        });

        action.setCallback(this, function(response) {

            const state = response.getState();

            if (state === "SUCCESS") {

                const url = response.getReturnValue();

                component.set("v.vfUrl", url);
                component.set("v.isLoading", false);

            } else {

                const errors = response.getError();

                console.error("Erro ao construir URL:", errors);

                component.set(
                    "v.errorMessage",
                    "Não foi possível carregar o documento."
                );

                component.set("v.isLoading", false);
            }
        });

        $A.enqueueAction(action);
    }
});