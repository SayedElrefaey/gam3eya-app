import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models/models.dart';
import '../invoice_helper.dart';
import 'gam3eyas_tab.dart' show cover, gold;

const _paper = Color(0xFFFBF7EC);
const _paper2 = Color(0xFFF2ECDA);
const _line = Color(0xFFD8CFB0);
const _success = Color(0xFF2F6B4F);
const _successLight = Color(0xFFDCF0E3);
const _turnBlue = Color(0xFF3B54C9);
const _turnLight = Color(0xFFE3E9FA);
const _danger = Color(0xFFA3402F);

String _fmtDate(String isoDate) {
  final d = DateTime.parse(isoDate);
  return '${d.day}/${d.month}/${d.year}';
}

class Gam3eyaDetailScreen extends StatefulWidget {
  final int id;
  const Gam3eyaDetailScreen({super.key, required this.id});
  @override
  State<Gam3eyaDetailScreen> createState() => _Gam3eyaDetailScreenState();
}

class _Gam3eyaDetailScreenState extends State<Gam3eyaDetailScreen> {
  Gam3eya? _g;
  String? _error;
  bool _turnEnabled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([ApiService.getGam3eyas(), ApiService.getSections()]);
      final gam3eyas = results[0] as List<Gam3eya>;
      final sections = results[1] as List<Section>;
      final g = gam3eyas.firstWhere((x) => x.id == widget.id);
      final section = sections.where((s) => s.id == g.sectionId).firstOrNull;
      if (!mounted) return;
      setState(() {
        _g = g;
        _turnEnabled = section?.hasTurns ?? false;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _edit() async {
    final g = _g!;
    final nameCtrl = TextEditingController(text: g.name);
    final monthsCtrl = TextEditingController(text: g.months.toString());
    final amountCtrl = TextEditingController(text: g.monthlyAmount.toString());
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
                TextField(controller: nameCtrl, textAlign: TextAlign.right, decoration: const InputDecoration(labelText: 'اسم الجمعية', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: monthsCtrl, textAlign: TextAlign.right, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'عدد الأقساط', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: amountCtrl, textAlign: TextAlign.right, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'قيمة القسط', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                const Text(
                  'التعديل يطبق على الأقساط غير المسددة فقط. الأقساط المسددة تحتفظ بقيمتها وسجل السداد. لا يمكن تقليل العدد إلى أقل من آخر قسط تم سداده.',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B6248)),
                ),
                if (error != null)
                  Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, textAlign: TextAlign.right, style: const TextStyle(color: Colors.red))),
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
                  await ApiService.updateGam3eya(id: g.id, name: name, months: months, monthlyAmount: amount, sortOrder: g.sortOrder);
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
  }

