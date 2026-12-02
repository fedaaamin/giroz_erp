// Generated Dart Enum for Giroz ERP Claims & Permissions

enum GirozClaim {
  // ==================== Companies ====================
  companyForm('COF', 'Company Form'),
  companyList('COL', 'Company List'),
  companyprofile('CP_2', 'CompanyProfile'),

  // ==================== Currencies ====================
  currencyList('CL_3', 'Currency List'),
  currencyRatesVersionsList('CRVL', 'Currency Rates Versions List'),

  // ==================== Dashboards ====================
  addwedgittomaindashboard('AWMD', 'AddWedgitToMainDashboard'),
  dashboard('D_2', 'Dashboard'),
  updatedefaultmaindashboard('UDMD', 'UpdateDefaultMainDashboard'),

  // ==================== Items & Products ====================
  dischargeitemhistory('DSHH', 'DischargeItemHistory'),
  unitOfMeasureForm('UnitMeasureForm', 'Unit of Measure Form'),

  // ==================== Locations ====================
  location('L', 'Location'),
  locationform('LF', 'LocationForm'),
  locationlist('LL', 'LocationList'),

  // ==================== Notifications ====================
  managenotifications('MN', 'ManageNotifications'),
  notificationdelete('NTD', 'NotificationDelete'),
  notificationEdit('NTE', 'Notification Edit'),
  notificationform('NTF', 'NotificationForm'),
  notificationlist('NTL', 'NotificationList'),

  // ==================== Projects & Tasks ====================
  taskmanagementprojectsdashboard('TMMD', 'TaskManagementProjectsDashboard'),

  // ==================== Taxes ====================
  tax('T', 'Tax'),
  taxform('TF', 'TaxForm'),
  taxlist('TL', 'TaxList'),

  // ==================== User / Admin ====================
  canSeeHrModule('CSHR', 'Can See Hr Module'),
  exchangeRate('ER', 'Exchange Rate'),
  generalconfiguration('GC', 'GeneralConfiguration'),

  paymentmethod('PM', 'PaymentMethod'),
  paymentmethodlist('PML', 'PaymentMethodList'),
  paymentterm('PT', 'PaymentTerm'),
  paymenttermform('PTF', 'PaymentTermForm'),
  paymenttermlist('PTL', 'PaymentTermList'),
  quickaccess('QA', 'QuickAccess'),
  quickaccessform('QAF', 'QuickAccessForm'),
  quickaccesslist('QAL', 'QuickAccessList'),
  setups('S', 'Setups'),
  settings('S_2', 'Settings'),

  unitmeasure('UM', 'UnitMeasure'),
  unitmeasureform('UMF', 'UnitMeasureForm'),
  unitmeasurelist('UML', 'UnitMeasureList'),

  // ==================== Users & Roles ====================
  roles('R_3', 'Roles'),
  rolesform('RF', 'RolesForm'),
  roleslist('RL_2', 'RolesList'),
  rolespermissions('RP', 'RolesPermissions'),
  createUser('RTC', 'Create User'),
  user('U', 'User'),
  userform('UF', 'UserForm'),
  userlist('UL', 'UserList'),
  userrole('UR', 'UserRole'),

  // ==================== Exit Permits ====================
  exitpermits('EP', 'ExitPermits'),

  // ==================== Customers ====================
  customerledger('CLG', 'CustomerLedger'),

  // ==================== Projects & Tasks ====================
  seeTaskManagmentNotifications('CSTMN', 'See Task Managment Notifications'),

  // ==================== Sales Orders ====================

  // ==================== Item / Products ====================
  pricelist('PL_1', 'PriceList'),
  pricelistFrom('PLF', 'PriceList From'),
  deletePriceList('PListD', 'Delete Price List'),

  // ==================== Items & Products ====================
  approveItem('AI_2', 'Approve Item'),
  item('I_2', 'Item'),
  itemcategory('IC', 'ItemCategory'),
  itemcategoryform('ICF', 'ItemCategoryForm'),
  itemcategorylist('ICL', 'ItemCategoryList'),

  itemform('IF_3', 'ItemForm'),
  itemlist('IL', 'ItemList'),
  itemTransaction('IT_2', 'Item_Transaction'),
  productandservice('PAS', 'ProductAndService'),
  printItemsQrCode('PIQC', 'Print Items QR Code'),

