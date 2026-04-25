import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/bill_model.dart';
import '../../models/order_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';
import '../../services/pdf_service.dart';

// Note: For simplicity, we are using a local list here. In a real app, 
// you would add a BillingProvider or add this to OrderProvider with Firestore sync.
class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final List<BillModel> _bills = [];
  final _uuid = const Uuid();

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final op = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Billed Orders', 'விலைப்பட்டியல் / பில்லிங்'), style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      drawer: const AppDrawer(currentRoute: '/billing'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeader(title: 'Recent Invoices', titleTa: 'சமீபத்திய விலைப்பட்டியல்'),
          _bills.isEmpty
              ? const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No invoices generated yet.\nTap the + button to create one.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted))))
              : Column(
                  children: _bills.map((b) => AppCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(b.invoiceNo, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${b.buyerName} - ${b.orderNo}', style: const TextStyle(fontSize: 12)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('₹${b.grandTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                              const Text('Paid', style: TextStyle(fontSize: 10, color: AppColors.statusCompleted, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20, color: AppColors.accent),
                            onPressed: () => PdfService.generateInvoice(context, b),
                          ),
                        ],
                      ),
                      onTap: () => PdfService.generateInvoice(context, b),
                    ),
                  )).toList(),
                ),
        ]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewBillDialog(context, op.orders),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showNewBillDialog(BuildContext context, List<OrderModel> orders) {
    OrderModel? selectedOrder;
    final qtyCtrl = TextEditingController(text: '0');
    final priceCtrl = TextEditingController(text: '0');
    final discountCtrl = TextEditingController(text: '0');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, ss) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom + 20, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Create Invoice / பில் உருவாக்கு', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 15),
              
              DropdownButtonFormField<OrderModel>(
                value: selectedOrder,
                decoration: const InputDecoration(labelText: 'Select Order / ஆர்டரைத் தேர்வுசெய்'),
                items: orders.map((o) => DropdownMenuItem(value: o, child: Text('${o.orderNo} - ${o.buyerName}'))).toList(),
                onChanged: (v) => ss(() {
                  selectedOrder = v;
                  if (v != null) qtyCtrl.text = v.totalQty.toString();
                }),
              ),
              const SizedBox(height: 15),

              if (selectedOrder != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.grey50, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.grey200)),
                  child: Column(children: [
                    Row(children: [
                      const Expanded(child: Text('Billed Quantity:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                      SizedBox(width: 80, child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.right, decoration: const InputDecoration(hintText: '0'), onChanged: (_) => ss(() {}))),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Expanded(child: Text('Selling Price / Unit:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                      SizedBox(width: 80, child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.right, decoration: const InputDecoration(hintText: '0'), onChanged: (_) => ss(() {}))),
                    ]),
                  ]),
                ),
                const SizedBox(height: 15),

                // Calculation Summary
                () {
                  final qty = int.tryParse(qtyCtrl.text) ?? 0;
                  final price = double.tryParse(priceCtrl.text) ?? 0;
                  final discount = double.tryParse(discountCtrl.text) ?? 0;
                  final subTotal = qty * price;
                  final tax = (subTotal - discount) * 0.05; // 5% GST
                  final total = (subTotal - discount) + tax;

                  return Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12)),
                    child: Column(children: [
                      _calcRow('Sub Total', '₹${subTotal.toStringAsFixed(0)}', Colors.white70),
                      _calcRow('Tax (5% GST)', '₹${tax.toStringAsFixed(0)}', Colors.white70),
                      const Divider(color: Colors.white24),
                      _calcRow('Grand Total', '₹${total.toStringAsFixed(0)}', Colors.white, isBold: true),
                    ]),
                  );
                }(),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: () {
                    final qty = int.tryParse(qtyCtrl.text) ?? 0;
                    final price = double.tryParse(priceCtrl.text) ?? 0;
                    final discount = double.tryParse(discountCtrl.text) ?? 0;

                    final bill = BillModel(
                      id: _uuid.v4(),
                      invoiceNo: 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                      orderId: selectedOrder!.id,
                      orderNo: selectedOrder!.orderNo,
                      buyerName: selectedOrder!.buyerName,
                      items: [
                        BillItem(description: 'Garments - ${selectedOrder!.orderNo}', quantity: qty, unitPrice: price),
                      ],
                      discount: discount,
                      createdAt: DateTime.now(),
                    );

                    setState(() => _bills.insert(0, bill));
                    Navigator.pop(ctx);
                    
                    // NEW: Generate PDF immediately
                    PdfService.generateInvoice(context, bill);
                    
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice generated & PDF opened!')));
                  },
                  icon: const Icon(Icons.receipt_long_rounded),
                  label: const Text('Generate & Save Invoice'),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.black, foregroundColor: Colors.white),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _billDetailRow(String label, String value) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _calcRow(String label, String value, Color color, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(color: color, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: isBold ? 16 : 14)),
      ]),
    );
  }
}
