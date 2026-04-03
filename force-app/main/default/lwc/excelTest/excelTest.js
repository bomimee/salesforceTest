/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-14-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-15-2024   geonsang.park@sobetec.com   Initial Version
**/
import { LightningElement, api } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import XLSX from '@salesforce/resourceUrl/ExcelJSTest';
import getData from '@salesforce/apex/ExcelJSController.getObjectData';
import getCampaignData from '@salesforce/apex/ExcelJSController.getCampaignData';

export default class ExcelTest extends LightningElement {

    mediaTypeList;
    mediaList;
    mediaVendorList;
    ACList;
    MCList;
    subtypeList;
    campaignData;
    @api recordId;
    @api isEditUnabled;
    


    connectedCallback() {
      let that = this;
      loadScript(this, XLSX+'/unpkg/exceljs.min.js').then(() => {
        console.log('success');
        // new Promise((resolve, reject) => {
        //   const filename = 'H.xlsx';
        //   let workbook = that.createAndFillWorkbook();
        //   //workbook.commit();
        //   workbook.xlsx.writeBuffer(filename).then((data) => {
        //     const blob = new Blob([data], { type: 'application/octet-stream' });
        //     // 다운로드 링크 생성
        //     const url = window.URL.createObjectURL(blob);
        //     const link = document.createElement('a');
        //     link.href = url;
        //     link.setAttribute('download', filename);
        //     document.body.appendChild(link);
        //     link.click();
        //     // 정리
        //     setTimeout(() => {
        //         document.body.removeChild(link);
        //         window.URL.revokeObjectURL(url);
        //     }, 0);
        //   })
        // })
      })
      
    }
    