  // ==================== Requisitions ====================
  requisition('R_2', 'Requisition'),
  requisitioncategory('RC', 'RequisitionCategory'),
  requisitioncategoryCreate('RCC', 'RequisitionCategory Create'),
  requisitioncategoryDelete('RCD', 'RequisitionCategory Delete'),
  requisitioncategoryEdit('RCE', 'RequisitionCategory Edit'),
  requisitioncategoryform('RCF', 'RequisitionCategoryForm'),
  requisitioncategorylist('RCL', 'RequisitionCategoryList'),
  requisitionCreatepo('RCPO', 'Requisition_CreatePO'),
  requisitionDuplicate('RD', 'Requisition_Duplicate'),
  requisitionDelete('RD_2', 'Requisition_Delete'),
  requisitionEdit('RE', 'Requisition_Edit'),
  requisitionform('RF_2', 'RequisitionForm'),
  requisitionlist('RL', 'RequisitionList'),
  requisitionPdf('RPDF', 'Requisition_PDF'),
  requisitionStatus('RS', 'Requisition_Status'),
  requisitionViewall('RVA', 'Requisition_ViewAll'),

  // ==================== Customers ====================
  customerSpecialCreditLimit('CSCL', 'Customer Special Credit Limit'),
  customerSalesReport('CSR', 'Customer_Sales_Report'),

  // ==================== Dashboards ====================
  salesDashboard('SDb', 'Sales_Dashboard'),

  // ==================== Deliveries ====================
  delivery('D_3', 'Delivery'),
  deliveryDelete('DD', 'Delivery_Delete'),
  deliveryEdit('DE', 'Delivery_Edit'),
  deliveryform('DF_2', 'DeliveryForm'),
  deliverylist('DL', 'DeliveryList'),
  deliveryListViewAction('DLVA', 'Delivery List View Action'),
  deliveryPdf('DPDF', 'Delivery_PDF'),
  deliveryStatus('DS', 'Delivery_Status'),
  updateDeliveryDate('DUD', 'Update Delivery Date'),
  deliveryViewall('DVA', 'Delivery_ViewAll'),

  // ==================== Items & Products ====================
  productSalesReport('PSR', 'Product_Sales_Report'),

  // ==================== Leads ====================
  cancelQuotation('CQ_2', 'Cancel Quotation'),

  // ==================== Quotations ====================
  confirmQuotation('CQ', 'Confirm_Quotation'),
  quotation('Q', 'Quotation'),
  quotationCreateso('QCSO', 'Quotation_CreateSO'),
  quotationDelete('QD', 'Quotation_Delete'),
  quotationEdit('QE', 'Quotation_Edit'),
  quotationform('QF', 'QuotationForm'),
  quotationlist('QL', 'QuotationList'),
  quotationOperations('QO', 'Quotation Operations'),
  quotationPdf('QPDF', 'Quotation_PDF'),
  quotationStatus('QS', 'Quotation_Status'),
  quotationViewall('QVA', 'Quotation_ViewAll'),

  // ==================== Sales ====================
  canSeeAveragePrice('CSAP', 'Can_See_Average_Price'),
  canSeeCostPrice('CSCP', 'Can_See_Cost_Price'),
  canSeeLastBuyingPrice('CSLBP', 'Can_See_Last_Buying_Price'),
  canSeePriceListPrice('CSPL', 'Can_See_Price_List_Price'),
  canSeeSectoralPrice('CSSP', 'Can_See_Sectoral_Price'),
  canSeeUnitPrice('CSUP', 'Can_See_Unit_Price'),
  sales('S_3', 'Sales'),

  // ==================== Sales Orders ====================
  cancelSalesorder('CCSO', 'Cancel SalesOrder'),
  salesorder('SO', 'SalesOrder'),
  salesorderCreatedelivery('SOCD', 'SalesOrder_CreateDelivery'),
  salesorderDelete('SOD', 'SalesOrder_Delete'),
  salesorderEdit('SOE', 'SalesOrder_Edit'),
  salesorderform('SOF', 'SalesOrderForm'),
  salesorderlist('SOL', 'SalesOrderList'),
  salesorderPdf('SOPDF', 'SalesOrder_PDF'),
  salesOrderReport('SOR1', 'Sales_Order_Report'),
  salesorderStatus('SOS', 'SalesOrder_Status'),
  salesorderViewall('SOVA', 'SalesOrder_ViewAll'),

