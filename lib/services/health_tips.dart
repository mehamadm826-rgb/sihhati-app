class HealthTip {
  final String title;
  final String body;
  final String category;

  const HealthTip({
    required this.title,
    required this.body,
    required this.category,
  });
}

class HealthTips {
  HealthTips._();

  static const List<HealthTip> all = [
    HealthTip(
      title: 'ابدأ يومك بكوب ماء',
      body:
          'شرب كوب ماء بعد الاستيقاظ مباشرة ينشط الدورة الدموية ويساعد جسمك على تعويض السوائل المفقودة أثناء النوم.',
      category: 'الماء',
    ),
    HealthTip(
      title: 'قاعدة الـ 30 دقيقة قبل النوم',
      body:
          'ابتعد عن شاشة الهاتف قبل النوم بـ 30 دقيقة على الأقل، فالضوء الأزرق يؤخر إفراز هرمون الميلاتونين المسؤول عن النوم العميق.',
      category: 'النوم',
    ),
    HealthTip(
      title: 'التزم بتوقيت الدواء بدقة',
      body:
          'تناول أدويتك في نفس الوقت يومياً يحافظ على ثبات مفعولها في الجسم ويزيد من فعالية العلاج.',
      category: 'الأدوية',
    ),
    HealthTip(
      title: 'وزّع شرب الماء على اليوم',
      body:
          'لا تنتظر الشعور بالعطش! شرب كميات صغيرة بانتظام كل ساعتين أفضل للامتصاص من شرب كمية كبيرة دفعة واحدة.',
      category: 'الماء',
    ),
    HealthTip(
      title: 'دورات النوم الـ 90 دقيقة',
      body:
          'الاستيقاظ في نهاية دورة نوم كاملة (7 ساعات ونصف أو 9 ساعات) يجعلك تستيقظ بنشاط أكبر ودون شعور بالخمول.',
      category: 'النوم',
    ),
    HealthTip(
      title: 'لا تتوقف عن الدواء دون استشارة',
      body:
          'حتى لو شعرت بتحسن سريع، أكمل الجرعة الموصوفة من الطبيب أو الصيدلي، خصوصاً مع المضادات الحيوية.',
      category: 'الأدوية',
    ),
    HealthTip(
      title: 'تجنب الكافيين مساءً',
      body:
          'حاول إيقاف القهوة والشاي المنبه قبل موعد النوم بـ 6 ساعات على الأقل لتحصل على نوم هادئ ومتواصل.',
      category: 'النوم',
    ),
    HealthTip(
      title: 'الماء مع كل وجبة دواء',
      body:
          'استعمل الماء العادي عند بلع الأقراص والكبسولات، وتجنب الشاي أو العصائر لأنها قد تؤثر على امتصاص بعض الأدوية.',
      category: 'الأدوية',
    ),
  ];

  static HealthTip tipForDay(DateTime date) {
    final index = date.difference(DateTime(2026, 1, 1)).inDays.abs() % all.length;
    return all[index];
  }
}
