/// Selectable pipeline status used when mapping a stage configuration slot.
enum StageOption {
  lead,
  quotation,
  firstAct,
  secondAct,
  negotiate,
  won,
  lost;

  String get labelEn => switch (this) {
        StageOption.lead => 'Lead',
        StageOption.quotation => 'Quotation',
        StageOption.firstAct => 'First Act',
        StageOption.secondAct => 'Second Act',
        StageOption.negotiate => 'Negotiate',
        StageOption.won => 'Won',
        StageOption.lost => 'Lost',
      };

  String get labelAr => switch (this) {
        StageOption.lead => 'عميل محتمل',
        StageOption.quotation => 'عرض',
        StageOption.firstAct => 'أول تواصل',
        StageOption.secondAct => 'تواصل ثاني',
        StageOption.negotiate => 'تفاوض',
        StageOption.won => 'غلق فوز',
        StageOption.lost => 'غلق خسارة',
      };
}
