import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/core/theme/styles.dart';
import 'package:lupus_app/features/pharmacies/data/models/pharmacy_reservation_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';

class PharmacyOrdersChatView extends StatefulWidget {
  const PharmacyOrdersChatView({super.key});

  @override
  State<PharmacyOrdersChatView> createState() => _PharmacyOrdersChatViewState();
}

class _PharmacyOrdersChatViewState extends State<PharmacyOrdersChatView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _chatCtrl = TextEditingController();
  ReservationStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  String _statusLabel(AppLocalizations l10n, ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pending:
        return l10n.tr('قيد المراجعة', 'Pending');
      case ReservationStatus.confirmed:
        return l10n.tr('مؤكد', 'Confirmed');
      case ReservationStatus.preparing:
        return l10n.tr('قيد التجهيز', 'Preparing');
      case ReservationStatus.ready:
        return l10n.tr('جاهز', 'Ready');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(l10n.tr('الطلبات ومحادثات المرضى', 'Orders & Patient Chat')),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primary,
          unselectedLabelColor: AppColors.textSecondary(context),
          indicatorColor: primary,
          tabs: [
            Tab(text: l10n.tr('الطلبات والروشتات', 'Orders & Rx')),
            Tab(text: l10n.tr('شات المرضى', 'Patient Chat')),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: PharmacyViewModel.instance,
        builder: (context, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildOrdersTab(context),
              _buildChatTab(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrdersTab(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final vm = PharmacyViewModel.instance;
    final allOrders = vm.ordersForPharmacy(vm.myPharmacy.id);
    final filtered = _filterStatus == null
        ? allOrders
        : allOrders.where((o) => o.status == _filterStatus).toList();

    return Column(
      children: [
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              ChoiceChip(
                selected: _filterStatus == null,
                showCheckmark: false,
                selectedColor: primary,
                backgroundColor: AppColors.lavenderCard(context),
                label: Text(
                  l10n.tr('الكل (${allOrders.length})',
                      'All (${allOrders.length})'),
                  style: TextStyle(
                    fontSize: 12,
                    color: _filterStatus == null
                        ? Colors.white
                        : AppColors.textPrimary(context),
                  ),
                ),
                onSelected: (_) => setState(() => _filterStatus = null),
              ),
              const SizedBox(width: 8),
              ...ReservationStatus.values.map((st) {
                final sel = _filterStatus == st;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    selected: sel,
                    showCheckmark: false,
                    selectedColor: primary,
                    backgroundColor: AppColors.lavenderCard(context),
                    label: Text(
                      _statusLabel(l10n, st),
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            sel ? Colors.white : AppColors.textPrimary(context),
                      ),
                    ),
                    onSelected: (_) => setState(() => _filterStatus = st),
                  ),
                );
              }),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    l10n.tr('لا توجد طلبات في هذا القسم', 'No orders here'),
                    style: Styles.text12Gray(context),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final order = filtered[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface(context),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark
                              ? AppColors.indigoDark
                              : AppColors.lightGrayColor,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  order.isPrescriptionOrder
                                      ? Icons.receipt_long_rounded
                                      : Icons.medication_outlined,
                                  color: primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.displayMedicineName(l10n.isArabic),
                                      style: Styles.text14BlackW700(context),
                                    ),
                                    Text(
                                      '${order.patientName} • ${order.fulfillment == ReservationFulfillment.delivery ? l10n.tr('توصيل', 'Delivery') : l10n.tr('استلام من الصيدلية', 'Pickup')}',
                                      style: Styles.text11GrayW500(context),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: order.status == ReservationStatus.ready
                                      ? AppColors.successBg(context)
                                      : primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _statusLabel(l10n, order.status),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: order.status ==
                                            ReservationStatus.ready
                                        ? AppColors.successText(context)
                                        : primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (order.isPrescriptionOrder) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lavenderCard(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.attach_file_rounded,
                                      size: 16, color: primary),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      l10n.tr(
                                        'روشتة مرفقة: ${order.prescriptionFileName}',
                                        'Attached Rx: ${order.prescriptionFileName}',
                                      ),
                                      style: Styles.text11PrimaryW600(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (order.deliveryAddress != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              '${l10n.tr('العنوان', 'Address')}: ${order.deliveryAddress}',
                              style: Styles.text11GrayW500(context),
                            ),
                          ],
                          if (order.notes != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              order.notes!,
                              style: Styles.text12GrayW400(context),
                            ),
                          ],
                          if (order.pharmacistReply != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.softSurface(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${l10n.tr('رد الصيدلي', 'Pharmacist reply')}: ${order.pharmacistReply}${order.suggestedAlternative != null ? ' • ${l10n.tr('البديل', 'Alt')}: ${order.suggestedAlternative}' : ''}',
                                style: Styles.text11PrimaryW600(context),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      _showOrderReplySheet(context, order),
                                  child: Text(
                                    l10n.tr(
                                        'تأكيد / اقتراح بديل', 'Reply / Alt'),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (order.status != ReservationStatus.ready)
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      final next = order.status ==
                                              ReservationStatus.preparing
                                          ? ReservationStatus.ready
                                          : ReservationStatus.preparing;
                                      vm.updateOrderStatus(order.id, next);
                                    },
                                    child: Text(
                                      order.status ==
                                              ReservationStatus.preparing
                                          ? l10n.tr('تحديد كجاهز', 'Mark Ready')
                                          : l10n.tr('قيد التجهيز', 'Preparing'),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showOrderReplySheet(
    BuildContext context,
    PharmacyReservationModel order,
  ) {
    final l10n = context.l10n;
    final replyCtrl = TextEditingController(
      text: order.pharmacistReply ??
          l10n.tr('الأدوية متوفرة وجاري التجهيز',
              'Medicines are available and being prepared'),
    );
    final altCtrl =
        TextEditingController(text: order.suggestedAlternative ?? '');
    final priceCtrl = TextEditingController(
      text: order.unitPriceEgp > 0 ? order.unitPriceEgp.toStringAsFixed(0) : '',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            20 + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tr('الرد على طلب ${order.patientName}',
                      'Reply to ${order.patientName}'),
                  style: Styles.text16BlackW700(sheetCtx),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: replyCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.tr('تأكيد التوفر / رسالة للمريض',
                        'Availability confirmation / message'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: altCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.tr('اقتراح بديل (اختياري)',
                        'Suggest alternative (optional)'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.tr(
                        'السعر الإجمالي (ج.م)', 'Total Price (EGP)'),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      PharmacyViewModel.instance.updateOrderStatus(
                        order.id,
                        ReservationStatus.preparing,
                        totalUnitPrice: double.tryParse(priceCtrl.text.trim()),
                        pharmacistReply: replyCtrl.text.trim(),
                        suggestedAlternative: altCtrl.text.trim().isEmpty
                            ? null
                            : altCtrl.text.trim(),
                      );
                      Navigator.pop(sheetCtx);
                    },
                    child: Text(
                      l10n.tr('إرسال الرد وبدء التجهيز',
                          'Send Reply & Start Preparing'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatTab(BuildContext context) {
    final l10n = context.l10n;
    final primary = AppColors.primary(context);
    final isDark = AppColors.isDark(context);
    final vm = PharmacyViewModel.instance;
    final pharmacy = vm.myPharmacy;
    final messages =
        vm.messagesForPharmacy(pharmacy, isArabic: l10n.isArabic);

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              final isFromPharmacist = !msg.isFromUser;
              return Align(
                alignment: isFromPharmacist
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                  ),
                  decoration: BoxDecoration(
                    color: isFromPharmacist
                        ? primary
                        : AppColors.lavenderCard(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      color: isFromPharmacist
                          ? Colors.white
                          : AppColors.textPrimary(context),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 92),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.indigoDark : AppColors.lightGrayColor,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatCtrl,
                    decoration: InputDecoration(
                      hintText: l10n.tr(
                        'رد على استفسار المريض هنا...',
                        'Reply to patient inquiry...',
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                ),
                CircleAvatar(
                  backgroundColor: primary,
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 19),
                    onPressed: () {
                      final txt = _chatCtrl.text.trim();
                      if (txt.isEmpty) return;
                      vm.sendPharmacistReply(
                        pharmacyId: pharmacy.id,
                        text: txt,
                      );
                      _chatCtrl.clear();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