  // ==================== Sales Returns ====================
  updateSalesReturnDate('DSRD', 'Update Sales Return Date'),
  salesreturn('SR', 'SalesReturn'),
  salesreturnDelete('SRD', 'SalesReturn_Delete'),
  salesreturnEdit('SRE', 'SalesReturn_Edit'),
  salesreturnform('SRF', 'SalesReturnForm'),
  salesreturnlist('SRL', 'SalesReturnList'),
  salesreturnPdf('SRPDF', 'SalesReturn_PDF'),
  salesreturnStatus('SRS', 'SalesReturn_Status'),
  savesalesreturnbutton('SRS_1', 'SaveSalesReturnButton'),
  salesreturnViewall('SRVA', 'SalesReturn_ViewAll'),

  // ==================== Dashboards ====================
  seeAllDashboard('SATMD', 'See All Dashboard'),

  // ==================== Projects & Tasks ====================
  taskmanagementseeallprojects('SATMP', 'TaskManagementSeeAllProjects'),
  taskmanagementmaindashboard('TMMD', 'TaskManagementMainDashboard'),
  taskmanagementprojectcreate('TMPC', 'TaskManagementProjectCreate'),
  taskmanagementprojectdelete('TMPD', 'TaskManagementProjectDelete'),
  taskmanagementprojectedit('TMPE', 'TaskManagementProjectEdit'),
  taskmanagementprojectform('TMPF', 'TaskManagementProjectForm'),
  taskmanagementprojectviewtasks('TMPTV', 'TaskManagementProjectViewTasks'),
  taskmanagementtaskstatuslist('TMS', 'TaskManagementTaskStatusList'),
  taskmanagementtaskstatuscreate('TMSC', 'TaskManagementTaskStatusCreate'),
  taskmanagementtaskstatusdelete('TMSD', 'TaskManagementTaskStatusDelete'),
  taskmanagementtaskstatusedit('TMSE', 'TaskManagementTaskStatusEdit'),
  taskmanagementtaskstatusform('TMSF', 'TaskManagementTaskStatusForm'),
  taskStatusFormDelete('TMSFD', 'Task Status Form Delete'),

  // ==================== Task Management ====================
  managment('M_2', 'Managment'),

  // ==================== Customer Contacts ====================
  customercontact('CC', 'CustomerContact'),
  customercontactform('CCF_2', 'CustomerContactForm'),
  customercontactlist('CCL', 'CustomerContactList'),
  customerContactFormAccess(
    'CustomerContactForm',
    'Customer Contact Form Access',
  ),

  // ==================== Customers ====================
  customer('C', 'Customer'),
  customercategory('CC_2', 'CustomerCategory'),
  // customercategoryCreate('CCC', 'CustomerCategory Create'),
  // customercategoryDelete('CCD', 'CustomerCategory Delete'),
  // customercategoryEdit('CCE', 'CustomerCategory Edit'),
  // customercategoryform('CCF', 'CustomerCategoryForm'),
  // customercategorylist('CCL_2', 'CustomerCategoryList'),
  customerEdit('CE', 'Customer Edit'),
  customerform('CF', 'CustomerForm'),
  customerlist('CL', 'CustomerList'),
  customerPdfExport('CPDF', 'Customer PDF Export'),

  // ==================== Deliveries ====================

  // ==================== Third Party (Customer / Vendor) ====================
  thirdparty('TP', 'ThirdParty'),

  // ==================== Vendor Contacts ====================
  vendorcontact('VC_4', 'VendorContact'),
  vendorcontactform('VCF_2', 'VendorContactForm'),
  vendorcontactlist('VCL', 'VendorContactList'),
  vendorContactFormAccess('VendorContactForm', 'Vendor Contact Form Access'),

  // ==================== Vendors ====================
  vendor('V', 'Vendor'),
  vendorcategory('VC_5', 'VendorCategory'),
  vendorcategoryCreate('VCC', 'VendorCategory Create'),
  vendorcategoryDelete('VCD', 'VendorCategory Delete'),
  vendorcategoryEdit('VCE', 'VendorCategory Edit'),
  vendorcategoryform('VCF', 'VendorCategoryForm'),
  vendorcategorylist('VCL_2', 'VendorCategoryList'),
  vendorFormAccess('VendorForm', 'Vendor Form Access'),
  vendorform('VF', 'VendorForm'),
  vendorlist('VL_3', 'VendorList'),
  vendorPerformanceReport('VPR', 'Vendor_Performance_Report'),

