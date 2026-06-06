class SampleData {
  const SampleData._();

  static final stats = {
    'children': {'total': 124, 'active': 118},
    'attendance': {'todayPresent': 86, 'todayAbsent': 7, 'attendanceRate': 92},
    'finance': {'monthlyRevenue': 84200, 'monthlyExpense': 36750},
    'subscriptions': {'expiringSoon': 18},
  };

  static final children = [
    {
      'name': 'ليان محمد',
      'section': {'name': 'التمهيدي'},
      'status': 'ACTIVE',
      'guardianPhone': '0500000000',
    },
    {
      'name': 'عمر خالد',
      'section': {'name': 'الحضانة'},
      'status': 'ACTIVE',
      'guardianPhone': '0501111111',
    },
    {
      'name': 'جود أحمد',
      'section': {'name': 'البراعم'},
      'status': 'ACTIVE',
      'guardianPhone': '0502222222',
    },
  ];

  static final sections = [
    {
      'name': 'فصل التمهيدي',
      'childrenCount': 32,
      'capacity': 36,
      'teacher': {'name': 'أ. سارة'},
    },
    {
      'name': 'فصل الحضانة',
      'childrenCount': 28,
      'capacity': 32,
      'teacher': {'name': 'أ. منى'},
    },
    {
      'name': 'فصل البراعم',
      'childrenCount': 24,
      'capacity': 30,
      'teacher': {'name': 'أ. ريم'},
    },
  ];

  static final employees = [
    {
      'name': 'سارة علي',
      'jobTitle': 'معلمة',
      'status': 'ACTIVE',
      'salary': 4500,
    },
    {
      'name': 'منى حسن',
      'jobTitle': 'مشرفة',
      'status': 'ACTIVE',
      'salary': 5200,
    },
    {
      'name': 'ريم فهد',
      'jobTitle': 'إدارة مالية',
      'status': 'ACTIVE',
      'salary': 4800,
    },
  ];

  static final transactions = [
    {
      'title': 'اشتراك ليان',
      'type': 'INCOME',
      'amount': 1200,
      'date': '2026-05-15',
    },
    {
      'title': 'مستلزمات فصل',
      'type': 'EXPENSE',
      'amount': 430,
      'date': '2026-05-14',
    },
    {
      'title': 'اشتراك عمر',
      'type': 'INCOME',
      'amount': 1200,
      'date': '2026-05-13',
    },
  ];

  static final subscriptions = [
    {
      'child': {'name': 'ليان محمد'},
      'type': 'MONTHLY',
      'status': 'ACTIVE',
      'endDate': '2026-05-22',
      'totalAmount': 1200,
    },
    {
      'child': {'name': 'عمر خالد'},
      'type': 'MONTHLY',
      'status': 'EXPIRING',
      'endDate': '2026-05-18',
      'totalAmount': 1200,
    },
    {
      'child': {'name': 'جود أحمد'},
      'type': 'TERM',
      'status': 'ACTIVE',
      'endDate': '2026-06-10',
      'totalAmount': 3200,
    },
  ];
}
