import 'package:flutter/material.dart';
import 'package:lupus_app/core/localization/app_localizations.dart';
import 'package:lupus_app/core/shared_widgets/custom_app_bar.dart';
import 'package:lupus_app/core/theme/color_app.dart';
import 'package:lupus_app/features/pharmacies/presentation/view_models/pharmacy_view_model.dart';
import 'package:lupus_app/features/pharmacies/presentation/views/widgets/pharmacy_details_body.dart';

class PharmacyDetailsView extends StatelessWidget {
  final String pharmacyId;

  const PharmacyDetailsView({
    super.key,
    required this.pharmacyId,
  });

  @override
  Widget build(BuildContext context) {
    final pharmacy = PharmacyViewModel.instance.getById(pharmacyId);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: CustomAppBar(
        title: pharmacy?.displayName(context.l10n.isArabic) ??
            context.l10n.pharmacyDetailsTitle,
      ),
      body: pharmacy == null
          ? Center(child: Text(context.l10n.noPharmaciesFound))
          : PharmacyDetailsBody(pharmacy: pharmacy),
    );
  }
}
