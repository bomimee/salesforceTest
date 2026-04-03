({
	doInit: function(component, event, helper) {
    const getList = component.get('v.items'); 
    const getElement = component.get('v.element');
    const getElementIndex = getList.indexOf(getElement);

    // if getElementIndex is not equal to -1 it's means list contains this element. 
    if(getElementIndex != -1){ 
      component.set('v.condition',true);
    }else{
      component.set('v.condition',false);
    }
  },
})