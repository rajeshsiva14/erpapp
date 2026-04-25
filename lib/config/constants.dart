class AppConstants {
  // App info
  static const String appName = 'Garments ERP';
  static const String appNameTamil = 'ஆடை ERP';
  static const String appVersion = '1.0.0';

  // Stitching process flow (in order)
  static const List<String> stitchingProcesses = [
    'patti_heat',
    'batlock',
    'singer_patti',
    'atam_folding',
    'cuff_placement',
    'cuff_attach',
    'side_join',
    'collar_attach',
    'mel_tip',
    'slit',
    'final_stitch',
  ];

  static const Map<String, String> stitchingProcessNames = {
    'patti_heat': 'Patti Heat',
    'batlock': 'Batlock',
    'singer_patti': 'Singer Patti Stitch',
    'atam_folding': 'Atam Folding',
    'cuff_placement': 'Cuff Placement',
    'cuff_attach': 'Cuff Attach',
    'side_join': 'Side Join',
    'collar_attach': 'Collar Attach',
    'mel_tip': 'Mel Tip',
    'slit': 'Slit',
    'final_stitch': 'Final Stitch',
  };

  static const Map<String, String> stitchingProcessNamesTamil = {
    'patti_heat': 'பட்டி ஹீட்',
    'batlock': 'பேட்லாக்',
    'singer_patti': 'சிங்கர் பட்டி',
    'atam_folding': 'ஆட்டம் மடிப்பு',
    'cuff_placement': 'கஃப் வைப்பு',
    'cuff_attach': 'கஃப் இணைப்பு',
    'side_join': 'பக்க இணைப்பு',
    'collar_attach': 'காலர் இணைப்பு',
    'mel_tip': 'மேல் டிப்',
    'slit': 'ஸ்லிட்',
    'final_stitch': 'இறுதி தையல்',
  };

  // Order status
  static const String statusPlanned = 'planned';
  static const String statusProduction = 'in_production';
  static const String statusCompleted = 'completed';
  static const String statusDispatched = 'dispatched';

  // Salary types
  static const String salaryPieceRate = 'piece_rate';
  static const String salaryMonthly = 'monthly';

  // QC types
  static const String qcInline = 'inline';
  static const String qcFinal = 'final';

  // QC reject reasons
  static const List<String> qcRejectReasons = [
    'stitch_issue',
    'size_issue',
    'fabric_damage',
    'color_issue',
    'button_issue',
    'other',
  ];

  // Expense types
  static const List<String> expenseTypes = [
    'eb',
    'thread',
    'button',
    'label',
    'zip',
    'transport',
    'rent',
    'salary',
    'other',
  ];

  // User roles
  static const String roleAdmin = 'admin';
  static const String roleSupervisor = 'supervisor';
  static const String roleWorker = 'worker';

  // Bundle prefix
  static const String bundlePrefix = 'B';

  // Fabric sizes (including 2XL alias for XXL)
  static const List<String> sizes = [
    'XS',
    'S',
    'M',
    'L',
    'XL',
    'XXL',
    '2XL',
    '3XL',
    '4XL',
  ];

  // Common yarn counts
  static const List<String> yarnCounts = [
    '20s',
    '30s',
    '40s',
    '60s',
    '80s',
    '100s',
  ];
}
