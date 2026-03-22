import 'package:flutter/material.dart';

void main() {
  runApp(const SihatiIlliziApp());
}

class SihatiIlliziApp extends StatelessWidget {
  const SihatiIlliziApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
      useMaterial3: true,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'صحتي إليزي',
      theme: base.copyWith(
        scaffoldBackgroundColor: const Color(0xFFF2F7F8),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          surfaceTintColor: Colors.transparent,
          backgroundColor: Color(0xFFF2F7F8),
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFF0F766E).withValues(alpha: 0.14),
          labelTextStyle: WidgetStatePropertyAll(
            base.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            side: BorderSide(color: Color(0xFFE4EAEC)),
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final List<Appointment> _appointments = sampleAppointments;
  final List<Prescription> _prescriptions = samplePrescriptions;
  final List<MedicalVisit> _medicalVisits = sampleVisits;
  bool _pushNotifications = true;
  bool _smsNotifications = false;
  bool _highContrastMode = false;
  String _appLanguage = 'العربية';

  final List<String> _titles = const [
    'لوحة التحكم',
    'الأطباء في إليزي',
    'حجز موعد',
    'تذكير بالمواعيد',
    'الوصفات الطبية',
    'سجل الزيارات',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: IconButton(
              onPressed: _openSettings,
              tooltip: 'الإعدادات',
              icon: const Icon(Icons.settings_outlined),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEFF7F7), Color(0xFFF7FAFB), Color(0xFFF2F7F8)],
          ),
        ),
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            DashboardScreen(appointments: _appointments),
            const DoctorsScreen(),
            BookingScreen(
              appointments: _appointments,
              onCreate: (appointment) {
                setState(() {
                  _appointments.insert(0, appointment);
                });
              },
            ),
            AppointmentRemindersScreen(appointments: _appointments),
            PrescriptionsScreen(prescriptions: _prescriptions),
            MedicalHistoryScreen(visits: _medicalVisits),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.person_search), label: 'الأطباء'),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'المواعيد'),
          NavigationDestination(icon: Icon(Icons.notifications_active), label: 'التذكير'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'الوصفات'),
          NavigationDestination(icon: Icon(Icons.history), label: 'السجل'),
        ],
      ),
    );
  }

  Future<void> _openSettings() async {
    final result = await Navigator.of(context).push<SettingsState>(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          initialState: SettingsState(
            pushNotifications: _pushNotifications,
            smsNotifications: _smsNotifications,
            highContrastMode: _highContrastMode,
            appLanguage: _appLanguage,
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _pushNotifications = result.pushNotifications;
      _smsNotifications = result.smsNotifications;
      _highContrastMode = result.highContrastMode;
      _appLanguage = result.appLanguage;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الإعدادات بنجاح.')),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.appointments, super.key});

  final List<Appointment> appointments;

  @override
  Widget build(BuildContext context) {
    final upcoming = appointments.where((item) => item.status != AppointmentStatus.cancelled).length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _HeroHeader(
          title: 'مركزك الصحي الذكي',
          subtitle: 'إدارة المواعيد، التذكيرات، والوصفات بتجربة حديثة.',
          icon: Icons.health_and_safety_outlined,
        ),
        const SizedBox(height: 14),
        const _SectionTitle('ملف المريض'),
        const SizedBox(height: 10),
        const _PremiumCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFFE0F2F1),
              child: Icon(Icons.person, color: Color(0xFF0F766E)),
            ),
            title: Text('حسام وكيل'),
            subtitle: Text('بطاقة الشفاء: 1256-4589'),
            trailing: Icon(Icons.verified, color: Color(0xFF0F766E)),
          ),
        ),
        const SizedBox(height: 14),
        const _SectionTitle('ملخص سريع'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'المواعيد القادمة',
                value: '$upcoming',
                icon: Icons.calendar_today,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: _StatCard(
                label: 'العيادات النشطة',
                value: '4',
                icon: Icons.local_hospital_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const _SectionTitle('أقرب موعد'),
        const SizedBox(height: 10),
        if (appointments.isEmpty)
          const _PremiumCard(child: Text('لا توجد مواعيد حاليا.'))
        else
          _PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appointments.first.doctorName, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('${appointments.first.dayLabel} - ${appointments.first.slotLabel}'),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: () {
                    final item = appointments.first;
                    showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('تفاصيل الموعد'),
                        content: Text(
                          'الطبيب: ${item.doctorName}\n'
                          'التاريخ: ${item.dayLabel}\n'
                          'الوقت: ${item.slotLabel}\n'
                          'الموقع: ${item.location}\n'
                          'الحالة: ${item.status.label}',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('إغلاق'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('عرض التفاصيل'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedArea = 'الكل';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final filtered = sampleDoctors.where((doctor) {
      final areaMatch = _selectedArea == 'الكل' || doctor.area == _selectedArea;
      final textMatch = query.isEmpty || doctor.name.contains(query) || doctor.specialty.contains(query);
      return areaMatch && textMatch;
    }).toList();
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _PremiumCard(
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'ابحث عن طبيب أو تخصص...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final area in const ['الكل', 'إليزي', 'جانت', 'إن أمناس', 'دبداب'])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(area),
                            selected: _selectedArea == area,
                            onSelected: (_) => setState(() => _selectedArea = area),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        final doctor = filtered[index - 1];
        return _PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFE0F2F1),
                    child: Icon(Icons.medical_services_outlined, color: Color(0xFF0F766E)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(doctor.name, style: Theme.of(context).textTheme.titleMedium)),
                  _StatusBadge(text: doctor.rating, color: const Color(0xFF0F766E)),
                ],
              ),
              const SizedBox(height: 10),
              Text('التخصص: ${doctor.specialty}'),
              Text('المنطقة: ${doctor.area}'),
              Text('اللغة: ${doctor.languages}'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('جاري الاتصال على ${doctor.phone}')),
                        );
                      },
                      icon: const Icon(Icons.call_outlined),
                      label: Text(doctor.phone),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class BookingScreen extends StatefulWidget {
  const BookingScreen({required this.appointments, required this.onCreate, super.key});

  final List<Appointment> appointments;
  final ValueChanged<Appointment> onCreate;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _doctor = 'د. فاطمة بوشارب';
  String _location = 'إليزي';
  String _slot = 'الأحد - 09:00';
  String _visitType = 'فحص عادي';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  bool _booked = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionTitle('إنشاء موعد جديد'),
        const SizedBox(height: 10),
        const _PremiumCard(
          child: Text(
            'تعمل هذه النسخة بنظام منع التكرار: لا يمكن حجز نفس الطبيب في نفس التوقيت مرتين.',
          ),
        ),
        const SizedBox(height: 12),
        DropdownMenu<String>(
          width: double.infinity,
          initialSelection: _doctor,
          label: const Text('اختر الطبيب'),
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: 'د. فاطمة بوشارب', label: 'د. فاطمة بوشارب'),
            DropdownMenuEntry(value: 'د. ياسين لفقير', label: 'د. ياسين لفقير'),
            DropdownMenuEntry(value: 'د. خديجة مهري', label: 'د. خديجة مهري'),
          ],
          onSelected: (value) {
            if (value == null) return;
            setState(() {
              _doctor = value;
            });
          },
        ),
        const SizedBox(height: 12),
        DropdownMenu<String>(
          width: double.infinity,
          initialSelection: _location,
          label: const Text('اختر المنطقة'),
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: 'إليزي', label: 'إليزي'),
            DropdownMenuEntry(value: 'جانت', label: 'جانت'),
            DropdownMenuEntry(value: 'برج عمر إدريس', label: 'برج عمر إدريس'),
            DropdownMenuEntry(value: 'دبداب', label: 'دبداب'),
            DropdownMenuEntry(value: 'إن أمناس', label: 'إن أمناس'),
          ],
          onSelected: (value) {
            if (value == null) return;
            setState(() {
              _location = value;
            });
          },
        ),
        const SizedBox(height: 12),
        DropdownMenu<String>(
          width: double.infinity,
          initialSelection: _visitType,
          label: const Text('نوع الزيارة'),
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: 'فحص عادي', label: 'فحص عادي'),
            DropdownMenuEntry(value: 'مراجعة', label: 'مراجعة'),
            DropdownMenuEntry(value: 'استشارة متخصصة', label: 'استشارة متخصصة'),
          ],
          onSelected: (value) {
            if (value == null) return;
            setState(() {
              _visitType = value;
            });
          },
        ),
        const SizedBox(height: 12),
        _PremiumCard(
          child: Row(
            children: [
              const Icon(Icons.date_range),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'تاريخ الموعد: ${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}',
                ),
              ),
              TextButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    initialDate: _selectedDate,
                  );
                  if (date == null) return;
                  setState(() => _selectedDate = date);
                },
                child: const Text('تغيير'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        DropdownMenu<String>(
          width: double.infinity,
          initialSelection: _slot,
          label: const Text('المواعيد المتاحة'),
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: 'الأحد - 09:00', label: 'الأحد - 09:00'),
            DropdownMenuEntry(value: 'الإثنين - 11:30', label: 'الإثنين - 11:30'),
            DropdownMenuEntry(value: 'الثلاثاء - 14:00', label: 'الثلاثاء - 14:00'),
          ],
          onSelected: (value) {
            if (value == null) return;
            setState(() {
              _slot = value;
            });
          },
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () {
            final alreadyBooked = widget.appointments.any(
              (item) => item.doctorName == _doctor && item.slotLabel == _slot && item.dayLabel == _formatDay(_selectedDate),
            );
            if (alreadyBooked) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('هذا الموعد محجوز مسبقا، اختر توقيتا آخر.')),
              );
              return;
            }
            widget.onCreate(
              Appointment(
                doctorName: _doctor,
                dayLabel: _formatDay(_selectedDate),
                slotLabel: _slot,
                location: _location,
                status: AppointmentStatus.confirmed,
              ),
            );
            setState(() {
              _booked = true;
            });
          },
          icon: const Icon(Icons.check_circle),
          label: const Text('تأكيد الحجز'),
        ),
        const SizedBox(height: 16),
        if (_booked)
          Card(
            color: Colors.teal.withValues(alpha: 0.10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'تم تأكيد موعد $_visitType مع $_doctor في $_location يوم ${_formatDay(_selectedDate)}، التوقيت: $_slot',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );
  }

  String _formatDay(DateTime date) => '${date.year}/${date.month}/${date.day}';
}