  // ==================== Campaigns ====================
  campaignList('CL2', 'Campaign_List'),
  createCampaign('CM', 'Create_Campaign'),
  deleteCampaign('DC2', 'Delete_Campaign'),
  marketingmenu('M2', 'MarketingMenu'),
  updateCampaign('UC', 'Update_Campaign'),

  // ==================== Channels ====================

  channelList('ChL', 'Channel_List'),

  // ==================== Delete Reasons ====================
  deleteLeadReason('DLR_2', 'Delete Lead Reason'),
  deleteLeadReasonForm('DLRF', 'Delete Lead Reason Form'),

  // ==================== Lead CRM ====================
  leadCrm('LCRM', 'Lead CRM'),

  // ==================== Leads ====================
  changeAssignedUser('CAU', 'Change_Assigned_User'),
  canDeleteLeadComment('CDC1', 'Can Delete Lead Comment'),
  canUpdateLeadComment('CEC1', 'Can Update Lead Comment'),
  canUseOutChannel('CECS', 'Can Use Out Channel'),
  canUseOtherFrom('CEOS', 'Can Use Other From'),
  customerlead('CL1', 'CustomerLead'),
  customerleaddashboard('CLD', 'CustomerLeadDashboard'),
  leadCampaignReport('CLeadC', 'Lead Campaign Report'),
  canSeeDeletedLeads('CSDL', 'Can See Deleted Leads'),
  deleteLead('DL_3', 'Delete Lead'),
  addCommentToLead('LEAD', 'Add Comment To Lead'),
  seeUnassignedLead('SUL', 'See_Unassigned_Lead'),

  // ==================== Pipeline Stages ====================
  pipelineStagesForm('PLSF', 'PipeLine Stages Form'),
  pipelineStagesList('PLSL', 'PipeLine Stages List'),
  pipelineStagesOrder('PLSO', 'PipeLine Stages Order'),

  // ==================== Quotations ====================
  editQuotationFromLeadPage('LQE', 'Edit Quotation From Lead Page'),
  createPdfQuotationFromLeadPage(
    'LQPDF',
    'Create PDF Quotation From Lead Page',
  ),

  // ==================== Attendance ====================
  attendanceImport('AI_1', 'Attendance Import'),
  attendanceReport('ATR', 'Attendance_Report'),
  editAttendancePolicies('ATTPOL_E', 'Edit Attendance Policies'),
  viewAttendancePolicies('ATTPOL_V', 'View Attendance Policies'),
  generalattendance('GA', 'GeneralAttendance'),
  userAttendanceMyat('My_AT', 'User Attendance'),
  printattendance('PA', 'PrintAttendance'),
  userAttendanceUa22('UA_22', 'User Attendance'),

  // ==================== Benefits ====================
  benefitcreate('BNC', 'BenefitCreate'),
  benefitdelete('BND', 'BenefitDelete'),
  benefitedit('BNE', 'BenefitEdit'),
  benefitform('BNF', 'BenefitForm'),
  benefitlist('BNL', 'BenefitList'),

  // ==================== Bonus & Deductions ====================
  bonuscreate('BC', 'BonusCreate'),
  bonusdelete('BD', 'BonusDelete'),
  bonusdeductionapprove('BDAP', 'BonusDeductionApprove'),
  bonusdeductionreject('BDRJ', 'BonusDeductionReject'),
  bonusdeductionrejectreasoncreate('BDRRC', 'BonusDeductionRejectReasonCreate'),
  bonusdeductionrejectreasondelete('BDRRD', 'BonusDeductionRejectReasonDelete'),
  bonusdeductionrejectreasonedit('BDRRE', 'BonusDeductionRejectReasonEdit'),
  bonusdeductionrejectreasonform('BDRRF', 'BonusDeductionRejectReasonForm'),
  bonusdeductionrejectreasonlist('BDRRL', 'BonusDeductionRejectReasonList'),
  bonusedit('BE_1', 'BonusEdit'),
  bonusform('BF_1', 'BonusForm'),
  bonuslist('BL_1', 'BonusList'),
  bonustypecreate('BTC', 'BonusTypeCreate'),
  bonustypedelete('BTD', 'BonusTypeDelete'),
  bonustypeedit('BTE', 'BonusTypeEdit'),
  bonustypeform('BTF', 'BonusTypeForm'),
  bonustypelist('BTL', 'BonusTypeList'),
  seeBonusDeductionNotifications(
    'CCBDN',
    'See Bonus & Deduction Notifications',
  ),
  deductioncreate('DC', 'DeductionCreate'),
  deductiondelete('DD_1', 'DeductionDelete'),
  deductionedit('DE_1', 'DeductionEdit'),
  deductionform('DF_1', 'DeductionForm'),
  deductionlist('DL_1', 'DeductionList'),
  deductiontypecreate('DTC', 'DeductionTypeCreate'),
  deductiontypedelete('DTD', 'DeductionTypeDelete'),
  deductiontypeedit('DTE', 'DeductionTypeEdit'),
  deductiontypeform('DTF', 'DeductionTypeForm'),
  deductiontypelist('DTL', 'DeductionTypeList'),

