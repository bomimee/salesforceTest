import { api, LightningElement } from 'lwc';
import getRecord from '@salesforce/apex/FileViewController.getRecord';
import {NavigationMixin} from 'lightning/navigation';

export default class FileView extends NavigationMixin(LightningElement) {
    @api recordId;
    
    itemList;
    mpItemList;
    mpdItemList;
    ioItemList;
    estItemList;
    billItemList;
    
    connectedCallback(){
        getRecord({recordId: this.recordId})
            .then(result => {
                this.itemList = result;                
                this.mpItemList = this.itemList.MediaPlan;
                this.mpdItemList = this.itemList.MediaPlanDetail;
                this.ioItemList = this.itemList.IO;
                this.estItemList = this.itemList.Estimate;
                this.billItemList = this.itemList.Billing;
            })
            .catch(error => {
                console.log(error);
            });
    }

    previewHandler(event){
        this[NavigationMixin.Navigate]({
            type:'standard__namedPage',
            attributes:{
                pageName:'filePreview'
            },
            state:{
                selectedRecordId: event.target.dataset.id
            }
        })
    }
    recordHandler(event){
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: event.target.dataset.id,
                actionName: 'view',
            },
        });
    }
    
}