class AppointmentRemindersScreen extends StatefulWidget {
  const AppointmentRemindersScreen({required this.appointments, super.key});

  final List<Appointment> appointments;

  @override
  State<AppointmentRemindersScreen> createState() => _AppointmentRemindersScreenState();
}

class _AppointmentRemindersScreenState extends State<AppointmentRemindersScreen> {
  bool _pushEnabled = true;
  bool _smsEnabled = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _PremiumCard(
          child: Column(
            children: [
              SwitchListTile(
                value: _pushEnabled,
                onChanged: (value) => setState(() => _pushEnabled = value),
                contentPadding: EdgeInsets.zero,
                title: const Text('إشعارات التطبيق'),
                subtitle: const Text('تنبيه قبل 24 ساعة و قبل ساعة واحدة.'),
              ),
              const Divider(),
              SwitchListTile(
                value: _smsEnabled,
                onChanged: (value) => setState(() => _smsEnabled = value),
                contentPadding: EdgeInsets.zero,
                title: const Text('رسائل SMS'),
                subtitle: const Text('تنبيه بديل في حالة ضعف الإنترنت.'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final item in widget.appointments.take(4)) ...[
          ReminderCard(
            title: 'تذكير بموعد ${item.status.label}',
            details: '${item.doctorName} - ${item.dayLabel} - ${item.slotLabel}',
            note: 'الموقع: ${item.location}',
          ),
          const SizedBox(height: 12),
        ],
        if (widget.appointments.isEmpty)
          const _PremiumCard(
            child: Text('لا توجد مواعيد لتفعيل تذكيراتها حاليا.'),
          ),
      ],
    );
  }
}

class PrescriptionsScreen extends StatelessWidget {
  const PrescriptionsScreen({required this.prescriptions, super.key});

