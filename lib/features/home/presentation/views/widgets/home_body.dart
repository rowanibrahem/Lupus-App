import 'package:flutter/material.dart';
import 'package:lupus_app/features/home/presentation/views/widgets/hadith_banner.dart';
import 'package:lupus_app/features/home/presentation/views/widgets/header_part.dart';
import 'package:lupus_app/features/home/presentation/views/widgets/learn_section.dart';
import 'package:lupus_app/features/home/presentation/views/widgets/medication_section.dart';
import 'package:lupus_app/features/home/presentation/views/widgets/message_section.dart';
import 'package:lupus_app/features/home/presentation/views/widgets/service_section.dart';

class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 700 ? 28.0 : 16.0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        14,
        horizontalPadding,
        96, // Space for the floating curved bottom navigation bar
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderPart(),
              SizedBox(height: 18),
              HadithBanner(),
              SizedBox(height: 22),
              ServicesSection(),
              SizedBox(height: 16),
              LearnSection(),
              SizedBox(height: 22),
              MessageSection(),
              SizedBox(height: 22),
              MedicationsSection(),
            ],
          ),
        ),
      ),
    );
  }
}