  // ==================== Contracts ====================
  contracttypecreate('CTC', 'ContractTypeCreate'),
  contracttypedelete('CTD', 'ContractTypeDelete'),
  contracttypeedit('CTE', 'ContractTypeEdit'),
  contracttypeform('CTF', 'ContractTypeForm'),
  contracttypelist('CTL', 'ContractTypeList'),
  viewContractPolicies('HRPOL_CON_V', 'View Contract Policies'),

  // ==================== Dashboards ====================
  hrDashboard('HRD', 'Hr_Dashboard'),

  // ==================== Departments ====================
  departmentcreate('DC_1', 'DepartmentCreate'),
  departmentdelete('DD_2', 'DepartmentDelete'),
  departmentedit('DE_2', 'DepartmentEdit'),
  departmentform('DF_3', 'DepartmentForm'),
  departmentlist('DL_2', 'DepartmentList'),

  // ==================== Documents ====================
  documentcreate('DOCC', 'DocumentCreate'),
  documentdelete('DOCD', 'DocumentDelete'),
  documentedit('DOCE', 'DocumentEdit'),
  documentform('DOCF', 'DocumentForm'),
  documentlist('DOCL', 'DocumentList'),

  // ==================== Employee Loans ====================
  employeeloanslist('ELOL', 'EmployeeLoansList'),

  // ==================== Employees ====================
  employeecreate('EC', 'EmployeeCreate'),
  employeedelete('ED', 'EmployeeDelete'),
  employeeedit('EE', 'EmployeeEdit'),
  employeeform('EF', 'EmployeeForm'),
  employeelist('EL', 'EmployeeList'),
  employeeReport('EMR', 'Employee_Report'),
  employeeterminate('ETE', 'EmployeeTerminate'),
  employeeTurnoverReport('ETR', 'Employee_Turnover_Report'),

  // ==================== General Ledger ====================
  viewLeaveBalancesLedger('LVBAL_V', 'View Leave Balances / Ledger'),

  // ==================== Holidays ====================
  holidaycreate('HC', 'HolidayCreate'),
  holidaydelete('HD', 'HolidayDelete'),
  holidayedit('HE', 'HolidayEdit'),
  holidayform('HF', 'HolidayForm'),
  holidaylist('HL', 'HolidayList'),