  final List<Prescription> prescriptions;

  @override
  Widget build(BuildContext context) {
    if (prescriptions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: _PremiumCard(child: Text('لا توجد وصفات محفوظة بعد.')),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: prescriptions.length,
      itemBuilder: (context, index) {
        final item = prescriptions[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PremiumCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE0F2F1),
                child: Icon(Icons.description_outlined, color: Color(0xFF0F766E)),
              ),
              title: Text(item.title),
              subtitle: Text('الطبيب: ${item.doctorName}\nالتاريخ: ${item.date}'),
              trailing: TextButton(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 10),
                          Text('الطبيب: ${item.doctorName}'),
                          Text('التاريخ: ${item.date}'),
                          const SizedBox(height: 8),
                          const Text('هذه وصفة محفوظة محليا في النسخة الحالية.'),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('تم'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: const Text('عرض'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class MedicalHistoryScreen extends StatelessWidget {
  const MedicalHistoryScreen({required this.visits, super.key});

  final List<MedicalVisit> visits;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final visit in visits) ...[
          _PremiumCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: Icon(Icons.medical_services)),
              title: Text('${visit.date} - ${visit.department}'),
              subtitle: Text('تشخيص: ${visit.diagnosis}\nملاحظة: ${visit.note}'),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class ReminderCard extends StatelessWidget {
  const ReminderCard({
    required this.title,
    required this.details,
    required this.note,
    super.key,
  });

  final String title;
  final String details;
  final String note;

  @override
  Widget build(BuildContext context) {
    return _PremiumCard(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.alarm, size: 18, color: Color(0xFF0F766E)),
                const SizedBox(width: 6),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 6),
            Text(details),
            const SizedBox(height: 6),
            Text(note),
          ],
        ),
      ),
    );
  }
}

class _PremiumCard extends StatelessWidget {
  const _PremiumCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFFAFCFC)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3ECEE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F766E),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF0F766E),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF0F766E)),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF0EA5A4)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: Color(0x33117A72), blurRadius: 20, offset: Offset(0, 12)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white.withValues(alpha: 0.22),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
        ],
      ),
    );
  }
}

