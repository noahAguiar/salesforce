({
    doInit : function(component, event, helper) {
        //Doing URL parsing to solve issue with community' users. Fernando@23/04/2019
        var action = component.get("c.getBaseUrl"),
            url = component.get("v.iframeURL");

        action.setParams({
            pUrl : url
        });

        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS") {
                component.set("v.iframeURL", response.getReturnValue());
                helper.getURL(component, event);
            } else {
                var errors = response.getError(),
                    messageError = '';

                if (errors) {
                    for(var i=0; i < errors.length; i++) {
                        if(errors[i].message) {
                            messageError += (messageError.length > 0 ? '\n' : '') + errors[i].message;
                        }
                    }
                } else {
                    messageError += (messageError.length > 0 ? '\n' : '') + 'Unknown error';
                }
                console.log('Error: '+messageError);
                component.set("v.showErrors",true);
                component.set("v.errors",messageError);
                helper.fireEventError(component,messageError);
            }
        });
        $A.enqueueAction(action);
    },

    onChangeCheck: function(component, event, helper){
        var chk = component.find("chkDigital").get('v.checked');
        component.set("v.isDigital", chk);
        component.set("v.file",null);
        helper.getURL(component, event);
    }
})