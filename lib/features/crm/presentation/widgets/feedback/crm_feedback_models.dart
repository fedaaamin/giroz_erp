/// UI-only feedback mock for CRM feedback catalog.
class CrmFeedbackItem {
  const CrmFeedbackItem(this.id, this.title, this.body, this.rating);

  final String id;
  final String title;
  final String body;
  final int rating;
}

class CrmFeedbackDraft {
  const CrmFeedbackDraft(this.title, this.body);

  final String title;
  final String body;
}
