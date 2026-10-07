/// Known CRM permission codes from `GET /api/claims/crm`.
enum CrmClaimCode {
  // Leads
  leadListMain('CL1'),
  leadDashboard('CLD'),
  leadDetailsHistory('LEAD'),
  changeAssignedUser('CAU'),
  editClosedStage('CECS'),
  editOpenStage('CEOS'),
  searchDeletedLeads('CSDL'),
  editLeadContact('CEC1'),
  deleteLeadContact('CDC1'),
  closeLeadWonLost('CQ_2'),
  deleteLead('DL_3'),
  leadCountReports('CLeadC'),
  seeUnassignedLeads('SUL'),
  leadCrmMenu('LCRM'),

  // Campaigns
  campaignsList('CL2'),
  createCampaign('CM'),
  updateCampaign('UC'),
  deleteCampaign('DC2'),

  // Channels
  channelsList('ChL'),
  createChannel('CCh'),
  updateChannel('UCh'),
  deleteChannel('DCh'),

  // Pipeline Stages
  pipelineStagesList('PLSL'),
  pipelineStageForm('PLSF'),
  createPipelineStage('PLSC'),
  updatePipelineStage('PLSE'),
  deletePipelineStage('PLSD'),
  sortPipelineStages('PLSO'),

  // Delete Reasons
  deleteReasonsList('DLR_2'),
  deleteReasonForm('DLRF'),
  createDeleteReason('DLRC'),
  updateDeleteReason('DLRE'),
  deleteDeleteReason('DLRD'),

  // Tickets
  ticketsList('TL1'),
  helpDeskModule('HTM'),
  ticketCategoriesList('TCAL'),
  createTicketCategory('CTCA'),
  updateTicketCategory('UTCA'),
  deleteTicketCategory('DTCA'),
  ticketStatusesList('TSL'),
  createTicketStatus('CTS'),
  updateTicketStatus('UTS'),
  deleteTicketStatus('DTS'),

  // Feedbacks
  feedbacksList('HFB'),
  feedbackDetails('FBDetails'),
  deleteFeedback('FBDelete'),
  feedbackQuestionsList('QsLi'),
  addFeedbackQuestion('AQs'),
  editFeedbackQuestion('EQs'),
  deleteFeedbackQuestion('DQs'),
  publicFeedbackForm('CSPF_1'),

  // Quotations
  quotationAccess('Q'),
  quotationsList('QL'),
  createQuotation('QF'),
  editQuotation('QE'),
  deleteQuotation('QD'),
  editLeadQuotationLink('LQE'),
  printLeadQuotationPdf('LQPDF'),

  // Sales Orders
  editLeadSalesOrder('SOE'),

  // Menu
  marketingMenu('M2'),
  customerLeadReport('CLeadR');

  const CrmClaimCode(this.code);

  final String code;
}
