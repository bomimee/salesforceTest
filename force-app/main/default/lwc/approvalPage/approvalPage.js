import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { loadStyle, loadScript } from 'lightning/platformResourceLoader';
import apexGetEmailByApproval from '@salesforce/apex/ApprovalController.emailByApproval';
import apexGetWorkItemCheck from '@salesforce/apex/ApprovalController.getWorkItemCheck';
import { CurrentPageReference } from 'lightning/navigation';
import PDFIMAGE from '@salesforce/resourceUrl/PDFimage';

export default class ClientApproval extends LightningElement {
   
    @track comment = '';
    @wire(CurrentPageReference)
    currentPageReference;
    
    recordId ='';
    workItemId ='';
    // 로고 이미지 경로
    groupmLogo   = `${PDFIMAGE}/GROUPM.png`;
    
    isCss =false;
    hasResponse = true;     
    isUpdateRecord = false;
    showSpinner = false;
    comment = '';
    approvalType ='';
    connectedCallback() {
    }
    renderedCallback() {
        if(!this.isCss) {
            this.setCss();
            this.setInit();
        }
        
    }

    setCss() {
        const selectors = [
            '.oneHeader',
            '.slds-global-header',
            '.slds-global-header_container',
            '.slds-context-bar',
            '.slds-utility-bar_container',
            '.runtime_header',
            '[role="banner"]',
            '.flexipageHeader',
            '.oneAppNavContainer',  
            '.slds-context-bar'
            
        ];
        const style = document.createElement('style');
        style.innerHTML = `
        .slds-template_default.slds-brand-band:before {
            display: none !important;
        }
        `;
        document.head.appendChild(style);
        // document.querySelectorAll('.slds-template_default.slds-brand-band')
        //     .forEach(el => el.style.display = 'none');
        // const targets = document.querySelectorAll('.slds-template__container, .oneContent, .windowViewMode-normal');
        //     targets.forEach(el => {
        //         el.style.background = '#FFE9EA'; //background-color: #FFE9EA;
        //         el.style.backgroundImage = 'none';
        //     });
        selectors.forEach(sel => {
            document.querySelectorAll(sel).forEach(el => { el.style.display = 'none';  });
            this.isCss = true;
        });
    }

    handleInput(event) {
        console.log(event.currnetTarget.value);
        this.comment = event.currnetTarget.value;
    }

    handleApprove() {
        this.showSpinner = true;
        this.approvalType ='Approve';
        apexGetEmailByApproval({
            recordId : this.workItemId,
            approvalType : this.approvalType,
            comment : this.comment
        }).then((result) => {
            this.showSpinner = false;
            this.approveByCheck();
        }).catch((error) => {
            console.log(error, ' < === approvalPage error');
            this.showSpinner = false;
        })
    }

    handleReject() {
        this.approvalType ='Reject';
        apexGetEmailByApproval({
            recordId : this.workItemId,
            approvalType : this.approvalType,
            comment : this.comment
        }).then((result) => {
            this.showSpinner = false;
            this.approveByCheck();
        }).catch((error) => {
            console.log(error, ' < === approvalPage error');
            this.showSpinner = false;
        });
    }

    setInit() {
        if (this.currentPageReference?.state) {
            this.recordId = this.currentPageReference.state.c__recordId;
            console.log('Extracted Record ID:', this.recordId);
            apexGetWorkItemCheck({
                recordId : this.recordId
            }).then((result) => {
                this.workItemId = result;
                if(!this.workItemId) {
                    console.log(this.workItemId + ' if');
                    this.hasResponse = false;
                }
                
            }).catch((error) => {
                console.log(error, ' < ===  approvalPage error');
            });
        }
    }

    approveByCheck() {
        apexGetWorkItemCheck({
            recordId : this.recordId
        }).then((result) => {
            this.workItemId = result;
            if(!this.workItemId) {
                this.isUpdateRecord =true;
                //this.hasResponse = false;
            }
            console.log(result+ '  workItemId');
        }).catch((error) => {
            console.log(error, ' < === approvalPage error');
        });
    }
}