class Doctor {
  const Doctor({
    required this.name,
    required this.specialty,
    required this.area,
    required this.phone,
    required this.languages,
    required this.rating,
  });

  final String name;
  final String specialty;
  final String area;
  final String phone;
  final String languages;
  final String rating;
}

enum AppointmentStatus { pending, confirmed, completed, cancelled }

extension AppointmentStatusX on AppointmentStatus {
  String get label => switch (this) {
        AppointmentStatus.pending => 'قيد الانتظار',
        AppointmentStatus.confirmed => 'مؤكد',
        AppointmentStatus.completed => 'منتهي',
        AppointmentStatus.cancelled => 'ملغي',
      };
}

class Appointment {
  const Appointment({
    required this.doctorName,
    required this.dayLabel,
    required this.slotLabel,
    required this.location,
    required this.status,
  });

  final String doctorName;
  final String dayLabel;
  final String slotLabel;
  final String location;
  final AppointmentStatus status;
}

class Prescription {
  const Prescription({
    required this.title,
    required this.doctorName,
    required this.date,
  });
  final String title;
  final String doctorName;
  final String date;
}

class MedicalVisit {
  const MedicalVisit({
    required this.date,
    required this.department,
    required this.diagnosis,
    required this.note,
  });
  final String date;
  final String department;
  final String diagnosis;
  final String note;
}

class SettingsState {
  const SettingsState({
    required this.pushNotifications,
    required this.smsNotifications,
    required this.highContrastMode,
    required this.appLanguage,
  });

  final bool pushNotifications;
  final bool smsNotifications;
  final bool highContrastMode;
  final String appLanguage;
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({required this.initialState, super.key});

  final SettingsState initialState;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _pushNotifications;
  late bool _smsNotifications;
  late bool _highContrastMode;
  late String _appLanguage;

