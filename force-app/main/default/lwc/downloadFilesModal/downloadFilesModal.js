import { LightningElement, api, wire, track } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getBillingDetailsWithFiles from '@salesforce/apex/DownloadFilesModalController.getBillingDetailsWithFiles';

export default class DownloadFilesModal extends LightningElement {
    @api recordId;

    @track billingDetails = [];
    @track isLoading = true;
    @track allDocumentIds = []; // 전체 다운로드할 파일 ID 목록 수집 저장

    // recordId가 받아지면 Apex를 호출합니다.
    @wire(getBillingDetailsWithFiles, { billingId: '$recordId' })
    wiredBillingDetails({ error, data }) {
        this.isLoading = true;
        
        if (data) {
            // UI 처리를 위해 데이터 가공
            let tempAllDocIds = [];
            
            this.billingDetails = data.map(detail => {
                let hasFiles = (detail.files && detail.files.length > 0);
                
                // 파일이 있으면 전체 ID 목록에 추가
                if (hasFiles) {
                    detail.files.forEach(file => {
                        tempAllDocIds.push(file.documentId);
                    });
                }
                
                return {
                    ...detail,
                    hasFiles: hasFiles
                };
            });
            
            this.allDocumentIds = tempAllDocIds;
            this.isLoading = false;
        } else if (error) {
            console.error('Error loading billing details: ', error);
            this.showToast('에러', '데이터를 불러오는 중 문제가 발생했습니다.', 'error');
            this.isLoading = false;
        }
    }

    // 조회된 레코드가 있는지 여부
    get hasRecords() {
        return this.billingDetails && this.billingDetails.length > 0;
    }

    // 다운로드 버튼 비활성화 여부 (파일이 1개도 없으면 버튼 비활성화)
    get isDownloadDisabled() {
        return this.allDocumentIds.length === 0;
    }

    // 모달창 닫기
    closeModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    // 전체 다중 파일 다운로드
    downloadAllFiles() {
        if (this.allDocumentIds.length === 0) {
            this.showToast('알림', '다운로드할 파일이 없습니다.', 'warning');
            return;
        }

        // Salesforce 표준 다중 파일 다운로드 URL 포맷 
        // /sfc/servlet.shepherd/document/download/{DocId1}/{DocId2}/...
        // 다운로드할 ID가 여러 개면 자동으로 zip으로 묶여 다운로드 됩니다.
        
        let urlPath = this.allDocumentIds.join('/');
        let downloadUrl = '/sfc/servlet.shepherd/document/download/' + urlPath;
        
        // 새 창(새 탭) 띄워 다운로드 트리거
        window.open(downloadUrl, '_blank');
        
        this.showToast('성공', '파일 압축(다운로드)이 시작되었습니다.', 'success');

        // 다운로드 실행 후 자동 닫기
        this.closeModal();
    }

    // 토스트 알림 공통 함수
    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }
}
