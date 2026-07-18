({
    getPDFContent: function (component, url) {
        var action = component.get("c.getContentAsPDF");
        component.set("v.errors", null);
        component.set("v.showErrors", false);
        action.setParams({
            pageURL: url
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var content = response.getReturnValue();
                component.set("v.file", content);
                this.fireEventChange(component, content);
            } else {
                var errors = response.getError(),
                    messageError = "";

                if (errors) {
                    for (var i = 0; i < errors.length; i++) {
                        if (errors[i].message) {
                            messageError += (messageError.length > 0 ? "\n" : "") + errors[i].message;
                        }
                    }
                } else {
                    messageError += (messageError.length > 0 ? "\n" : "") + "Unknown error";
                }
                component.set("v.showErrors", true);
                component.set("v.errors", messageError);
                this.fireEventError(component, messageError);
            }
        });
        $A.enqueueAction(action);
    },

    getURL: function (component, event) {
        var url = component.get("v.iframeURL"),
            file = component.get("v.file"),
            chk = $A.util.isUndefined(component.find("chkDigital")) ? false : component.find("chkDigital").get("v.checked"),
            digital = "&digital={0}",
            //showIsDigital = component.get('v.showIsDigital'),
            hideToolBar = component.get("v.hideToolBar"),
            urlAux = url.concat(digital.replace("{0}", chk));

        if (urlAux && !file) {
            this.getPDFContent(component, urlAux);
        }

        if (hideToolBar === true) {
            urlAux += "&#toolbar=0&view=FitH,100"; //hidden toolbar on pdf plugin
        }
        component.set("v.iframeURLAux", urlAux);
    },

    fireEventError: function (component, message) {
        var cmpEvent = component.getEvent("cmpItemError");
        cmpEvent.setParams({
            errors: message
        });
        cmpEvent.fire();
    },

    fireEventChange: function (component, value) {
        var cmpEvent = component.getEvent("cmpItemChange");
        cmpEvent.setParams({
            content: value
        });
        cmpEvent.fire();
    }
});