  @override
  void initState() {
    super.initState();
    _pushNotifications = widget.initialState.pushNotifications;
    _smsNotifications = widget.initialState.smsNotifications;
    _highContrastMode = widget.initialState.highContrastMode;
    _appLanguage = widget.initialState.appLanguage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _PremiumCard(
            child: Column(
              children: [
                SwitchListTile(
                  value: _pushNotifications,
                  onChanged: (value) => setState(() => _pushNotifications = value),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('إشعارات التطبيق'),
                ),
                const Divider(),
                SwitchListTile(
                  value: _smsNotifications,
                  onChanged: (value) => setState(() => _smsNotifications = value),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('رسائل SMS'),
                ),
                const Divider(),
                SwitchListTile(
                  value: _highContrastMode,
                  onChanged: (value) => setState(() => _highContrastMode = value),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('نمط تباين عال'),
                ),
                const SizedBox(height: 8),
                DropdownMenu<String>(
                  width: double.infinity,
                  initialSelection: _appLanguage,
                  label: const Text('لغة التطبيق'),
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(value: 'العربية', label: 'العربية'),
                    DropdownMenuEntry(value: 'Français', label: 'Français'),
                  ],
                  onSelected: (value) {
                    if (value == null) return;
                    setState(() => _appLanguage = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(
                context,
                SettingsState(
                  pushNotifications: _pushNotifications,
                  smsNotifications: _smsNotifications,
                  highContrastMode: _highContrastMode,
                  appLanguage: _appLanguage,
                ),
              );
            },
            icon: const Icon(Icons.save_outlined),
            label: const Text('حفظ التغييرات'),
          ),
        ],
      ),
    );
  }
}

const sampleDoctors = <Doctor>[
  Doctor(
    name: 'د. فاطمة بوشارب',
    specialty: 'طب عام',
    area: 'إليزي',
    phone: '029 90 12 30',
    languages: 'العربية - الفرنسية',
    rating: '4.8',
  ),
  Doctor(
    name: 'د. ياسين لفقير',
    specialty: 'أمراض الأطفال',
    area: 'جانت',
    phone: '029 91 44 09',
    languages: 'العربية - الفرنسية',
    rating: '4.6',
  ),
  Doctor(
    name: 'د. خديجة مهري',
    specialty: 'طب النساء والتوليد',
    area: 'إن أمناس',
    phone: '029 95 00 17',
    languages: 'العربية - تماشق',
    rating: '4.9',
  ),
  Doctor(
    name: 'د. عادل مزيان',
    specialty: 'أمراض القلب',
    area: 'دبداب',
    phone: '029 91 10 22',
    languages: 'العربية - الفرنسية',
    rating: '4.5',
  ),
];

const sampleAppointments = <Appointment>[
  Appointment(
    doctorName: 'د. فاطمة بوشارب',
    dayLabel: '2026/3/22',
    slotLabel: '09:00',
    location: 'إليزي',
    status: AppointmentStatus.confirmed,
  ),
  Appointment(
    doctorName: 'د. ياسين لفقير',
    dayLabel: '2026/3/25',
    slotLabel: '11:30',
    location: 'جانت',
    status: AppointmentStatus.pending,
  ),
];

const samplePrescriptions = <Prescription>[
  Prescription(title: 'مضاد التهاب الحلق', doctorName: 'د. فاطمة بوشارب', date: '2026/03/10'),
  Prescription(title: 'وصفة متابعة أطفال', doctorName: 'د. ياسين لفقير', date: '2026/02/25'),
];

const sampleVisits = <MedicalVisit>[
  MedicalVisit(
    date: '15/03/2026',
    department: 'طب عام',
    diagnosis: 'نزلة برد',
    note: 'راحة 3 أيام مع متابعة بعد أسبوع.',
  ),
  MedicalVisit(
    date: '01/03/2026',
    department: 'طب الأطفال',
    diagnosis: 'مراقبة دورية',
    note: 'مراجعة بعد شهر مع تحليل بسيط.',
  ),
];
