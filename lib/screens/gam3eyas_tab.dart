import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models/models.dart';
import '../invoice_helper.dart';
import 'gam3eya_detail_screen.dart';

const cover = Color(0xFF12332A);
const gold = Color(0xFFC9962C);
const _paper = Color(0xFFFBF7EC);
const _paper2 = Color(0xFFF2ECDA);
const _line = Color(0xFFD8CFB0);
const _turnBlue = Color(0xFF3B54C9);
const _turnLight = Color(0xFFE3E9FA);

class Gam3eyasTab extends StatefulWidget {
  final Section section;
  const Gam3eyasTab({super.key, required this.section});
  @override
  State<Gam3eyasTab> createState() => _Gam3eyasTabState();
}

class _Gam3eyasTabState extends State<Gam3eyasTab> {
  List<Gam3eya> _all = [];
  String? _error;
  bool _loading = true;

  List<Gam3eya> get _items {
    final items = _all.where((g) => g.sectionId == widget.section.id).toList();
    items.sort((a, b) {
      final byOrder = a.sortOrder.compareTo(b.sortOrder);
      return byOrder != 0 ? byOrder : a.id.compareTo(b.id);
    });
    return items;
  }

  int _nextSortOrder() {
    final values = _items.map((g) => g.sortOrder).toList();
    return (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b)) + 1;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant Gam3eyasTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section.id != widget.section.id) _load();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService.getGam3eyas();
      if (mounted) setState(() { _all = list; _error = null; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  String _intervalLabel(int interval) {
    switch (interval) {
      case 0: return 'أسبوعي';
      case 3: return 'كل 3 شهور';
      case 6: return 'كل 6 شهور';
      default: return 'شهري';
    }
  }

  Future<void> _openAddForm() async {
    final nameCtrl = TextEditingController();
    final monthsCtrl = TextEditingController(text: '12');
    final amountCtrl = TextEditingController();
    final sortCtrl = TextEditingController(text: _nextSortOrder().toString());
    DateTime? startDate;
    String currency = 'EGP';
    int intervalMonths = 1;
    final selectedTurns = <int>{};
    String? error;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _paper,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) {
          final months = int.tryParse(monthsCtrl.text) ?? 0;
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, top: 20, left: 20, right: 20),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('إضافة ${widget.section.name} جديد', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cover), textAlign: TextAlign.right),
                const SizedBox(height: 14),
                TextField(controller: nameCtrl, textAlign: TextAlign.right, decoration: const InputDecoration(labelText: 'اسم الجمعية', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: monthsCtrl, textAlign: TextAlign.right, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'عدد الأقساط', border: OutlineInputBorder()), onChanged: (_) => setSt(() {})),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(value: intervalMonths, decoration: const InputDecoration(labelText: 'دورية القسط', border: OutlineInputBorder()), items: const [DropdownMenuItem(value: 0, child: Text('أسبوعي (كل 7 أيام)')), DropdownMenuItem(value: 1, child: Text('شهري')), DropdownMenuItem(value: 3, child: Text('كل 3 شهور')), DropdownMenuItem(value: 6, child: Text('كل 6 شهور'))], onChanged: (v) => setSt(() => intervalMonths = v ?? 1)),
                const SizedBox(height: 10),
                TextField(controller: sortCtrl, textAlign: TextAlign.right, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الترتيب في القائمة (رقم - اختياري)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: amountCtrl, textAlign: TextAlign.right, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'مبلغ القسط', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(value: currency, decoration: const InputDecoration(labelText: 'العملة', border: OutlineInputBorder()), items: const [DropdownMenuItem(value: 'EGP', child: Text('جنيه مصري (ج.م)')), DropdownMenuItem(value: 'USD', child: Text('دولار (\$)'))], onChanged: (v) => setSt(() => currency = v ?? 'EGP')),
                const SizedBox(height: 10),
                ListTile(contentPadding: EdgeInsets.zero, title: Text(startDate == null ? 'اختر تاريخ البداية' : '${startDate!.day}/${startDate!.month}/${startDate!.year}', textAlign: TextAlign.right, style: const TextStyle(color: cover, fontWeight: FontWeight.w600)), trailing: const Icon(Icons.calendar_today, color: gold), onTap: () async { final d = await showDatePicker(context: ctx, initialDate: startDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100)); if (d != null) setSt(() => startDate = d); }),
                if (widget.section.hasTurns && months > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _turnLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _turnBlue),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'تحديد أدوارك (اختياري)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E2E6B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'اختار أرقام الأقساط التي يكون دورك فيها',
                          style: TextStyle(fontSize: 12, color: Color(0xFF1E2E6B)),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: List.generate(months, (i) {
                            final m = i + 1;
                            final selected = selectedTurns.contains(m);
                            return FilterChip(
                              selected: selected,
                              label: Text('قسط $m'),
                              selectedColor: _turnBlue,
                              checkmarkColor: Colors.white,
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF1E2E6B),
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (v) {
                                setSt(() {
                                  if (v) {
                                    selectedTurns.add(m);
                                  } else {
                                    selectedTurns.remove(m);
                                  }
                                });
                              },
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
                if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.right)),
                const SizedBox(height: 16),
                Row(children: [Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء'))), const SizedBox(width: 10), Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: cover, foregroundColor: gold), onPressed: () async { final m = int.tryParse(monthsCtrl.text) ?? 0; final amount = double.tryParse(amountCtrl.text) ?? 0; if (nameCtrl.text.trim().isEmpty || startDate == null || m < 1 || amount <= 0) { setSt(() => error = 'من فضلك أكمل جميع الحقول بشكل صحيح'); return; } try { await ApiService.addGam3eya(sectionId: widget.section.id, name: nameCtrl.text.trim(), startDate: '${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}', months: m, monthlyAmount: amount, intervalMonths: intervalMonths, currency: currency, myTurnMonths: selectedTurns.where((x) => x <= m).toList()..sort(), sortOrder: int.tryParse(sortCtrl.text) ?? _nextSortOrder()); if (ctx.mounted) Navigator.pop(ctx); _load(); } catch (e) { setSt(() => error = e.toString()); } }, child: const Text('حفظ الجمعية'))),]),
                const SizedBox(height: 20),
              ]),
            ),
          );
        },
      ),
    );
    nameCtrl.dispose(); monthsCtrl.dispose(); amountCtrl.dispose(); sortCtrl.dispose();
  }

  Future<void> _rename(Gam3eya g) async {
    final nameCtrl = TextEditingController(text: g.name);
    final monthsCtrl = TextEditingController(text: g.months.toString());
    final amountCtrl = TextEditingController(text: g.monthlyAmount.toString());
    final sortCtrl = TextEditingController(text: g.sortOrder.toString());
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('تعديل بيانات الجمعية', textAlign: TextAlign.right),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'اسم الجمعية', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: monthsCtrl,
                  textAlign: TextAlign.right,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'عدد الأقساط', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountCtrl,
                  textAlign: TextAlign.right,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'قيمة القسط', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: sortCtrl,
                  textAlign: TextAlign.right,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'الترتيب في القائمة', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                const Text(
                  'التعديل يطبق على الأقساط غير المسددة فقط. الأقساط المسددة تحتفظ بقيمتها وسجل السداد. لا يمكن تقليل العدد إلى أقل من آخر قسط تم سداده.',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B6248)),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(error!, textAlign: TextAlign.right, style: const TextStyle(color: Colors.red)),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: cover, foregroundColor: gold),
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final months = int.tryParse(monthsCtrl.text) ?? 0;
                final amount = double.tryParse(amountCtrl.text) ?? 0;
                if (name.isEmpty || months < 1 || amount <= 0) {
                  setSt(() => error = 'من فضلك أدخل الاسم وعدد الأقساط وقيمة قسط صحيحة');
                  return;
                }
                try {
                  await ApiService.updateGam3eya(
                    id: g.id,
                    name: name,
                    months: months,
                    monthlyAmount: amount,
                    sortOrder: int.tryParse(sortCtrl.text) ?? g.sortOrder,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  await _load();
                } catch (e) {
                  setSt(() => error = e.toString());
                }
              },
              child: const Text('حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );

    nameCtrl.dispose();
    monthsCtrl.dispose();
    amountCtrl.dispose();
    sortCtrl.dispose();
  }

  Future<void> _delete(Gam3eya g) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('حذف الجمعية'), content: const Text('هل تريد حذف هذه الجمعية؟'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: Colors.red)))]));
    if (ok == true) { try { await ApiService.deleteGam3eya(g.id); _load(); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); } }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddForm,
        backgroundColor: cover,
        foregroundColor: gold,
        icon: const Icon(Icons.add),
        label: Text('إضافة ${widget.section.name}'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: cover,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(30),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }

    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: cover),
      );
    }

    if (_items.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 60),
          const Padding(
            padding: EdgeInsets.all(30),
            child: Text(
              'لا توجد جمعيات بعد\nابدأ بإضافة أول جمعية',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cover,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 90),
      itemCount: _items.length,
      itemBuilder: (ctx, i) {
        final g = _items[i];
        final total = g.total;
        final paid = g.paidTotal;
        final remaining = total - paid;
        final turnsText = g.myTurns.isEmpty
            ? 'الدور غير محدد'
            : 'دورك: ${g.myTurns.join(', ')}';

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Gam3eyaDetailScreen(id: g.id),
                ),
              );
              _load();
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          g.name,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: cover,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _paper2,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _line),
                        ),
                        child: Text(
                          currencySymbols[g.currency] ?? g.currency,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '${g.months} قسط  •  ${_intervalLabel(g.intervalMonths)}  •  مدفوع ${g.paidCount}/${g.months}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B6248),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _infoBox(
                          'مبلغ القسط',
                          '${fmtNum(g.monthlyAmount)} ${currencySymbols[g.currency] ?? g.currency}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _infoBox(
                          'المتبقي',
                          '${fmtNum(remaining)} ${currencySymbols[g.currency] ?? g.currency}',
                        ),
                      ),
                    ],
                  ),
                  if (widget.section.hasTurns && g.myTurns.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _turnLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _turnBlue),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, size: 18, color: _turnBlue),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              turnsText,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Color(0xFF1E2E6B),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _rename(g),
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text('تعديل'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _delete(g),
                          icon: const Icon(
                            Icons.delete,
                            size: 18,
                            color: Colors.red,
                          ),
                          label: const Text(
                            'حذف',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _infoBox(String label, String value) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), decoration: BoxDecoration(color: _paper2, borderRadius: BorderRadius.circular(8)), child: Column(children: [Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF6B6248))), const SizedBox(height: 3), Text(value, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: cover))]));
}