    createAndFillWorkbook() {
      let workbook = new ExcelJS.Workbook();
      let sheet = workbook.addWorksheet('Media Plan', {properties:{tabColor:{argb:'FFC0000'}}});
      // 컬럼 설정 
      sheet.columns = [                        
        { header: 'Media Type ID', key: 'mediaTypeId', width: 30,hidden:'hidden'},
        { header: 'Media Subtype ID', key: 'mediaSubtypeId', width: 30,hidden:'hidden'},
        { header: 'Media ID', key: 'mediaId', width: 30,hidden:'hidden'},
        { header: 'Media Vendor Mapping ID', key: 'mediaVendorId', width: 30,hidden:'hidden'},
        { header: 'Vendor ID', key: 'vendorId', width: 30,hidden:'hidden'},
        { header: 'Media Type', key: 'mediaType', width: 30 },
        { header: 'Media Subtype', key: 'mediaSubtype', width: 30 },
        { header: 'Media', key: 'media', width: 30 },        
        { header: 'Vendor', key: 'vendor', width: 30 },        
        { header: 'Start Date', key: 'startDate', width: 20, style:{numFmt: 'YYYY-MM-DD'}},
        { header: 'End Date', key: 'endDate', width: 20, style:{numFmt: 'YYYY-MM-DD'}},
        { header: 'Digital Media Name', key: 'digiMediaName', width: 30 },
        { header: 'Media Product', key: 'mediaProduct', width: 30 },        
        { header: 'Digital Channel', key: 'digiChannel', width: 30 },
        { header: 'Position', key: 'position', width: 30 },
        { header: 'Material Form', key: 'material', width: 30 },
        { header: 'Quantity', key: 'quantity', width: 30 },
        { header: 'Category', key: 'category', width: 30 },
        { header: 'Gross Cost', key: 'grossCost', width: 30, style:{numFmt: '#,##0'}},
        { header: 'MC %', key: 'mc', width: 30 },
        { header: 'Media Comm Refundable', key: 'Refundable', width: 30,style:{numFmt: '#,##0'}, hidden:'hidden' },
        { header: 'MC Amount', key: 'mcAmount', width: 30,style:{numFmt: '#,##0'} },
        { header: 'Media Net', key: 'mediaCost', width: 30,style:{numFmt: '#,##0'} },
        { header: 'AC Type', key: 'acType', width: 30 },
        { header: 'AC %', key: 'ac', width: 30 },
        { header: 'AC Amount', key: 'acAmount', width: 30,style:{numFmt: '#,##0'} },
        { header: 'Client Cost', key: 'clientCost', width: 30,style:{numFmt: '#,##0'} },
        { header: 'Media Plan Remark', key: 'mediaPlanRemark', width: 30 },
        { header: 'Row Order', key: 'rowOrder', width: 10,style:{numFmt: '#,##0.00'} },
      ];
      
      // 컬럼 위에 캠페인 데이터 넣어야 하기때문에 row위치 변경
      sheet.spliceRows(1,0,[],[],[],[],[],[]);
      // sheet.spliceColumns(1,0,[],[],[],[],[]);

      // 캠페인 데이터 삽입 - null 값은 옆으로 헤더 밀기 위하여 입력
      sheet.getRow(1).values = [null,null,null,null,null,'Campaign Name','Client','Product','Start Date','End Date','Agency'];
      sheet.getCell('F1').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('G1').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('H1').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('I1').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('J1').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('K1').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('F2').value = this.campaignData.Name;      
      sheet.getCell('G2').value = this.campaignData.Client__r.Name;
      sheet.getCell('H2').value = this.campaignData.Product__r.Name;
      sheet.getCell('I2').value = this.campaignData.StartDate__c;
      sheet.getCell('J2').value = this.campaignData.EndDate__c;
      sheet.getCell('K2').value = this.campaignData.Agency__c;
      sheet.getRow(3).values = [null,null,null,null,null,'Budget','Client Total Cost','Balance (Client Total Cost)','Currency','Exchange Rate Won','Exchanged CTC (on Net)'];
      sheet.getCell('F3').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('G3').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('H3').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('I3').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('J3').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('K3').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      if(this.campaignData.CampaignBudget__c != null || this.campaignData.CampaignBudget__c != undefined ){
        sheet.getCell('F4').value = this.campaignData.CampaignBudget__c;  
      }else{
        sheet.getCell('F4').value = 0;  
      }
      sheet.getCell('F4').style = {numFmt:'#,##0'};
      sheet.getCell('G4').value = this.campaignData.CTC__c;
      sheet.getCell('G4').style = {numFmt:'#,##0'};
      if(this.campaignData.Balance__c != null || this.campaignData.Balance__c != undefined){
        sheet.getCell('H4').value = this.campaignData.Balance__c;  
      }else{
        sheet.getCell('H4').value = 0;
      }
      sheet.getCell('H4').style = {numFmt:'#,##0'};
      sheet.getCell('I4').value = this.campaignData.Currency__r.Name;
      if(this.campaignData.ForeignCurrencyRate__c != null || this.campaignData.ForeignCurrencyRate__c != undefined){
        sheet.getCell('J4').value = this.campaignData.ForeignCurrencyRate__c;
        sheet.getCell('J4').style = {numFmt: '#,##0.000000'};
      }else{
        sheet.getCell('J4').value = 0;
        sheet.getCell('J4').style = {numFmt: '#,##0.000000'};
      }
      // let exRate = (100000000.0/foreignCurrencyRate) / 100000000.0;
      sheet.getCell('K4').value = {
        formula: ["=IFERROR($G$4 * (100000000.0/$J$4)/100000000.0,)"]
      }
      sheet.getCell('K4').style = {numFmt:'#,##0.00'};
      sheet.getCell('A1').value = '_';

      //틀고정
      sheet.views = [
        {state : 'frozen', xSplit:5, ySplit:7}
      ];
      // 필수값 메모
      sheet.getCell('F7').note = {
        texts: [
          { text: '필수값 입니다. 반드시 입력하여야 합니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      sheet.getCell('G7').note = {
        texts: [
          { text: '필수값 입니다. 반드시 입력하여야 합니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      sheet.getCell('H7').note = {
        texts: [
          { text: '필수값 입니다. 반드시 입력하여야 합니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      sheet.getCell('I7').note = {
        texts: [
          { text: '필수값 입니다. 반드시 입력하여야 합니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      sheet.getCell('J7').note = {
        texts: [
          { text: '필수값 입니다. 반드시 입력하여야 합니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      sheet.getCell('K7').note = {
        texts: [
          { text: '필수값 입니다. 반드시 입력하여야 합니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      // digital IO 메모 Digital Media Name
      sheet.getCell('L7').note = {
        texts: [
          { text: 'Media Type의 종류가 Digital 이면서, Name에 Digital이 들어간 경우 Media Plan에 표시됩니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      // digital IO 메모 Digital Media Channel
      sheet.getCell('N7').note = {
        texts: [
          { text: 'Media Type의 종류가 Digital 이면서, Name에 Digital이 들어간 경우 Media Plan에 표시됩니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      // Traditional IO 메모 Position
      sheet.getCell('O7').note = {
        texts: [
          { text: 'Media Type이 Magazine, Newspaper인 경우 Media Plan에 표시됩니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      // Traditional IO 메모 Material Form
      sheet.getCell('P7').note = {
        texts: [
          { text: 'Media Type이 Cable TV, Magazine, Newspaper, Outdoor인 경우 Media Plan에 표시됩니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      // Traditional IO 메모 Quantity
      sheet.getCell('Q7').note = {
        texts: [
          { text: 'Media Type이 Outdoor인 경우 Media Plan에 표시됩니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      // Traditional IO 메모 Category
      sheet.getCell('R7').note = {
        texts: [
          { text: 'Media Type이 Cable TV, Magazine, Newspaper, Outdoor인 경우 Media Plan에 표시됩니다.', font: { size: 8 } }
        ],
        margins: { insetmode: 'auto', inset: [0.25, 0.25, 0.25, 0.25] },
        protection: { locked: true, lockText: true }
      };
      
      // 가져온 마스터 데이터를 담을 시트 추가
      let mediaTypeSheet = workbook.addWorksheet('Media Type', {properties:{tabColor:{argb:'#9fc5e8'}}});
      let mediaSheet = workbook.addWorksheet('Media', {properties:{tabColor:{argb:'#9fc5e8'}}});
      let mediaVendorSheet = workbook.addWorksheet('Media Vendor', {properties:{tabColor:{argb:'#9fc5e8'}}});
      let ACSheet = workbook.addWorksheet('Agency Commission', {properties:{tabColor:{argb:'#9fc5e8'}}});
      let MCSheet = workbook.addWorksheet('Media Commission', {properties:{tabColor:{argb:'#9fc5e8'}}});
      let subtypeSheet = workbook.addWorksheet('Media Subtype', {properties:{tabColor:{argb:'#9fc5e8'}}});
      // 시트 숨김처리
      mediaTypeSheet.state = 'hidden';
      mediaSheet.state = 'hidden';
      mediaVendorSheet.state = 'hidden';
      ACSheet.state = 'hidden';
      MCSheet.state = 'hidden';
      subtypeSheet.state = 'hidden';
      
      // 마스터 데이터 시트의 컬럼 설정
      mediaTypeSheet.columns = [        
        { header: 'Name', key: 'name', width: 20 },
        { header: 'Id', key: 'id', width: 20 }
      ];
      mediaSheet.columns = [        
        { header: 'MediaTypeCode', key: 'MediaTypeCode', width: 20 },
        { header: 'Name', key: 'name', width: 20 },
        { header: 'Id', key: 'id', width: 20 }
      ];
      mediaVendorSheet.columns = [        
        { header: 'Media', key: 'Media', width: 20 },
        { header: 'Name', key: 'name', width: 20 },
        { header: 'MediaAndName', key: 'mediaAndname', width: 20 },
        { header: 'Id', key: 'id', width: 20 },
        { header: 'Vendor Id', key: 'vendorid', width: 20 }
      ];
      ACSheet.columns = [        
        { header: 'MediaType', key: 'MediaType', width: 20 },
        { header: 'Name', key: 'name', width: 20 },
        { header: 'Id', key: 'id', width: 20 },
        { header: 'Rate', key: 'rate', width: 20 },
      ];
      MCSheet.columns = [
        { header: 'Media', key: 'Media', width: 20 },
        { header: 'Id', key: 'id', width: 20 },
        { header: 'Name', key: 'name', width: 20 },
        { header: 'Rate', key: 'rate', width: 20 },
      ];
      subtypeSheet.columns = [
        { header: 'MediaType', key:'mediaType', width:20},
        { header: 'Name', key: 'name', width: 20 },
        { header: 'MediaTypeAndName', key: 'MediaTypeAndName', width: 20 },
        { header: 'Id', key: 'id', width: 20 },
        { header: 'MDFMediaType', key:'mdfMediaType', width:20},
      ]
      //마스터 데이터를 반복해서 시트에 채움
      for(let obj of this.mediaTypeList){
        mediaTypeSheet.addRow({id:obj.Id, name:obj.Name});
      }      
      for(let obj of this.mediaList){
        mediaSheet.addRow({id:obj.Id, name:obj.Name, MediaTypeCode:obj.Media_Type_Code__c});
      }      
      for(let obj of this.mediaVendorList){
        let MediaAndName = obj.Media__c + '_' + obj.Name;
        mediaVendorSheet.addRow({id:obj.Id, name:obj.Name, mediaAndname:MediaAndName, Media:obj.Media__c, vendorid:obj.MediaVendor__c});
      }      
      for(let obj of this.ACList){
        ACSheet.addRow({id:obj.Id, name:obj.Name, rate:obj.Rate__c, MediaType:obj.MediaType__c});
      }      
      for(let obj of this.MCList){
        MCSheet.addRow({id:obj.Id, name:obj.Name, Media:obj.Media__c, rate:obj.Rate__c});
      }
      for(let obj of this.subtypeList){
        let MediaTypeAndName = obj.MediaType__c + '_' + obj.Name;
        subtypeSheet.addRow({mediaType:obj.MediaType__c, id:obj.Id, name:obj.Name,MediaTypeAndName:MediaTypeAndName,mdfMediaType:obj.MDFMediaType__c});
      }
      
      // 셀병합으로 경고문구 작성
      sheet.mergeCells('F6:I6');
      sheet.getCell('F6').value = {
        richText: [{ text:'※ 함수적용을 위하여 8행을 전체 복사하여 8행아래로 붙여넣어 사용하세요. ※ MediaType 변경 시 Subtype, Media, Vendor도 다시 선택하여야 합니다.', font:{size:10,color:{argb:'A52A2A'}}}]
      };

      // 필수값필드 바탕 채우기
      sheet.getCell('F7').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('G7').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('H7').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('I7').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('J7').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      sheet.getCell('K7').fill = {
        type: 'pattern',
        pattern: 'solid',
        fgColor: { argb: 'FFFACD' } // 회색 (ARGB 코드)
      };
      // MediaType 시트값을 유효성검사 리스트로 표시
      sheet.getCell('F8').dataValidation = {
        type: 'list',
        allowBlank: true,
        formulae: ["'Media Type'!$A$2:$A$26"]
      };    
      // 선택된 MediaType값을 통해서 MediaType의 Id가져오기
      sheet.getCell('A8').value = {        
        formula: ["=IFERROR(VLOOKUP($F8,'Media Type'!$A:$B,2,FALSE),)"]
      };
      // 가져온 MediaType의 Id를 기준으로 Media Subtype에서 해당하는 값을 가지고 있는 Subtype만 유효성 검사리스트로 만듬
      sheet.getCell('G8').dataValidation = {
        type: 'list',
        allowBlank: true,
        formulae: ["OFFSET('Media Subtype'!$B$2,MATCH($A8,'Media Subtype'!$A$2:$A$200,0)-1,0,COUNTIF('Media Subtype'!$A$2:$A$200,$A8),1)"]
      };
      
      // Media Subtype ID를 가져오기위해서 다중조건Vlookup사용, MediaTypeId_MediaSubtypeName 으로 만들어서 조건찾아옴(Subtype Sheet에 추가해서 검색가능하게 처리)      
      sheet.getCell('B8').value = {        
        formula: ["=IFERROR(VLOOKUP($A8&$A$1&$G8,'Media Subtype'!$C$2:$D$200,2,FALSE),)"]
      };
      // 가져온 MediaType의 Id를 기준으로 Media에서 해당하는 값을 가지고 있는 Media만 유효성 검사리스트로 만듬
      sheet.getCell('H8').dataValidation = {
        type: 'list',
        allowBlank: true,
        formulae: ["OFFSET(Media!$B$2,MATCH($A8,Media!$A$2:$A$1211,0)-1,0,COUNTIF(Media!$A$2:$A$1211,$A8),1)"]
      };
      
      // Media Id - Media Name을 기준으로 찾아옴
      sheet.getCell('C8').value = {        
        formula: ["=IFERROR(VLOOKUP($H8,'Media'!$B:$C,2,FALSE),)"]
      };
      // Vendor List타입 유효성검사 - Media Id 를 기준으로 찾아옴
      sheet.getCell('I8').dataValidation = {
        type: 'list',
        allowBlank: true,
        formulae: ["OFFSET('Media Vendor'!$B$2,MATCH($C8,'Media Vendor'!$A$2:$A$2211,0)-1,0,COUNTIF('Media Vendor'!$A$2:$A$2211,$C8),1)"]
      };
      
      // MediaVendorMapping Id - Media Id + Vendor Name
      sheet.getCell('D8').value = {        
        formula: ["=IFERROR(VLOOKUP($C8&$A$1&$I8,'Media Vendor'!$C:$E,2,FALSE),)"]
      };
      // Vendor Id Media Id + Vendor Name
      sheet.getCell('E8').value = {        
        formula: ["=IFERROR(VLOOKUP($C8&$A$1&$I8,'Media Vendor'!$C:$E,3,FALSE),)"]
      };
      // MC % MediaType Id를 기준으로 찾아옴
      sheet.getCell('T8').value = {        
        formula: ["=IFERROR(VLOOKUP($C8,'Media Commission'!$A:$D,4,FALSE),)"]
      };
      // AC Type Client의 TradingType
      sheet.getCell('B1').value = 'On Gross';
      sheet.getCell('B2').value = 'On Net';
      // sheet.getCell('V8').value = this.campaignData.Client__r.TradingType__c == 'Gross' ? 'On Gross' : 'On Net';
      sheet.getCell('X8').dataValidation = {
        type: 'list',
        allowBlank: true,
        formulae:['$B$1:$B$2']
      };
      // AC % Client Id 기준으로 AC Sheet가 생성됨 없으면 계속 0
      sheet.getCell('Y8').value = {        
        formula: ["=IFERROR(VLOOKUP($F8,'Agency Commission'!$A:$D,4,FALSE),)"]
      };
      // Media Comm Refundable 수기 입력
      sheet.getCell('U8').value = 0;
      // Media Comm Refundable 수기 입력
      sheet.getCell('V8').value = 0;
      // MediaNet 계산식 Gross Cost - (Gross Cost * MC)/100
      sheet.getCell('W8').value = {        
        formula: ["=IFERROR(IF(T8>0,ROUND(S8-((S8*T8)/100),0),ROUND(S8-V8,0)),)"]
      };
      // AC Amount 계산식 (Gross Cost * AC) /100
      sheet.getCell('Z8').value = {        
        formula: ["=IFERROR(IF(X8=\"On Net\",ROUND((W8*Y8)/100,0),ROUND((S8*Y8)/100,0)),)"]
      };
      // Client Cost(CTC) 계산식 Gross Cost + AC Amount + Media Comm Refundable
      sheet.getCell('AA8').value = {        
        formula: ["=IFERROR(S8+Z8+U8,)"]
      };

      return workbook;
      
    }

    handleClick(event) {
      getData({objectName:'MediaType',recordId:this.recordId,recordList:null})
      .then(result => {
        this.mediaTypeList = result;
        console.log('mediaTypeList::: ',this.mediaTypeList);        
        getData({objectName:'Media',recordId:this.recordId,recordList:this.mediaTypeList})
        .then(result => {
          this.mediaList = result;
          console.log('mediaList::: ',this.mediaList);
          getData({objectName:'MediaVendor',recordId:this.recordId,recordList:this.mediaList})
          .then(result => {
            this.mediaVendorList = result;
            console.log('mediaVendorList::: ',this.mediaVendorList);
            getData({objectName:'AgencyCommission',recordId:this.recordId,recordList:null})
            .then(result => {
              this.ACList = result;
              console.log('ACList::: ',this.ACList);
              getData({objectName:'MediaCommission',recordId:this.recordId,recordList:null})
              .then(result => {
                this.MCList = result;
                console.log('MCList::: ',this.MCList);
                getData({objectName:'Subtype',recordId:this.recordId,recordList:this.mediaTypeList})
                .then(result => {
                  this.subtypeList = result;
                  console.log('subtypeList::: ',this.subtypeList);
                  getCampaignData({recordId:this.recordId})
                  .then(result => {
                    this.campaignData = result;
                    console.log('campaignData::: ',this.campaignData);
                    this.createWorkbook();
                  })
                })
              })
            })
          })
        })      
      })
      

    }

    createWorkbook(){
      let that = this;
      console.log('handleClick');

      
        const filename = this.campaignData.Name + ' Template.xlsx';
        let workbook = that.createAndFillWorkbook();
        //workbook.commit();
        workbook.xlsx.writeBuffer(filename).then((data) => {
          const blob = new Blob([data], { type: 'application/octet-stream' });
          // 다운로드 링크 생성
          const url = window.URL.createObjectURL(blob);
          const link = document.createElement('a');
          link.href = url;
          link.setAttribute('download', filename);
          document.body.appendChild(link);
          link.click();
          // 정리
          setTimeout(() => {
              document.body.removeChild(link);
              window.URL.revokeObjectURL(url);
          }, 0);
        })
    }
    
      
}