  // ==================== HR / Human Resources ====================
  applyDisciplinaryActions('ATTDISC_APPLY', 'Apply Disciplinary Actions'),
  contestLaelDisciplinaryActions(
    'ATTDISC_CONTEST',
    'Contest LA/EL Disciplinary Actions',
  ),
  reviewDisciplinaryContests(
    'ATTDISC_CONTEST_REVIEW',
    'Review Disciplinary Contests',
  ),
  viewDisciplinaryActions('ATTDISC_V', 'View Disciplinary Actions'),
  hrgeneralconfiguration('HRGC', 'HRGeneralConfiguration'),
  hrgeneralconfigurationupdate('HRGCU', 'HRGeneralConfigurationUpdate'),
  editProbationPolicy('HRPOL_CON_PROB_U', 'Edit Probation Policy'),
  editAnnualIncrement('HRPOL_PAY_INCR_U', 'Edit Annual Increment %'),
  kpiAttributeCreate('KPIAC', 'KPI Attribute Create'),
  kpiAttributeDelete('KPIAD', 'KPI Attribute Delete'),
  kpiAttributeEdit('KPIAE', 'KPI Attribute Edit'),
  kpiAtttributeForm('KPIAF', 'KPI Atttribute Form'),
  kpiAttributeList('KPIAL', 'KPI Attribute List'),
  kpiCycleCreate('KPICC', 'KPI Cycle Create'),
  kpiCategoryCreate('KPICC_2', 'KPI Category Create'),
  kpiCycleDelete('KPICD', 'KPI Cycle Delete'),
  kpiCategoryDelete('KPICD_2', 'KPI Category Delete'),
  kpiCycleEdit('KPICE', 'KPI Cycle Edit'),
  kpiCategoryEdit('KPICE_2', 'KPI Category Edit'),
  kpiCycleForm('KPICF', 'KPI Cycle Form'),
  kpiCategoryForm('KPICF_2', 'KPI Category Form'),
  kpiCycleList('KPICL', 'KPI Cycle List'),
  kpiCategoryList('KPICL_2', 'KPI Category List'),
  kpiScoreForm('KPISF', 'KPI Score Form'),
  kpiScoreList('KPISL', 'KPI Score List'),
  kpiTemplate('KPIT', 'KPI Template'),
  hrApproveInPlaceOfManager(
    'LVREQ_HR_OVERRIDE',
    'HR Approve In Place Of Manager',
  ),
  createLeaveTypes('LVT_C', 'Create Leave Types'),
  deleteLeaveTypes('LVT_D', 'Delete Leave Types'),
  editLeaveTypes('LVT_E', 'Edit Leave Types'),
  viewLeaveTypes('LVT_V', 'View Leave Types'),
  manualloanrepayment('MLR', 'ManualLoanRepayment'),
  organizationchart('OC', 'OrganizationChart'),
  reviewKpiScores('RKPIS', 'Review KPI Scores'),

  // ==================== Items & Products ====================
  dischargeitemcreate('DSHC', 'DischargeItemCreate'),
  dischargeitemdelete('DSHD', 'DischargeItemDelete'),
  dischargeitemedit('DSHE', 'DischargeItemEdit'),
  dischargeitemform('DSHF', 'DischargeItemForm'),
  dischargeitemlist('DSHL', 'DischargeItemList'),

  // ==================== Payroll ====================
  activepayroll('AP', 'ActivePayroll'),
  generatepayroll('GP', 'GeneratePayroll'),
  editPayrollDivisor('HRPOL_PAY_DIVISOR_U', 'Edit Payroll Divisor'),
  viewPayrollPolicies('HRPOL_PAY_V', 'View Payroll Policies'),
  payrolldelete('PD_2', 'PayrollDelete'),
  payrollform('PF_1', 'PayrollForm'),
  payrolllist('PL_2', 'PayrollList'),

  // ==================== Payslips ====================
  confirmpayslips('CP_1', 'ConfirmPayslips'),
  userPayslipMyps('My_PS', 'User Payslip'),
  payslipform('PF_2', 'PayslipForm'),
  paysliplist('PL_3', 'PayslipList'),
  payslipReport('PSR1', 'Payslip_Report'),
  seePayslipConfirmedNotifications(
    'SPCN',
    'See Payslip Confirmed Notifications',
  ),
  userPayslipUps22('UPS_22', 'User Payslip'),

  // ==================== Positions & Job Titles ====================
  changepositionssort('CPS', 'ChangePositionsSort'),
  jobtitleCreate('JTC', 'JobTitle Create'),
  jobtitleDelete('JTD', 'JobTitle Delete'),
  jobtitleEdit('JTE', 'JobTitle Edit'),
  jobtitleForm('JTf', 'JobTitle Form'),
  jobtitleList('JTL', 'JobTitle List'),
  positionscreate('PC_1', 'PositionsCreate'),
  positionsdelete('PD_1', 'PositionsDelete'),
  positionsedit('PE_1', 'PositionsEdit'),
  positionsform('PF_3', 'PositionsForm'),
  positionslist('PL_4', 'PositionsList'),

  // ==================== Reports ====================
  hrReport('HRR', 'HR_Report'),
  overtimeReport('ORR', 'Overtime_Report'),