  Future<void> _togglePaid(int scheduleId) async {
    try {
      await ApiService.togglePaid(scheduleId);
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _showTurnForm() async {
    final g = _g!;
    final selected = g.myTurns.toSet();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _paper,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, top: 20, left: 18, right: 18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('تحديد أدوارك', textAlign: TextAlign.right, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cover)),
                const SizedBox(height: 6),
                const Text('اختار الأقساط اللي هي دورك في الجمعية', textAlign: TextAlign.right, style: TextStyle(fontSize: 12, color: Color(0xFF6B6248))),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: List.generate(g.months, (i) {
                    final m = i + 1;
                    final isSelected = selected.contains(m);
                    return FilterChip(
                      selected: isSelected,
                      label: Text('قسط $m'),
                      selectedColor: _turnBlue,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF1E2E6B), fontWeight: FontWeight.bold),
                      onSelected: (v) => setSt(() => v ? selected.add(m) : selected.remove(m)),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء'))),
                  const SizedBox(width: 10),
                  Expanded(child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: cover, foregroundColor: gold),
                    onPressed: () async {
                      try {
                        await ApiService.setMyTurns(widget.id, selected.toList()..sort());
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _load();
                      } catch (e) {
                        if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.toString())));
                      }
                    },
                    child: const Text('حفظ الأدوار'),
                  )),
                ]),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendInvoice() async {
    final g = _g!;
    final sym = currencySymbols[g.currency] ?? g.currency;
    double runningBalance = 0;
    double totalDebit = 0;
    double totalCredit = 0;
    final rows = <InvoiceRow>[];
    for (final s in g.schedule) {
      final debit = s.amount;
      final credit = s.paid ? s.amount : 0.0;
      runningBalance += debit - credit;
      totalDebit += debit;
      totalCredit += credit;
      rows.add(InvoiceRow(date: _fmtDate(s.dueDate), details: 'قسط ${s.monthIdx}', debit: debit, credit: credit, balance: runningBalance, currency: sym));
    }
    final bytes = await buildInvoicePdf(
      title: 'فاتورة جمعية',
      subtitle: g.name,
      rows: rows,
      totals: [
        MapEntry('${fmtNum(totalDebit)} $sym', 'إجمالي عليه'),
        MapEntry('${fmtNum(totalCredit)} $sym', 'إجمالي له'),
        MapEntry('${fmtNum(runningBalance.abs())} $sym', 'الرصيد الإجمالي'),
      ],
    );
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.print), title: const Text('طباعة / حفظ PDF'), onTap: () async { Navigator.pop(ctx); await previewInvoicePdf(bytes, 'فاتورة ${g.name}'); }),
        ListTile(leading: const Icon(Icons.share), title: const Text('إرسال عبر واتساب / مشاركة'), onTap: () async { Navigator.pop(ctx); await shareInvoiceViaWhatsApp(bytes, 'فاتورة ${g.name}', 'فاتورة ${g.name} - الرصيد: ${fmtNum(runningBalance.abs())} $sym'); }),
      ]))),
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الجمعية'),
        content: const Text('هل تريد حذف هذه الجمعية؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: _danger))),
        ],
      ),
    );
    if (ok == true) {
      try {
        await ApiService.deleteGam3eya(widget.id);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return Scaffold(appBar: AppBar(backgroundColor: cover), body: Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_error!, textAlign: TextAlign.center))));
    if (_g == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final g = _g!;
    final sym = currencySymbols[g.currency] ?? g.currency;
    final remaining = g.total - g.paidTotal;
    final turnsText = 'دورك: ${g.myTurns.join(', ')}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _paper,
        appBar: AppBar(
          backgroundColor: cover,
          foregroundColor: Colors.white,
          title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) { if (v == 'edit') _edit(); if (v == 'invoice') _sendInvoice(); if (v == 'delete') _delete(); },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('تعديل بيانات الجمعية')),
                PopupMenuItem(value: 'invoice', child: Text('فاتورة PDF')),
                PopupMenuItem(value: 'delete', child: Text('حذف الجمعية')),
              ],
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _load,
          color: cover,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 22),
            children: [
              Row(children: [
                _statCard('قيمة القسط', '${fmtNum(g.monthlyAmount)} $sym'),
                _statCard('الإجمالي', '${fmtNum(g.total)} $sym'),
                _statCard('المدفوع', '${g.paidCount}/${g.months}'),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                _statCard('المتبقي', '${fmtNum(remaining)} $sym'),
                if (_turnEnabled && g.myTurns.isNotEmpty) _turnCard(turnsText),
              ]),
              const SizedBox(height: 10),
              if (_turnEnabled) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: _showTurnForm,
                    icon: const Icon(Icons.star, color: _turnBlue),
                    label: Text(g.myTurns.isEmpty ? 'تحديد أدوارك' : 'تعديل أدوارك'),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9), border: Border.all(color: _line)),
                child: Column(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
                    decoration: const BoxDecoration(color: cover, borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
                    child: const Row(children: [
                      Expanded(flex: 8, child: Text('#', textAlign: TextAlign.center, style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16))),
                      Expanded(flex: 20, child: Text('التاريخ', textAlign: TextAlign.center, style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16))),
                      Expanded(flex: 22, child: Text('المبلغ', textAlign: TextAlign.center, style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16))),
                      Expanded(flex: 25, child: Text('الحالة', textAlign: TextAlign.center, style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16))),
                    ]),
                  ),
                  ...g.schedule.map((s) {
                    final isTurn = _turnEnabled && g.myTurns.contains(s.monthIdx);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: isTurn ? _turnLight : (s.paid ? _successLight : Colors.white),
                        border: Border(bottom: BorderSide(color: _line, width: 0.8)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 5),
                      child: Row(children: [
                        Expanded(flex: 8, child: Text('${s.monthIdx}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: cover, fontSize: 15))),
                        Expanded(flex: 20, child: Text(_fmtDate(s.dueDate), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, color: cover, fontSize: 15))),
                        Expanded(flex: 22, child: Text('${fmtNum(s.amount)} $sym', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: isTurn ? const Color(0xFF1E2E6B) : cover, fontSize: 15))),
                        Expanded(
                          flex: 25,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              if (s.paid)
                                TextButton(onPressed: () => _togglePaid(s.id), child: const Text('✓ تم السداد — تراجع', style: TextStyle(color: _success, fontWeight: FontWeight.bold)))
                              else
                                ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: cover), onPressed: () => _togglePaid(s.id), child: const Text('دفع')),
                              if (isTurn) const Padding(padding: EdgeInsets.only(right: 4), child: Icon(Icons.star, color: _turnBlue, size: 18)),
                            ]),
                          ),
                        ),
                      ]),
                    );
                  }),
                ]),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: _sendInvoice, icon: const Icon(Icons.picture_as_pdf), label: const Text('فاتورة PDF'))),
                if (_turnEnabled) ...[
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton.icon(onPressed: _showTurnForm, icon: const Icon(Icons.star, color: _turnBlue), label: const Text('الأدوار'))),
                ],
              ]),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: _paper2, borderRadius: BorderRadius.circular(9), border: Border.all(color: _line)),
          child: Column(children: [
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Color(0xFF6B6248))),
            const SizedBox(height: 4),
            Text(value, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: cover)),
          ]),
        ),
      );

  Widget _turnCard(String text) => Expanded(
        child: InkWell(
          onTap: _showTurnForm,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: _turnLight, borderRadius: BorderRadius.circular(9), border: Border.all(color: _turnBlue)),
            child: Column(children: [
              const Text('أدوارك', style: TextStyle(fontSize: 11, color: Color(0xFF1E2E6B))),
              const SizedBox(height: 4),
              Text(text, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF1E2E6B))),
            ]),
          ),
        ),
      );
}
