import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../models/style_model.dart';
import '../../widgets/common/ui_components.dart';

class OrderFormScreen extends StatefulWidget {
  final String? orderId;
  const OrderFormScreen({super.key, this.orderId});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  String? _selectedBuyerId;
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 30));
  double? _saleAmount;
  final List<_StyleEntry> _styles = [];

  bool get isEditing => widget.orderId != null;

  @override
  void initState() {
    super.initState();
    if (!isEditing) _addStyle();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isEditing) {
        final order = context.read<OrderProvider>().getOrder(widget.orderId!);
        if (order != null) {
          final prov = context.read<OrderProvider>();
          setState(() {
            _selectedBuyerId = order.buyerId;
            _deliveryDate = order.deliveryDate;
            _saleAmount = order.saleAmount;
            _styles.clear();
            for (final s in order.styles) {
              _styles.add(_StyleEntry.fromModel(s));
            }
          });
          // Ensure the buyer still exists
          if (!prov.buyers.any((b) => b.id == _selectedBuyerId)) {
            setState(() => _selectedBuyerId = null);
          }
        }
      }
    });
  }

  void _addStyle() {
    setState(() => _styles.add(_StyleEntry()));
  }

  void _removeStyle(int idx) {
    if (_styles.length > 1) setState(() => _styles.removeAt(idx));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBuyerId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a buyer')));
      return;
    }
    _formKey.currentState!.save();

    final prov = context.read<OrderProvider>();
    final buyer = prov.getBuyer(_selectedBuyerId!);
    final styles = _styles.map((s) => s.toModel()).toList();

    final order = OrderModel(
      id: isEditing ? widget.orderId! : _uuid.v4(),
      orderNo: isEditing
          ? prov.getOrder(widget.orderId!)!.orderNo
          : prov.generateOrderNo(),
      buyerId: _selectedBuyerId!,
      buyerName: buyer?.name ?? '',
      styles: styles,
      deliveryDate: _deliveryDate,
      saleAmount: _saleAmount,
      createdAt: isEditing
          ? prov.getOrder(widget.orderId!)!.createdAt
          : DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (isEditing) {
      prov.updateOrder(order);
    } else {
      prov.addOrder(order);
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEditing ? 'Order updated!' : 'Order created!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prov = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.t(
            isEditing ? 'Edit Order' : 'New Order',
            isEditing ? 'ஆர்டர் திருத்து' : 'புதிய ஆர்டர்',
          ),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              loc.t('Save', 'சேமி'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Buyer selection
            SectionHeader(title: 'Buyer Details', titleTa: 'வாங்குபவர் விவரம்'),
            DropdownButtonFormField<String>(
              value: _selectedBuyerId,
              decoration: const InputDecoration(
                labelText: 'Select Buyer / வாங்குபவர்',
                prefixIcon: Icon(Icons.person_outline, size: 20),
              ),
              items: prov.buyers
                  .map(
                    (b) => DropdownMenuItem(value: b.id, child: Text(b.name)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedBuyerId = v),
              validator: (v) => v == null ? 'Select buyer' : null,
            ),
            const SizedBox(height: 12),

            // Delivery date
            GestureDetector(
              onTap: _pickDate,
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Delivery Date / டெலிவரி தேதி',
                    prefixIcon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                    ),
                    hintText:
                        '${_deliveryDate.day}/${_deliveryDate.month}/${_deliveryDate.year}',
                  ),
                  controller: TextEditingController(
                    text:
                        '${_deliveryDate.day}/${_deliveryDate.month}/${_deliveryDate.year}',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Sale Amount (₹) / விற்பனை தொகை',
                prefixIcon: Icon(Icons.currency_rupee, size: 20),
              ),
              keyboardType: TextInputType.number,
              initialValue: _saleAmount?.toString(),
              onSaved: (v) => _saleAmount = double.tryParse(v ?? ''),
            ),

            const SizedBox(height: 20),

            // Styles
            SectionHeader(
              title: 'Styles',
              titleTa: 'ஸ்டைல்கள்',
              trailing: TextButton.icon(
                onPressed: _addStyle,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Style'),
              ),
            ),

            ..._styles.asMap().entries.map(
              (e) => _StyleForm(
                key: ValueKey(e.key),
                entry: e.value,
                index: e.key,
                onRemove: () => _removeStyle(e.key),
              ),
            ),

            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(
                loc.t('Save Order', 'ஆர்டர் சேமி'),
                style: const TextStyle(fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StyleEntry {
  final TextEditingController styleName = TextEditingController();
  final TextEditingController fabricType = TextEditingController();
  final TextEditingController gsm = TextEditingController(text: '180');
  final TextEditingController color = TextEditingController();

  // New garment specification controllers
  final TextEditingController qualityNo = TextEditingController();
  final TextEditingController bodyColor = TextEditingController();
  final TextEditingController collar = TextEditingController();
  final TextEditingController cuff = TextEditingController();
  final TextEditingController patti = TextEditingController();
  final TextEditingController labelColor = TextEditingController();
  final TextEditingController frontBackDetails = TextEditingController();
  final TextEditingController notes = TextEditingController();

  // Feature toggles
  bool hasButton = false;
  bool hasPocket = false;
  bool hasEmbroidery = false;

  final Map<String, TextEditingController> sizes = {
    for (final s in AppConstants.sizes) s: TextEditingController(text: '0'),
  };

  _StyleEntry();

  factory _StyleEntry.fromModel(StyleModel m) {
    final e = _StyleEntry();
    e.styleName.text = m.styleName;
    e.fabricType.text = m.fabricType;
    e.gsm.text = m.gsm.toString();
    e.color.text = m.color;

    // Populate new fields
    e.qualityNo.text = m.qualityNo;
    e.bodyColor.text = m.bodyColor;
    e.collar.text = m.collar;
    e.cuff.text = m.cuff;
    e.patti.text = m.patti;
    e.labelColor.text = m.labelColor;
    e.frontBackDetails.text = m.frontBackDetails;
    e.notes.text = m.notes;
    e.hasButton = m.hasButton;
    e.hasPocket = m.hasPocket;
    e.hasEmbroidery = m.hasEmbroidery;

    for (final s in AppConstants.sizes) {
      e.sizes[s]!.text = (m.sizes[s] ?? 0).toString();
    }
    return e;
  }

  StyleModel toModel() => StyleModel(
    styleName: styleName.text,
    fabricType: fabricType.text,
    gsm: int.tryParse(gsm.text) ?? 180,
    color: color.text,
    sizes: {
      for (final s in AppConstants.sizes)
        if ((int.tryParse(sizes[s]?.text ?? '0') ?? 0) > 0)
          s: int.tryParse(sizes[s]!.text) ?? 0,
    },
    qualityNo: qualityNo.text,
    bodyColor: bodyColor.text,
    collar: collar.text,
    cuff: cuff.text,
    patti: patti.text,
    labelColor: labelColor.text,
    hasButton: hasButton,
    hasPocket: hasPocket,
    hasEmbroidery: hasEmbroidery,
    frontBackDetails: frontBackDetails.text,
    notes: notes.text,
  );
}

class _StyleForm extends StatefulWidget {
  final _StyleEntry entry;
  final int index;
  final VoidCallback onRemove;

  const _StyleForm({
    super.key,
    required this.entry,
    required this.index,
    required this.onRemove,
  });

  @override
  State<_StyleForm> createState() => _StyleFormState();
}

class _StyleFormState extends State<_StyleForm> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.brightness == Brightness.light
        ? AppColors.grey50
        : theme.cardColor;
    final borderColor = theme.dividerColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with style number and remove button
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Style ${widget.index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: AppColors.statusError,
                  size: 20,
                ),
                onPressed: widget.onRemove,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Basic Info Row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.entry.styleName,
                  decoration: const InputDecoration(
                    labelText: 'Style Name / ஸ்டைல் பெயர்',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: widget.entry.fabricType,
                  decoration: const InputDecoration(
                    labelText: 'Fabric Type / துணி வகை',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Header Row: Quality No + GSM
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.entry.qualityNo,
                  decoration: const InputDecoration(
                    labelText: 'Quality No / குவாலிட்டி எண்',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: widget.entry.gsm,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'GSM'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Specs Grid: Refined layout
          Text(
            'Garment Specifications / ஆடை விவரக்குறிப்புகள்',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 12),
          _specField(widget.entry.bodyColor, 'Body Color / உடல் நிறம்'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _specField(widget.entry.collar, 'Collar / காலர்'),
              ),
              const SizedBox(width: 8),
              Expanded(child: _specField(widget.entry.cuff, 'Cuff / கஃப்')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _specField(widget.entry.patti, 'Patti / பட்டி')),
              const SizedBox(width: 8),
              Expanded(
                child: _specField(widget.entry.labelColor, 'Label / லேபிள்'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _specField(widget.entry.color, 'Main Color / முதன்மை நிறம்'),

          const SizedBox(height: 20),

          // Features Bar
          Text(
            'Features / அம்சங்கள்',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: [
              _featureChip(
                'Button',
                widget.entry.hasButton,
                (v) => setState(() => widget.entry.hasButton = v),
              ),
              _featureChip(
                'Pocket',
                widget.entry.hasPocket,
                (v) => setState(() => widget.entry.hasPocket = v),
              ),
              _featureChip(
                'EMB',
                widget.entry.hasEmbroidery,
                (v) => setState(() => widget.entry.hasEmbroidery = v),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Instruction Section
          Text(
            'Special Instructions / சிறப்பு அறிவுறுத்தல்கள்',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: widget.entry.frontBackDetails,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Front/Back Details / முன்/பின் விவரங்கள்',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: widget.entry.notes,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Special Notes / சிறப்பு குறிப்புகள்',
            ),
          ),
          const SizedBox(height: 20),

          // Size Grid
          Text(
            'Size Breakdown / அளவு விவரம்',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AppConstants.sizes
                  .map(
                    (s) => Container(
                      width: 64,
                      margin: const EdgeInsets.only(right: 8),
                      child: Column(
                        children: [
                          Text(
                            s,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: widget.entry.sizes[s],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _specField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _featureChip(String label, bool value, Function(bool) onChanged) {
    final theme = Theme.of(context);
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: value,
      onSelected: onChanged,
      selectedColor: AppColors.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: value
            ? Colors.white
            : (theme.brightness == Brightness.light
                  ? AppColors.textPrimary
                  : Colors.white70),
      ),
    );
  }
}