  // ==================== Requests ====================
  approveLeaveRequest('LVREQ_APPROVE', 'Approve Leave Request'),
  createLeaveRequest('LVREQ_C', 'Create Leave Request'),
  leaveRequestForm('LVREQ_F', 'Leave Request Form'),
  leaveRequestList('LVREQ_L', 'Leave Request List'),
  rejectLeaveRequest('LVREQ_REJECT', 'Reject Leave Request'),
  userRequestMyreq('My_Req', 'User Request'),
  requestapprove('RA', 'RequestApprove'),
  requestcreate('RC_1', 'RequestCreate'),
  requestdelete('RD_1', 'RequestDelete'),
  requestedit('RE_1', 'RequestEdit'),
  requestform('RF_1', 'RequestForm'),
  requestlist('RL_1', 'RequestList'),
  requestreject('RR', 'RequestReject'),
  requestrejectreasoncreate('RRRC', 'RequestRejectReasonCreate'),
  requestrejectreasondelete('RRRD', 'RequestRejectReasonDelete'),
  requestrejectreasonedit('RRRE', 'RequestRejectReasonEdit'),
  requestrejectreasonform('RRRF', 'RequestRejectReasonForm'),
  requestrejectreasonlist('RRRL', 'RequestRejectReasonList'),
  requesttypedelete('RTD', 'RequestTypeDelete'),
  requesttypeedit('RTE', 'RequestTypeEdit'),
  requesttypeform('RTF', 'RequestTypeForm'),
  requesttypelist('RTL', 'RequestTypeList'),
  userRequestUr22('UR_22', 'User Request'),

  // ==================== Salary Taxes ====================
  generalsalarytaxcreate('GSTC', 'GeneralSalaryTaxCreate'),
  generalsalarytaxdelete('GSTD', 'GeneralSalaryTaxDelete'),
  generalsalarytaxedit('GSTE', 'GeneralSalaryTaxEdit'),
  generalsalarytaxform('GSTF', 'GeneralSalaryTaxForm'),
  generalsalarytaxlist('GSTL', 'GeneralSalaryTaxList'),
  generalsalarytaxsortorder('GSTSO', 'GeneralSalaryTaxSortOrder'),
  salarytaxdetails('STD', 'SalaryTaxDetails'),
  salarytaxlist('STL', 'SalaryTaxList'),
  taxMonthlyReport('TMR', 'Tax Monthly Report'),
  taxOverviewDetailedReport('TODR', 'Tax Overview Detailed Report'),
  taxOverviewReport('TOR', 'Tax Overview Report'),
  taxTotalReport('TTR', 'Tax Total Report'),

  // ==================== Shifts ====================
  shiftcreate('SC', 'ShiftCreate'),
  shiftdelete('SD', 'ShiftDelete'),
  shiftedit('SE', 'ShiftEdit'),
  shiftform('SF_1', 'ShiftForm'),
  shiftlist('SL', 'ShiftList'),

  // ==================== Items & Products ====================
  allocatedItemsList('AIL', 'Allocated Items List'),

  // ==================== Tracker ====================
  trackerModule('TRK', 'Tracker Module'),

  // Fallback
  unknown('', 'Unknown Claim');

  final String value;
  final String label;

  const GirozClaim(this.value, this.label);

  static final Map<String, GirozClaim> _valueMap = {
    for (final claim in GirozClaim.values) claim.value.toLowerCase(): claim,
  };

  static GirozClaim fromValue(String? value) {
    if (value == null || value.trim().isEmpty) return GirozClaim.unknown;
    return _valueMap[value.trim().toLowerCase()] ?? GirozClaim.unknown;
  }
}

extension GirozClaimListX on List<String> {
  bool hasClaim(GirozClaim claim) {
    if (claim == GirozClaim.unknown) return false;
    final search = claim.value.toLowerCase();
    return any((c) => c.toLowerCase() == search);
  }

  bool hasAnyClaim(List<GirozClaim> claims) {
    final requiredValues = claims
        .where((c) => c != GirozClaim.unknown)
        .map((c) => c.value.toLowerCase())
        .toSet();
    return any((c) => requiredValues.contains(c.toLowerCase()));
  }

  bool hasAllClaims(List<GirozClaim> claims) {
    final userValues = map((c) => c.toLowerCase()).toSet();
    return claims
        .where((c) => c != GirozClaim.unknown)
        .every((c) => userValues.contains(c.value.toLowerCase()));
  }
}
